
import re


class LyricsParser:
    """Parse and organize timestamped lyrics."""

    TIMESTAMP_PATTERN = re.compile(
        r"\[(\d{2}):(\d{2}(?:\.\d+)?)]\s*(.*)"
    )

    @classmethod
    def parse_synced_lyrics(cls, synced_lyrics: str) -> list:
        if not synced_lyrics or not isinstance(synced_lyrics, str):
            return []

        result = []

        for line in synced_lyrics.split("\n"):
            match = cls.TIMESTAMP_PATTERN.match(line.strip())

            if match:
                minutes = int(match.group(1))
                seconds = float(match.group(2))
                total_seconds = minutes * 60 + seconds
                text = match.group(3).strip()

                result.append((total_seconds, text))

        result.sort(key=lambda item: item[0])
        return result
