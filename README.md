# LyricFlow for KDE

A lightweight lyrics widget for KDE Plasma that displays synchronized lyrics for your currently playing music.

LyricFlow monitors MPRIS-compatible music players, retrieves lyrics from LRCLIB, and displays them directly on your KDE Plasma desktop.

## Features

- **Automatic Player Detection** – Detects compatible MPRIS media players.
- **Active Playback Detection** – Starts the backend only when at least one player is actively playing music.
- **Automatic Backend Management** – Stops the backend when playback pauses, stops, or all players close.
- **Synchronized Lyrics** – Displays lyrics synchronized with playback when synchronized lyrics are available.
- **Spotify Integration** – Retrieves current track information through MPRIS.
- **LRCLIB Integration** – Fetches lyrics using the LRCLIB API.
- **Lightweight Background Monitoring** – Uses a small monitoring service to manage the backend.
- **KDE Plasma Integration** – Displays lyrics through a native Plasma widget.
- **Automatic Startup** – The player monitor starts automatically when you log in.

## Requirements

- KDE Plasma 6
- Python 3.11 or newer
- `playerctl`
- `systemd` user services
- An MPRIS-compatible music player, such as:
  - Spotify
  - Brave Browser media playback
  - Other MPRIS-compatible players

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/pralaynaskar/LyricFlow.git
cd LyricFlow
```

### 2. Run the installer

```bash
bash scripts/install.sh
```

The installer automatically:

- Checks the Python version.
- Creates a dedicated Python virtual environment.
- Installs the required dependencies.
- Applies the qasync Python 3.15 compatibility fix.
- Installs the KDE Plasma widget.
- Configures the LyricFlow backend systemd service.
- Configures and enables the automatic player monitor.

### 3. Add the Plasma widget

1. Right-click the KDE Plasma desktop or panel.
2. Select **Add Widgets**.
3. Search for **LyricFlow**.
4. Add the widget to your desktop or panel.

No manual backend startup is required.

## How It Works

LyricFlow uses two systemd user services.

| Service | Purpose |
|---|---|
| `lyricflow-monitor.service` | Monitors MPRIS players and their playback states |
| `lyricflow.service` | Runs the lyrics backend only during active playback |

### Automatic Backend Lifecycle

```text
              User Login
                  |
                  v
        LyricFlow Monitor Starts
                  |
                  v
         Detect MPRIS Players
                  |
                  v
        Check Playback Status
                  |
             +----+----+
             |         |
          Playing   Not Playing
             |         |
             v         v
       Start Backend  Stop Backend
             |
             v
        Fetch Lyrics
             |
             v
       Display in Widget
             |
             v
       Monitor Continues
             |
             v
       Playback Active?
             |
          No / Paused
             |
             v
        Stop Backend
```

The monitor checks player playback states every three seconds.

**Playback behaviour:**

| Player state | Backend behaviour |
|---|---|
| Playing | Starts or remains running |
| Paused | Stops if no other player is playing |
| Stopped | Stops if no other player is playing |
| No player open | Stops |
| Another player is playing | Remains running |

If multiple MPRIS players are available, the backend stays active as long as at least one reports `Playing`.

## Project Structure

```text
LyricFlow/
├── backend/
│   ├── lyrics/
│   ├── manager.py
│   ├── lrclib.py
│   ├── constants.py
│   ├── models.py
│   ├── mpris_service.py
│   ├── lyrics_provider.py
│   └── main.py
│
├── plasmoid/
│   ├── metadata.json
│   └── contents/
│       └── ui/
│           └── main.qml
│
├── scripts/
│   ├── install.sh
│   ├── uninstall.sh
│   └── player-monitor.sh
│
├── docs/
├── LICENSE
└── README.md
```

## Service Management

### Check Player Monitor

```bash
systemctl --user status lyricflow-monitor
```

### Check Backend

```bash
systemctl --user status lyricflow
```

### View Backend Logs

```bash
journalctl --user -u lyricflow -f
```

### View Monitor Logs

```bash
journalctl --user -u lyricflow-monitor -f
```

### Enable Automatic Playback Detection

```bash
systemctl --user enable --now lyricflow-monitor
```

### Disable Automatic Playback Detection

```bash
systemctl --user disable --now lyricflow-monitor
```

### Restart the Monitor

```bash
systemctl --user restart lyricflow-monitor
```

## API

The backend runs locally at:

```text
http://127.0.0.1:5000/
```

Lyrics endpoint:

```text
http://127.0.0.1:5000/lyrics
```

The API is intended for local communication between the backend and Plasma widget.

## Lyrics Provider

LyricFlow uses [LRCLIB](https://lrclib.net/) to retrieve lyrics.

- No API key required.
- Supports synchronized lyrics when available.
- Unsynchronized lyrics may not provide line-by-line playback synchronization.
- Lyrics availability depends on the track and LRCLIB database.

## Technologies Used

- Python
- PySide6
- asyncio
- qasync
- aiohttp
- dbus-fast
- MPRIS
- playerctl
- QML
- KDE Plasma
- systemd
- LRCLIB API

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Author

**Pralay Naskar**

- GitHub: [@pralaynaskar](https://github.com/pralaynaskar)
- Project: [LyricFlow](https://github.com/pralaynaskar/LyricFlow)

---

Made with ❤️ for KDE Plasma and Linux music lovers.
