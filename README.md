[![Get it on KDE Store](https://img.shields.io/badge/KDE%20Store-Get%20LyricFlow-1D99F3?logo=kde&logoColor=white)](https://www.opendesktop.org/p/2383664/)

# LyricFlow 🎵

**Feel the Music, Follow the Lyrics.**

LyricFlow is a lightweight lyrics widget for **KDE Plasma 6** that displays synchronized song lyrics directly in your desktop panel.

It integrates with Spotify and other MPRIS-compatible media players, retrieves available synchronized lyrics from [LRCLIB](https://lrclib.net/), and automatically manages its background service based on music playback.

<p align="center">
  <img src="plasmoid/contents/icon.png" width="128" alt="LyricFlow Icon">
</p>

## ✨ Features

- 🎵 **Real-time Lyrics** – Display synchronized lyrics while listening to music.
- 🎧 **Spotify Integration** – Detect Spotify playback through MPRIS.
- 🔊 **MPRIS Support** – Compatible with other MPRIS-enabled media players.
- 🌐 **LRCLIB Integration** – Retrieve synchronized lyrics when available.
- ⚡ **Automatic Playback Detection** – Automatically starts the backend when music starts playing.
- 💤 **Automatic Backend Management** – Stops the backend when no media player is actively playing.
- 🪶 **Lightweight Monitoring** – Uses a small background monitoring service.
- 🖥️ **KDE Plasma 6** – Designed for integration with the Plasma desktop panel.
- 🔄 **Multiple Player Support** – Keeps the backend running if at least one supported player is playing.
- ⚙️ **Configurable Display** – Show or hide lyrics, song title, artist, and album.
- 💾 **Cache Management** – Enable or disable lyric caching.
- 🗑️ **Clear Lyric Cache** – Clear stored lyrics directly from widget settings.

## ⚙️ Configuration

LyricFlow provides configurable display and cache settings.

Open the LyricFlow widget settings and select **General**.

- **Show lyrics** – Show or hide the current synchronized lyric.
- **Show song title** – Display the current track title.
- **Show artist name** – Display the artist.
- **Show album name** – Display the album.
- **Enable lyric cache** – Enable or disable saving the current lyric to the local cache.
- **Clear lyric cache** – Remove the currently stored lyric cache.

The **Clear Lyric Cache** button requires the backend to be running. Start music playback to start the backend automatically.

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
| Widget Interface | QML |
| Desktop Environment | KDE Plasma 6 |
| Backend | Python |
| GUI Framework | PySide6 |
| Async Framework | qasync |
| HTTP Server | aiohttp |
| Media Integration | MPRIS / playerctl |
| Lyrics Provider | LRCLIB |
| Service Management | systemd (User Service) |

## 📋 Requirements

- Linux operating system
- KDE Plasma 6
- Python 3.11 or newer
- `playerctl`
- Internet connection for lyrics retrieval
- An MPRIS-compatible media player

Spotify is supported through its MPRIS interface.

## 📦 Installation

**Important:** The Plasma widget package and Python backend are separate components. Installing the `.plasmoid` package alone does not install the backend.

### Method 1: Install from GitHub

Clone the repository:

```bash
git clone https://github.com/pralaynaskar/LyricFlow.git
```

Enter the project directory:

```bash
cd LyricFlow
```

Make the installer executable:

```bash
chmod +x scripts/install.sh
```

Run the installer:

```bash
./scripts/install.sh
```

The installer automatically:

1. Checks the Python version.
2. Creates the LyricFlow virtual environment.
3. Installs the required Python dependencies.
4. Applies the required qasync compatibility patch.
5. Installs the Plasma widget.
6. Configures the backend systemd user service.
7. Configures the playback monitoring service.
8. Enables and starts the monitoring service.

### Method 2: Install the Plasma Widget Package

Download the latest `.plasmoid` package from the [KDE Store](https://www.opendesktop.org/p/2383664/).

Install it through KDE Plasma's widget installation interface.

**Note:** You must still install the Python backend separately. Follow Method 1 to install and configure the backend and its required services.

## ▶️ Usage

After installation:

1. Open Spotify or another MPRIS-compatible media player.
2. Start playing music.
3. LyricFlow automatically detects active playback.
4. The backend starts automatically.
5. Available synchronized lyrics appear in your Plasma panel.

When playback stops or all supported media players are paused, the backend automatically shuts down.

No manual backend startup is normally required.

## ⚙️ Background Services

LyricFlow uses two user-level systemd services.

| Service | Purpose |
|---|---|
| `lyricflow.service` | Runs the Python lyrics backend |
| `lyricflow-monitor.service` | Monitors media playback and manages the backend |

### Check Monitoring Service

```bash
systemctl --user status lyricflow-monitor
```

### Check Backend Service

```bash
systemctl --user status lyricflow
```

### Start Monitoring Service

```bash
systemctl --user start lyricflow-monitor
```

### Stop Monitoring Service

```bash
systemctl --user stop lyricflow-monitor
```

### Restart Monitoring Service

```bash
systemctl --user restart lyricflow-monitor
```

### View Backend Logs

```bash
journalctl --user -u lyricflow -f
```

### View Monitoring Logs

```bash
journalctl --user -u lyricflow-monitor -f
```

## 🔌 Backend API

The backend provides a local HTTP endpoint:

```text
http://127.0.0.1:5000/
```

The lyrics endpoint is:

```text
http://127.0.0.1:5000/lyrics
```

The Plasma widget communicates with the local backend to retrieve the current lyrics.

The backend is designed to listen locally on `127.0.0.1`.

### Automatic Backend Management

LyricFlow uses two separate background services:

- **Monitoring Service:** Starts automatically at login and continuously monitors MPRIS-compatible media players.
- **Backend Service:** Starts automatically when at least one supported media player begins playing music.

The monitoring service remains active even when no music is playing. The backend service automatically stops when all detected media players are paused or stopped, helping reduce unnecessary resource usage.

No manual backend startup or shutdown is normally required.

### `GET /lyrics`

Returns the current lyrics and track metadata as JSON.

Response fields:

- `lyrics` – Full lyrics text.
- `current_index` – Index of the currently active lyric line.
- `current_lyric` – Current lyric line.
- `track` – Current track metadata:
  - `player` – Media player name.
  - `title` – Song title.
  - `artist` – Artist name.
  - `album` – Album name.

The optional `cache_enabled` query parameter controls whether the current lyric is saved to the local cache.

### `POST /cache/clear`

Clears the currently stored lyric cache.

Successful response:

```json
{
  "success": true
}
```

## 📁 Project Structure

```text
LyricFlow/
├── backend/
│   ├── lyrics/
│   │   └── base.py
│   ├── constants.py
│   ├── lyrics_provider.py
│   ├── lrclib.py
│   ├── main.py
│   ├── manager.py
│   ├── models.py
│   └── mpris_service.py
│
├── plasmoid/
│   ├── metadata.json
│   └── contents/
│       ├── config/
│       │   ├── config.qml
│       │   └── main.xml
│       └── ui/
│           ├── main.qml
│           └── configGeneral.qml
│
├── scripts/
│   ├── install.sh
│   ├── uninstall.sh
│   └── player-monitor.sh
│
├── docs/
│   └── architecture/
│
├── dist/
│
├── README.md
└── LICENSE
```

## 🎼 Lyrics Provider

LyricFlow uses [LRCLIB](https://lrclib.net/) to retrieve synchronized lyrics.

- No API key is required.
- Synchronized lyrics are used when available.
- Lyrics availability depends on the LRCLIB database.
- Not every song has synchronized lyrics.

LyricFlow does not guarantee lyrics for every track.

## 🗑️ Uninstallation

To remove LyricFlow, navigate to the project directory:

```bash
cd LyricFlow
```

Make the uninstaller executable:

```bash
chmod +x scripts/uninstall.sh
```

Run:

```bash
./scripts/uninstall.sh
```

The uninstaller removes:

- LyricFlow monitoring service.
- LyricFlow backend service.
- Installed Plasma widget.
- LyricFlow application data and virtual environment.
- LyricFlow cache.

The project source directory is not deleted automatically.

## ⚠️ Limitations

- Synchronized lyrics are only available when LRCLIB has a matching result.
- An internet connection is required to retrieve lyrics.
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

If you encounter any bugs or problems, please open an issue:

[GitHub Issues](https://github.com/pralaynaskar/LyricFlow/issues)

## 🔗 Links

- **GitHub Repository:** https://github.com/pralaynaskar/LyricFlow
- **GitHub Issues:** https://github.com/pralaynaskar/LyricFlow/issues
- **KDE Store:** https://www.opendesktop.org/p/2383664/
- **LRCLIB:** https://lrclib.net/
- **KDE Plasma:** https://kde.org/plasma-desktop/

---

<p align="center">

**LyricFlow**

*Feel the Music, Follow the Lyrics.* 🎵

Made with ❤️ for KDE Plasma.

</p>
