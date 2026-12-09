import hashlib
import json
import logging
import os
import time

from backend.constants import (
    CACHE_INDEX_FILE,
    CACHE_MAX_AGE_DAYS,
    CACHE_MAX_ENTRIES,
)

logger = logging.getLogger(__name__)


class LyricsCache:
    """Manage persistent lyrics storage and automatic cleanup."""

    def __init__(self, enabled: bool = True):
        self._entries = None
        self.enabled = enabled
        self.cache_index_file = os.path.expanduser(CACHE_INDEX_FILE)

    @staticmethod
    def _track_cache_key(track) -> str:
        identity = "|".join(
            str(value or "").strip().casefold()
            for value in (track.artist, track.title, track.album)
        )
        return hashlib.sha256(identity.encode("utf-8")).hexdigest()

    def _load(self) -> dict:
        if self._entries is not None:
            return self._entries

        try:
            with open(self.cache_index_file, "r", encoding="utf-8") as file:
                data = json.load(file)

            entries = data.get("entries", {})
            self._entries = entries if isinstance(entries, dict) else {}

        except FileNotFoundError:
            self._entries = {}
        except (OSError, json.JSONDecodeError, AttributeError) as error:
            logger.warning("Could not read lyrics cache: %s", error)
            self._entries = {}

        return self._entries

    def _save(self, entries: dict) -> None:
        directory = os.path.dirname(self.cache_index_file)
        os.makedirs(directory, exist_ok=True)

        temporary_file = self.cache_index_file + ".tmp"

        with open(temporary_file, "w", encoding="utf-8") as file:
            json.dump(
                {"version": 1, "entries": entries},
                file,
                ensure_ascii=False,
            )

        os.replace(temporary_file, self.cache_index_file)
        self._entries = entries

    @staticmethod
    def _cleanup(entries: dict) -> dict:
        now = time.time()
        max_age = CACHE_MAX_AGE_DAYS * 86400

        entries = {
            key: entry
            for key, entry in entries.items()
            if isinstance(entry, dict)
            and isinstance(entry.get("cached_at"), (int, float))
            and isinstance(entry.get("lyrics"), str)
            and now - entry["cached_at"] <= max_age
        }

        return dict(
            sorted(
                entries.items(),
                key=lambda item: item[1]["cached_at"],
                reverse=True,
            )[:CACHE_MAX_ENTRIES]
        )

    def get(self, track) -> str | None:
        if not self.enabled:
            return None

        entries = self._load()
        cleaned = self._cleanup(entries)

        if cleaned != entries:
            try:
                self._save(cleaned)
            except OSError as error:
                logger.warning("Could not clean lyrics cache: %s", error)

        entry = cleaned.get(self._track_cache_key(track))

        if entry:
            logger.info("Lyrics cache hit: %s - %s", track.artist, track.title)
            return entry["lyrics"]

        return None

    def store(self, track, lyrics: str) -> None:
        if not self.enabled or not lyrics:
            return

        entries = self._load()
        entries[self._track_cache_key(track)] = {
            "artist": track.artist,
            "title": track.title,
            "album": track.album,
            "lyrics": lyrics,
            "cached_at": time.time(),
        }

        try:
            self._save(self._cleanup(entries))
            logger.info("Cached lyrics: %s - %s", track.artist, track.title)
        except OSError as error:
            logger.error("Failed to save lyrics cache: %s", error)

    def clear(self) -> None:
        try:
            if os.path.exists(self.cache_index_file):
                os.remove(self.cache_index_file)

            self._entries = {}
            logger.info("Lyrics cache cleared")

        except OSError as error:
            logger.error("Failed to clear lyrics cache: %s", error)

    def remove(self, track) -> None:
        entries = self._load()
        entries.pop(self._track_cache_key(track), None)
        self._save(entries)
