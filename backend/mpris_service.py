import asyncio
import logging
import time
from typing import Optional

from dbus_fast.signature import Variant

from backend.models import TrackData

logger = logging.getLogger(__name__)


class MPRISService:
    def __init__(self, bus):
        self.bus = bus
        self._players_cache = []
        self._last_player_scan = 0.0
        self._scan_interval = 3.0

    def _unwrap(self, value):
        if isinstance(value, Variant):
            return value.value
        return value

    async def get_current_track(self) -> TrackData:
        try:
            # all players
            now = time.monotonic()

            if now - self._last_player_scan >= self._scan_interval:
                reply = await self.bus.introspect(
                    "org.freedesktop.DBus",
                    "/org/freedesktop/DBus",
                )
                dbus_proxy = self.bus.get_proxy_object(
                    "org.freedesktop.DBus",
                    "/org/freedesktop/DBus",
                    reply,
                )
                dbus_iface = dbus_proxy.get_interface("org.freedesktop.DBus")
                names = await dbus_iface.call_list_names()

                self._players_cache = [
                    name
                    for name in names
                    if name.startswith("org.mpris.MediaPlayer2")
                ]
                self._last_player_scan = now

            players = self._players_cache

            priority = (
                "spotify",
                "vlc",
                "fooyin",
                "elisa",
                "firefox",
                "chromium",
                "brave",
            )

            def player_order(name):
                raw = name.lower().removeprefix("org.mpris.mediaplayer2.")
                for index, player in enumerate(priority):
                    if raw == player or raw.startswith(player + "."):
                        return (index, name)
                return (len(priority), name)

            ordered_players = sorted(players, key=player_order)

            try:
                tracks = await asyncio.wait_for(
                    asyncio.gather(
                        *(self._query_player(name) for name in ordered_players),
                        return_exceptions=True,
                    ),
                    timeout=2.0,
                )
            except asyncio.TimeoutError:
                logger.warning("MPRIS player polling timed out")
                return TrackData.empty()

            valid_tracks = [
                track for track in tracks if isinstance(track, TrackData)
            ]

            playing_track = next(
                (track for track in valid_tracks if track.status == "Playing"),
                None,
            )

            if playing_track:
                logger.debug("Selected active player: %s", playing_track.player)
                return playing_track

            paused_track = next(
                (track for track in valid_tracks if track.status == "Paused"),
                None,
            )

            if paused_track:
                logger.debug("Selected paused player: %s", paused_track.player)
                return paused_track

            return TrackData.empty()
        except Exception as e:
            logger.error(f"MPRIS Service Error: {e}")
            return TrackData.empty()

    async def _query_player(self, name: str) -> Optional[TrackData]:
        try:
            # for both Spotify and Chrome
            from dbus_fast import Message

            msg = Message(
                destination=name,
                path="/org/mpris/MediaPlayer2",
                interface="org.freedesktop.DBus.Properties",
                member="GetAll",
                signature="s",
                body=["org.mpris.MediaPlayer2.Player"],
            )
            reply = await self.bus.call(msg)
            props = reply.body[0] if reply.body else {}

            status = self._unwrap(props.get("PlaybackStatus", "Stopped"))
            if status not in ("Playing", "Paused"):
                return None

            meta = self._unwrap(props.get("Metadata", {}))
            pos = self._unwrap(props.get("Position", 0))

            artists = self._unwrap(meta.get("xesam:artist", ["Unknown"]))
            artist = (
                artists[0] if isinstance(artists, list) and artists else "Unknown"
            )

            PLAYER_NAMES = {
                "spotify": "Spotify",
                "firefox": "Firefox",
                "chromium": "Chromium",
                "brave": "Brave",
                "vlc": "VLC",
                "fooyin": "Fooyin",
                "elisa": "Elisa",
            }
            raw = name.lower().removeprefix("org.mpris.mediaplayer2.")
            player_id = raw.split(".", 1)[0]
            player_display = PLAYER_NAMES.get(player_id, player_id.capitalize())

            return TrackData(
                player=player_display,
                title=self._unwrap(meta.get("xesam:title", "Unknown")),
                artist=artist,
                album=self._unwrap(meta.get("xesam:album", "Unknown")),
                duration=self._unwrap(meta.get("mpris:length", 0)) / 1_000_000,
                position=pos / 1_000_000,
                status=status,
            )
        except Exception as e:
            logger.debug(f"Could not query MPRIS service for player:{name} {e}")
            return None
