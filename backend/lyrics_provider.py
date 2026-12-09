import os
import asyncio
import time
import logging

from PySide6.QtCore import QObject, Signal, Property, QTimer

from backend.models import TrackData
from backend.services.lyrics_parser import LyricsParser
from backend.services.lyrics_cache import LyricsCache
from backend.mpris_service import MPRISService
from backend.lyrics.manager import LyricsManager
from backend.constants import CACHE_FILE

logger = logging.getLogger(__name__)
CACHE_FILE = os.path.expanduser(CACHE_FILE)

class LyricsProvider(QObject):
    lyricsLinesChanged = Signal()
    currentIndexChanged = Signal()

    def __init__(self, mpris_service: MPRISService, lyrics_manager: LyricsManager):
        super().__init__()
        self.mpris = mpris_service
        self.lyrics_api = lyrics_manager
        self.lyrics_parser = LyricsParser()
        self._current_track = TrackData.empty()
        self._lyrics_lines = []
        self._timestamped_lyrics = []
        self._lyric_timestamps = []
        self._current_index = -1
        self._current_lyric = ""
        self._lyrics_status = "idle"
        self._last_track_id = ""
        self._last_cached_lyric = ""
        self.cache_enabled = True
        self.lyrics_cache = LyricsCache()
        self.lyric_offset_ms = 0
        self.timer = QTimer()
        self.timer.timeout.connect(self.update_state)
        self._fetch_task = None
        self.retry_interval_seconds = 30
        self._last_fetch_attempt = 0.0
        self._retry_pending = False
        self._update_task = None

    def update_state(self):
        if self._update_task and not self._update_task.done():
            return

        try:
            loop = asyncio.get_running_loop()
            self._update_task = loop.create_task(self._async_update_wrapper())
            self._update_task.add_done_callback(self._handle_task_result)
        except Exception as e:
            logger.error("Timer failed to schedule task: %s", e)

    def _handle_task_result(self, task):
        try:
            task.result()
        except Exception as e:
            logger.error(f"Task error: {e}")

    async def _async_update_wrapper(self):
        try:
            track = await self.mpris.get_current_track()
            self._current_track = track

            if track.player is None or not track.title:
                self._lyrics_status = "idle"
            elif track.status == "Playing":
                self.sync_logic(track)
            elif track.status == "Paused":
                self._lyrics_status = "paused"
            else:
                self._lyrics_status = "idle"
        except Exception as e:
            logger.error(f"Error in wrapper: {e}")

    def sync_logic(self, track: TrackData):
        current_track_id = f"{track.artist}-{track.title}"

        if current_track_id != self._last_track_id:
            logger.info("New song detected: %s", current_track_id)

            self._last_track_id = current_track_id
            self._timestamped_lyrics = []
            self._lyric_timestamps = []
            self._lyrics_lines = []
            self._current_index = -1
            self._current_lyric = ""
            self._retry_pending = False
            self._lyrics_status = "searching"

            self.currentIndexChanged.emit()
            self.lyricsLinesChanged.emit()

            if self._fetch_task and not self._fetch_task.done():
                self._fetch_task.cancel()

            self._fetch_task = asyncio.get_running_loop().create_task(
                self.fetch_new_song_lyrics(track)
            )
            return

        if not self._timestamped_lyrics:
            retry_interval = max(
                10, min(300, int(self.retry_interval_seconds))
            )

            fetch_finished = (
                self._fetch_task is None or self._fetch_task.done()
            )

            if (
                self._retry_pending
                and fetch_finished
                and time.monotonic() - self._last_fetch_attempt >= retry_interval
            ):
                logger.info(
                    "Automatically retrying lyrics for %s - %s",
                    track.artist,
                    track.title,
                )

                self._retry_pending = False
                self._lyrics_status = "searching"

                self._fetch_task = asyncio.get_running_loop().create_task(
                    self.fetch_new_song_lyrics(track)
                )

            return

        adjusted_position = max(
            0.0,
            track.position + self.lyric_offset_ms / 1000.0,
        )

        import bisect
        new_index = bisect.bisect_right(
            self._lyric_timestamps,
            adjusted_position
        ) - 1

        if new_index != self._current_index:
            self._current_index = new_index

            self._current_lyric = (
                self._timestamped_lyrics[new_index][1]
                if new_index >= 0 else ""
            )

            self.currentIndexChanged.emit()
            self._write_to_cache(self._current_lyric)

    async def fetch_new_song_lyrics(self, track: TrackData, force_refresh=False):
        self._last_fetch_attempt = time.monotonic()
        try:
            cached_lyrics = None if force_refresh else self._get_cached_lyrics(track)
            raw_lyrics = (
                cached_lyrics
                if cached_lyrics is not None
                else await self.lyrics_api.fetch_lyrics(track)
            )

            if raw_lyrics:
                parsed = self.parse_synced_lyrics(raw_lyrics)

                if cached_lyrics is not None and not parsed:
                    logger.warning("Invalid cached lyrics; fetching fresh lyrics")
                    self.lyrics_cache.remove(track)
                    raw_lyrics = await self.lyrics_api.fetch_lyrics(track)
                    parsed = self.parse_synced_lyrics(raw_lyrics) if raw_lyrics else []

                if parsed:
                    self._timestamped_lyrics = parsed
                    self._lyric_timestamps = [timestamp for timestamp, _ in parsed]
                    if cached_lyrics is None or raw_lyrics != cached_lyrics:
                        self._store_cached_lyrics(track, raw_lyrics)
                    self._lyrics_lines = [l for _, l in self._timestamped_lyrics]
                    self._lyrics_status = "available"
                    self._retry_pending = False
                    logger.info("✓ Synced lyrics loaded successfully")
                else:
                    logger.warning("Lyrics returned but no timestamps found — skipping")
                    self._timestamped_lyrics = []
                    self._lyric_timestamps = []
                    self._lyrics_lines = []
                    self._lyrics_status = "not_found"
                    self._retry_pending = True

                self.lyricsLinesChanged.emit()
                self.sync_logic(track)
            else:
                self._current_lyric = ""
                self._current_index = -1
                self._lyrics_status = "not_found"
                self._retry_pending = True
                self.currentIndexChanged.emit()
                self._write_to_cache(self._current_lyric)

        except asyncio.CancelledError:
            logger.debug(f"Fetch cancelled for {track.artist}-{track.title}")
            return

        except Exception as e:
            self._lyrics_status = "error"
            self._retry_pending = True
            logger.error(f"Failed to fetch lyrics: {e}")

    async def refresh_lyrics(self):
        track = self._current_track

        if track.player is None or not track.title:
            return False

        if self._fetch_task and not self._fetch_task.done():
            self._fetch_task.cancel()

        self._timestamped_lyrics = []
        self._lyric_timestamps = []
        self._lyrics_lines = []
        self._current_index = -1
        self._current_lyric = ""
        self._retry_pending = False
        self._lyrics_status = "searching"

        self.currentIndexChanged.emit()
        self.lyricsLinesChanged.emit()

        self._fetch_task = asyncio.create_task(
            self.fetch_new_song_lyrics(track, force_refresh=True)
        )

        logger.info("Manual lyrics refresh requested")
        return True

    def parse_synced_lyrics(self, synced_lyrics):
        return self.lyrics_parser.parse_synced_lyrics(synced_lyrics)

    def _get_cached_lyrics(self, track: TrackData) -> str | None:
        return self.lyrics_cache.get(track)


    def _store_cached_lyrics(self, track: TrackData, lyrics: str):
        self.lyrics_cache.store(track, lyrics)

    def set_cache_enabled(self, enabled: bool):
        self.cache_enabled = bool(enabled)
        self.lyrics_cache.enabled = self.cache_enabled

        logger.info(
            "Lyric cache %s",
            "enabled" if self.cache_enabled else "disabled",
        )

    def clear_cache(self):
        try:
            self.lyrics_cache.clear()

            if os.path.exists(CACHE_FILE):
                os.remove(CACHE_FILE)

            self._last_cached_lyric = ""
            logger.info("All lyric caches cleared")
            return True

        except OSError as error:
            logger.error("Failed to clear lyric cache: %s", error)
            return False

    def _write_to_cache(self, text: str):
        if not self.cache_enabled:
            return

        text = text.strip()

        if text == self._last_cached_lyric:
            return

        try:
            os.makedirs(os.path.dirname(CACHE_FILE), exist_ok=True)

            temporary_file = CACHE_FILE + ".tmp"

            with open(temporary_file, "w", encoding="utf-8") as file:
                file.write(text)

            os.replace(temporary_file, CACHE_FILE)
            self._last_cached_lyric = text

        except OSError as error:
            logger.error("Failed to write lyric cache: %s", error)

    @Property(list, notify=lyricsLinesChanged)
    def lyrics_lines(self):
        return self._lyrics_lines

    @Property(int, notify=currentIndexChanged)
    def current_index(self):
        return self._current_index

    @Property(str)
    def lyrics_status(self):
        return self._lyrics_status

    @Property(str, notify=currentIndexChanged)
    def current_lyric(self):
        return self._current_lyric

    def clear(self):
        self._current_lyric = ""
        self._current_index = -1
        self._last_cached_lyric = ""
        self._write_to_cache("")
        self.currentIndexChanged.emit()


    def shutdown(self):
        self.timer.stop()

        if self._update_task and not self._update_task.done():
            self._update_task.cancel()

        if self._fetch_task and not self._fetch_task.done():
            self._fetch_task.cancel()

        logger.info("LyricsProvider shutdown completed")
