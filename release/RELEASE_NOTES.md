# LyricFlow 1.2.0

**Feel the Music, Follow the Lyrics.**

LyricFlow 1.2.0 brings a major improvement to the KDE Plasma 6 music lyrics experience.

## Highlights

- Real-time synchronized lyrics with progress-based synchronization.
- Improved Spotify and MPRIS media player support.
- Persistent lyrics caching and automatic cleanup.
- Configurable lyrics provider selection.
- Import and export widget settings.
- Custom fonts, glow effects, opacity, and lyric animations.
- Improved widget layout and playback controls.
- Backend diagnostics and structured logging.
- Improved installation and update process.

## Requirements

- KDE Plasma 6.
- Linux.
- Python 3.11 or newer.
- `playerctl`.
- An MPRIS-compatible music player.
- Internet connection for lyrics retrieval.

## Installation

1. Download `LyricFlow-1.2.0.plasmoid` from the release assets.
2. Install the widget through KDE Plasma.
3. Clone the repository and run `scripts/install.sh` to install the Python backend and background services.

See [README.md](https://github.com/pralaynaskar/LyricFlow/blob/develop/1.2.0/README.md) for complete installation instructions.

## Lyrics Provider

Lyrics are retrieved through [LRCLIB](https://lrclib.net/). Availability depends on the provider's database.

## What's Next

Multi-language interface and per-line lyrics highlighting are planned for a future version.

---

**Full Changelog:** See [CHANGELOG.md](https://github.com/pralaynaskar/LyricFlow/blob/develop/1.2.0/CHANGELOG.md).
