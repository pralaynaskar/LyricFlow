# LyricFlow 🎵

**Feel the Music, Follow the Lyrics.**

LyricFlow is a lightweight, customizable lyrics widget for **KDE Plasma 6**. It displays synchronized song lyrics directly on your desktop while you listen to music.

It supports Spotify and other MPRIS-compatible media players, retrieves synchronized lyrics through [LRCLIB](https://lrclib.net/), and automatically manages its background services.

<p align="center">
  <img src="plasmoid/contents/icon.png" width="128" alt="LyricFlow Icon">
</p>

## ✨ Features

### Lyrics and Playback
- 🎵 Real-time synchronized lyrics.
- 🎧 Spotify and MPRIS-compatible media player support.
- 🌐 LRCLIB lyrics provider integration.
- 🔄 Multiple music player detection.
- ⏱️ Progress-based lyric synchronization.
- 🔃 Configurable lyric offset and retry interval.
- 💾 Persistent lyrics caching with automatic cleanup.
- 🔎 Configurable lyrics search provider selection.

### Appearance and Customization
- 🎨 Customizable font family, size, weight, and italic style.
- ✨ Lyric glow effects with adjustable color and intensity.
- 🌈 Active lyric highlighting and opacity controls.
- 🎞️ Multiple lyric transition animations.
- 📐 Adjustable layout and display settings.
- 🪟 Configurable widget opacity and background appearance.
- 🎼 Configurable song title, artist, album, and lyrics visibility.

### Settings and Diagnostics
- ⚙️ Import and export widget settings.
- 🛠️ Diagnostic mode and backend logging.
- 🔧 Automatic backend startup and shutdown.
- 🧹 Cache management and manual refresh.
- ⌨️ Keyboard shortcuts.

## 📸 Screenshots

### LyricFlow with Spotify

![LyricFlow Preview 1](docs/images/LyricFlow-preview-1.png)

![LyricFlow Preview 3](docs/images/LyricFlow-preview-3.png)

### LyricFlow with Audio Visualizer

![LyricFlow Preview 2](docs/images/LyricFlow-preview-2.png)

![LyricFlow Preview 4](docs/images/LyricFlow-preview-4.png)

## 🛠️ Technology Stack

| Component | Technology |
|---|---|
| Widget interface | QML |
| Desktop environment | KDE Plasma 6 |
| Backend | Python |
| GUI framework | PySide6 |
| Async framework | qasync |
| HTTP server | aiohttp |
| Media integration | MPRIS / playerctl |
| Lyrics provider | LRCLIB |
| Service management | systemd user services |

## 📋 Requirements

- Linux operating system.
- KDE Plasma 6.
- Python 3.11 or newer.
- `playerctl`.
- Internet connection for retrieving lyrics.
- An MPRIS-compatible music player.

The installation script creates a Python virtual environment and installs the required Python dependencies.

## 📦 Installation

**Important:** LyricFlow consists of two components:

1. The KDE Plasma widget.
2. The Python backend and its background services.

Installing the `.plasmoid` package alone does not install the backend.

### Method 1: Install from GitHub

Clone the repository:

```bash
git clone https://github.com/pralaynaskar/LyricFlow.git
```

Enter the project directory:

```bash
cd LyricFlow
```

Run the installer:

```bash
chmod +x scripts/install.sh
./scripts/install.sh
```

The installer automatically:

1. Checks the Python version and required system tools.
2. Creates the LyricFlow Python virtual environment.
3. Installs the required dependencies.
4. Applies the required qasync compatibility patch when needed.
5. Installs the stable Plasma widget.
6. Configures the backend systemd user service.
7. Configures the playback monitoring service.
8. Enables the monitoring service.

### Method 2: Install the Plasma Widget from KDE Store

Visit the [LyricFlow KDE Store page](https://www.opendesktop.org/p/2383664/).

Install the widget through KDE Plasma's widget installation interface.

**Note:** The Python backend must still be installed separately. Follow Method 1 to install and configure the backend and its services.

### Method 3: Install a GitHub Release Package

Download the stable `LyricFlow-1.2.0.plasmoid` package from the GitHub Releases page.

Install it through KDE Plasma's widget installation interface.

The backend must still be installed separately using the repository installer.

## ▶️ Usage

After installation:

1. Open Spotify or another MPRIS-compatible media player.
2. Start playing music.
3. LyricFlow detects active playback.
4. The monitoring service starts the backend automatically.
5. Available synchronized lyrics appear in your Plasma panel.

The backend automatically stops when all supported media players are no longer playing.

No manual backend startup is normally required.

## ⚙️ Configuration

Open the LyricFlow widget settings to customize its behavior.

Available settings include:

- **General:** Display options, song information, cache controls.
- **Appearance:** Font, text styling, glow, opacity, and animations.
- **Layout:** Widget layout and positioning options.
- **Lyrics:** Lyrics provider and synchronization options.
- **Playback:** Playback behavior, retry interval, and diagnostic settings.
- **Import / Export:** Backup and restore widget configuration.

Some settings require the backend to be running to take effect.

## 🔌 Background Services

LyricFlow uses two systemd user services.

| Service | Purpose |
|---|---|
| `lyricflow.service` | Runs the Python lyrics backend. |
| `lyricflow-monitor.service` | Monitors media playback and manages the backend. |

### Check monitoring service

```bash
systemctl --user status lyricflow-monitor
```

### Check backend service

```bash
systemctl --user status lyricflow
```

### Start monitoring service

```bash
systemctl --user start lyricflow-monitor
```

### Stop monitoring service

```bash
systemctl --user stop lyricflow-monitor
```

### Restart monitoring service

```bash
systemctl --user restart lyricflow-monitor
```

### View backend logs

```bash
journalctl --user -u lyricflow -f
```

### View monitoring logs

```bash
journalctl --user -u lyricflow-monitor -f
```

### Diagnostic log file

```text
~/.cache/lyricflow/logs/lyricflow.log
```

Diagnostic mode can be enabled through the widget settings.

## 🔌 Backend API

The backend provides a local HTTP interface.

Base URL:

```text
http://127.0.0.1:5000/
```

Lyrics endpoint:

```text
GET http://127.0.0.1:5000/lyrics
```

The lyrics endpoint provides current lyrics and track information, including:

- Lyrics text.
- Current lyric index.
- Current lyric line.
- Player name.
- Song title.
- Artist.
- Album.

Cache management:

```text
POST http://127.0.0.1:5000/cache/clear
```

The backend is designed to listen locally on `127.0.0.1`.

## 💾 Lyrics Cache

LyricFlow supports persistent lyric caching to reduce repeated network requests.

Cache features include:

- Enable or disable caching.
- Reuse previously retrieved lyrics.
- Automatic expiration of old entries.
- Automatic cache size management.
- Manual cache clearing.
- Manual refresh that bypasses the cache.

Cache location:

```text
~/.cache/lyricflow/
```

## 🎼 Lyrics Provider

LyricFlow uses [LRCLIB](https://lrclib.net/) to retrieve synchronized lyrics.

- No API key is required.
- Synchronized lyrics are used when available.
- Lyrics availability depends on the provider's database.
- Not every song has synchronized lyrics.

LyricFlow does not guarantee lyrics for every track.

## 📁 Project Structure

```text
LyricFlow/
├── backend/
│   ├── lyrics/
│   │   ├── base.py
│   │   ├── lrclib.py
│   │   └── manager.py
│   ├── services/
│   │   ├── lyrics_cache.py
│   │   └── lyrics_parser.py
│   ├── constants.py
│   ├── logging_config.py
│   ├── lyrics_provider.py
│   ├── main.py
│   ├── models.py
│   └── mpris_service.py
│
├── plasmoid/
│   ├── metadata.json
│   └── contents/
│       ├── config/
│       └── ui/
│
├── plasmoid-dev/
│   └── Development widget source
│
├── scripts/
│   ├── install.sh
│   ├── update.sh
│   ├── uninstall.sh
│   └── player-monitor.sh
│
├── docs/
│   └── images/
│
├── dist/
│
├── README.md
└── LICENSE
```

The `plasmoid/` directory contains the stable widget source. The `plasmoid-dev/` directory is used for local development and testing.

## 🗑️ Uninstallation

Navigate to the cloned repository:

```bash
cd LyricFlow
```

Run:

```bash
chmod +x scripts/uninstall.sh
./scripts/uninstall.sh
```

The uninstaller removes:

- LyricFlow monitoring service.
- LyricFlow backend service.
- Installed stable Plasma widget.
- LyricFlow application data and virtual environment.
- LyricFlow cache.

The project source directory is not deleted automatically.

The development widget is not removed by the stable uninstaller.

## ⚠️ Limitations

- Lyrics are only available when the provider has a matching result.
- An internet connection is required for retrieving lyrics.
- The Python backend must be installed separately from the Plasma widget package.
- Spotify integration depends on MPRIS metadata and playback information.
- Other media players require MPRIS compatibility and `playerctl` support.
- LyricFlow is designed for KDE Plasma 6.

## 🔒 Privacy

LyricFlow uses a local backend running on your computer.

- The local HTTP server listens on `127.0.0.1`.
- Media information is obtained through MPRIS.
- Lyrics are retrieved from LRCLIB.
- No Spotify Web API credentials are required.

## 📜 License

This project is licensed under the **MIT License**.

See the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions, suggestions, and bug reports are welcome.

1. Fork this repository.
2. Create a new branch.
3. Make your changes.
4. Test your changes.
5. Submit a pull request.

## 🐛 Issues and Feedback

If you encounter bugs or problems, please open an issue:

[GitHub Issues](https://github.com/pralaynaskar/LyricFlow/issues)

## 🔗 Links

- **GitHub Repository:** https://github.com/pralaynaskar/LyricFlow
- **GitHub Releases:** https://github.com/pralaynaskar/LyricFlow/releases
- **GitHub Issues:** https://github.com/pralaynaskar/LyricFlow/issues
- **KDE Store:** https://www.opendesktop.org/p/2383664/
- **LRCLIB:** https://lrclib.net/
- **KDE Plasma:** https://kde.org/plasma-desktop/

---

<p align="center">

**LyricFlow 1.2.0**

*Feel the Music, Follow the Lyrics.* 🎵

Made with ❤️ for KDE Plasma.

</p>
