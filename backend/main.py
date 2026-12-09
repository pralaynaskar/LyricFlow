import logging
import sys
import asyncio
from pathlib import Path
import signal
import os
import json

DEV_MODE = os.getenv("LYRICFLOW_DEV", "0") == "1"

ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from dbus_fast.aio import MessageBus
from qasync import QEventLoop
from aiohttp import web
from backend.mpris_service import MPRISService
from backend.lyrics_provider import LyricsProvider
from backend.lyrics.manager import LyricsManager
from backend.constants import HTTP_HOST, HTTP_PORT
from backend.logging_config import setup_logging, set_diagnostic_mode

logger = setup_logging()

async def main():
    logger.info("Starting LyricFlow Engine...")
    try:
        bus = await MessageBus().connect()
        logger.info("Connected to D-Bus Session Bus")

        mpris_service = MPRISService(bus)
        lyrics_manager = LyricsManager()
        logger.info("MPRISService initialised")

        provider = LyricsProvider(mpris_service, lyrics_manager)

        server_app = web.Application()
        server_app['lyrics_provider'] = provider
        server_app.router.add_get('/', handle_plasmoid_request)
        server_app.router.add_get('/lyrics', handle_lyrics_request)
        server_app.router.add_post('/cache/clear', handle_clear_cache)
        server_app.router.add_post('/lyrics/refresh', handle_lyrics_refresh)
        server_app.router.add_post('/settings/export', handle_settings_export)
        server_app.router.add_post('/settings/import', handle_settings_import)
        server_app.router.add_post('/diagnostics/toggle', handle_diagnostics_toggle)

        runner = web.AppRunner(server_app)
        await runner.setup()
        try:
            site = web.TCPSite(runner, HTTP_HOST, HTTP_PORT)
            await site.start()
            logger.info(f"Server listening on {HTTP_HOST}:{HTTP_PORT}")

            provider.timer.start(200)

            # launch debug window only on DEV MODE
            if DEV_MODE:
                logger.info("✓ DEV MODE: launching debug AppWindow")
                engine = QQmlApplicationEngine()
                engine.rootContext().setContextProperty("lyricsProvider", provider)
                qml_path = str(ROOT_DIR / "dev" / "AppWindow.qml")
                engine.load(qml_path)
                if not engine.rootObjects():
                    logger.error("✗ QML failed to load. Check AppWindow.qml syntax.")
                    return
            else:
                logger.warning("✓ PROD MODE: running headless without AppWindow")

            stop_event = asyncio.Future()

            def on_quit():
                if not stop_event.done():
                    stop_event.set_result(True)

            QGuiApplication.instance().aboutToQuit.connect(on_quit)
            loop = asyncio.get_event_loop()
            loop.add_signal_handler(signal.SIGTERM, on_quit)
            loop.add_signal_handler(signal.SIGINT, on_quit)

            await stop_event
            provider.shutdown()
            provider.clear()
            await asyncio.sleep(0.1)
            bus.disconnect()

        finally:
            await runner.cleanup()

    except Exception as e:
        logger.critical(
            f"CRITICAL FAILURE during startup: {e}",
            exc_info=True
        )
        raise

async def handle_plasmoid_request(request):
    provider = request.app['lyrics_provider']

    selected_provider = request.query.get("lyrics_provider", "LRCLib")
    if selected_provider != provider.lyrics_api.selected_provider:
        provider.lyrics_api.set_provider(selected_provider)
    return web.Response(
        text=provider.current_lyric,
        headers={
            'Access-Control-Allow-Origin': '*',
            "Content-Type": "text/plain"
        }
    )

async def handle_lyrics_request(request):
    provider = request.app['lyrics_provider']
    cache_enabled = request.query.get('cache_enabled', 'true').lower() in ('1', 'true', 'yes', 'on')
    provider.set_cache_enabled(cache_enabled)
    try:
        provider.retry_interval_seconds = max(
            10, min(300, int(request.query.get("retry_interval", 30)))
        )
    except (TypeError, ValueError):
        provider.retry_interval_seconds = 30

    try:
        provider.lyric_offset_ms = max(-5000, min(5000, int(request.query.get("offset_ms", 0))))
    except (TypeError, ValueError):
        provider.lyric_offset_ms = 0

    return web.json_response(
        {
            "lyrics": provider.lyrics_lines,
            "current_index": provider.current_index,
            "current_lyric": provider.current_lyric,
            "status": provider.lyrics_status,
            "track": {
                "player": provider._current_track.player,
                "title": provider._current_track.title,
                "artist": provider._current_track.artist,
                "album": provider._current_track.album,
                "position": provider._current_track.position,
                "duration": provider._current_track.duration,
            },
        },
        headers={
            'Access-Control-Allow-Origin': '*',
        }
    )


async def handle_lyrics_refresh(request):
    provider = request.app['lyrics_provider']
    success = await provider.refresh_lyrics()

    return web.json_response(
        {"success": success},
        status=200 if success else 400,
        headers={"Access-Control-Allow-Origin": "*"},
    )


async def handle_clear_cache(request):
    provider = request.app['lyrics_provider']
    success = provider.clear_cache()
    return web.json_response(
        {"success": success},
        status=200 if success else 500,
        headers={"Access-Control-Allow-Origin": "*"},
    )


def get_settings_file_path(raw_path):
    if not raw_path:
        raise ValueError("Missing file path")

    path = Path(raw_path).expanduser().resolve()
    home = Path.home().resolve()

    if not path.is_relative_to(home):
        raise ValueError("File must be inside your home directory")

    if path.suffix.lower() != ".json":
        raise ValueError("Only JSON files are supported")

    return path


async def handle_settings_export(request):
    try:
        data = json.loads(await request.text())
        path = get_settings_file_path(data.get("path"))
        settings = data.get("settings")

        if not isinstance(settings, dict):
            raise ValueError("Invalid settings data")

        path.parent.mkdir(parents=True, exist_ok=True)
        temp_path = path.with_suffix(".json.tmp")
        temp_path.write_text(
            json.dumps({
                "app": "LyricFlow",
                "version": 1,
                "settings": settings
            }, indent=4),
            encoding="utf-8"
        )
        temp_path.replace(path)

        return web.json_response(
            {"success": True, "path": str(path)},
            headers={"Access-Control-Allow-Origin": "*"}
        )

    except (ValueError, TypeError, OSError, json.JSONDecodeError) as e:
        return web.json_response(
            {"success": False, "error": str(e)},
            status=400,
            headers={"Access-Control-Allow-Origin": "*"}
        )


async def handle_settings_import(request):
    try:
        data = json.loads(await request.text())
        path = get_settings_file_path(data.get("path"))

        if not path.is_file() or path.stat().st_size > 1_000_000:
            raise ValueError("File does not exist or exceeds 1 MB")

        content = json.loads(path.read_text(encoding="utf-8"))

        if content.get("app") != "LyricFlow":
            raise ValueError("This is not a LyricFlow settings file")

        settings = content.get("settings")

        if not isinstance(settings, dict):
            raise ValueError("Invalid settings format")

        return web.json_response(
            {"success": True, "settings": settings},
            headers={"Access-Control-Allow-Origin": "*"}
        )

    except (ValueError, TypeError, OSError, json.JSONDecodeError) as e:
        return web.json_response(
            {"success": False, "error": str(e)},
            status=400,
            headers={"Access-Control-Allow-Origin": "*"}
        )



async def handle_diagnostics_toggle(request):
    try:
        data = await request.json()
        enabled = data.get("enabled")

        if not isinstance(enabled, bool):
            raise ValueError("enabled must be a boolean")

        set_diagnostic_mode(enabled)
        return web.json_response({"success": True, "diagnostic_mode": enabled})

    except (ValueError, TypeError, json.JSONDecodeError) as error:
        return web.json_response(
            {"success": False, "error": str(error)}, status=400
        )

if __name__ == "__main__":
    app = QGuiApplication(sys.argv)
    loop = QEventLoop(app)
    asyncio.set_event_loop(loop)
    try:
        loop.run_until_complete(main())
    except KeyboardInterrupt:
        logger.info("Shutting down via User Interrupt...")
    except Exception as e:
        logger.error(f"Unhandled Exception: {e}")
    finally:
        if not loop.is_closed():
            loop.close()
