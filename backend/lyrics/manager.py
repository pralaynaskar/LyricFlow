import logging

from backend.lyrics.base import BaseLyricsProvider
from backend.lyrics.lrclib import LRCLibProvider
from backend.models import TrackData

logger = logging.getLogger(__name__)


class LyricsManager:

    def __init__(self, selected_provider: str = "LRCLib"):
        self.sources: list[BaseLyricsProvider] = [
            LRCLibProvider(),
        ]
        self.selected_provider = selected_provider

    def set_provider(self, provider_name: str) -> bool:
        available = {source.name for source in self.sources}

        if provider_name not in available:
            logger.warning("Unknown lyrics provider: %s", provider_name)
            return False

        self.selected_provider = provider_name
        logger.info("Lyrics provider selected: %s", provider_name)
        return True

    async def fetch_lyrics(self, track: TrackData) -> str | None:
        for source in self.sources:
            if source.name != self.selected_provider:
                continue

            try:
                result = await source.fetch_lyrics(track)
                if result:
                    logger.info("Lyrics found via %s", source.name)
                    return result

                logger.info("%s returned no lyrics", source.name)

            except Exception:
                logger.exception("%s failed while fetching lyrics", source.name)

        logger.warning("No lyrics found using selected provider")
        return None
