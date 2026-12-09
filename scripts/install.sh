#!/bin/bash
# LyricFlow for KDE — Install Script
# ------------------------------------
# Installs the plasmoid and sets up the backend as a systemd user service.

set -e  # Exit on any error

# ── Colours ──────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Colour

# ── Paths ─────────────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
PLASMOID_ID="org.pralay.lyricflow"
PLASMOID_DEST="$HOME/.local/share/plasma/plasmoids/$PLASMOID_ID"
SYSTEMD_DIR="$HOME/.config/systemd/user"
SERVICE_FILE="$SYSTEMD_DIR/lyricflow.service"
BACKEND_MAIN="$PROJECT_DIR/backend/main.py"
VENV_DIR="$HOME/.local/share/lyricflow/venv"
VENV_PYTHON="$VENV_DIR/bin/python"

echo ""
echo "╔══════════════════════════════════════╗"
echo "║     LyricFlow for KDE — Install      ║"
echo "╚══════════════════════════════════════╝"
echo ""

# ── Step 1: Check Python ──────────────────────────────────────────────────────
echo -e "${YELLOW}[1/5] Checking Python...${NC}"
if ! command -v python3 &>/dev/null; then
    echo -e "${RED}✗ Python3 not found. Please install Python 3.11 or higher.${NC}"
    exit 1
fi

if ! python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'; then
    echo -e "${RED}✗ Python 3.11 or higher is required.${NC}"
    exit 1
fi

PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')

if ! command -v playerctl &>/dev/null; then
    echo -e "${RED}✗ playerctl is not installed.${NC}"
    echo "Install it with: sudo dnf install playerctl"
    exit 1
fi

echo -e "${GREEN}✓ Python $PYTHON_VERSION found${NC}"

for file in "$BACKEND_MAIN" "$PROJECT_DIR/plasmoid/metadata.json" "$PROJECT_DIR/plasmoid/contents/ui/main.qml"; do
    if [ ! -f "$file" ]; then
        echo -e "${RED}✗ Required file not found: $file${NC}"
        exit 1
    fi
done

echo -e "${GREEN}✓ Required project files found${NC}"

# ── Step 2: Install Python dependencies ───────────────────────────────────────
echo ""
echo -e "${YELLOW}[2/5] Installing Python dependencies...${NC}"
mkdir -p "$(dirname "$VENV_DIR")"
python3 -m venv "$VENV_DIR"
"$VENV_PYTHON" -m pip install --quiet --upgrade pip
"$VENV_PYTHON" -m pip install --quiet PySide6 aiohttp dbus-fast qasync

# ── qasync Python 3.15 compatibility ─────────────────────────────────────────
echo -e "${YELLOW}Applying qasync compatibility fix...${NC}"

"$VENV_PYTHON" - <<'PYQ'
import inspect
import shutil
from pathlib import Path
from qasync import _QEventLoop

p = Path(inspect.getfile(_QEventLoop))
s = p.read_text()

replacements = [
    ("def _add_reader(self, fd, callback, *args):",
     "def _add_reader(self, fd, callback, *args, context=None):"),
    ("def _add_writer(self, fd, callback, *args):",
     "def _add_writer(self, fd, callback, *args, context=None):"),
    ("self._read_notifiers, notifier, fd, callback, args",
     "self._read_notifiers, notifier, fd, callback, args, context"),
    ("self._write_notifiers, notifier, fd, callback, args",
     "self._write_notifiers, notifier, fd, callback, args, context"),
    ("def __on_notifier_ready(self, notifiers, notifier, fd, callback, args):",
     "def __on_notifier_ready(self, notifiers, notifier, fd, callback, args, context=None):"),
    (
        "self.call_soon(\n"
        "            self.__notifier_cb_wrapper, notifiers, notifier, fd, callback, args\n"
        "        )",
        "self.call_soon(\n"
        "            self.__notifier_cb_wrapper, notifiers, notifier, fd, callback, args,\n"
        "            context=context\n"
        "        )"
    ),
]

if all(new in s for _, new in replacements):
    print("✓ qasync compatibility fix already applied")
else:
    for old, new in replacements:
        if s.count(old) != 1:
            raise SystemExit(
                f"ERROR: Expected exactly one match for: {old!r}. "
                "qasync source may have changed; patch aborted."
            )

    backup = p.with_suffix(".py.pre-context-fix.bak")
    if not backup.exists():
        shutil.copy2(p, backup)

    for old, new in replacements:
        s = s.replace(old, new, 1)

    p.write_text(s)
    print("✓ qasync Python 3.15 compatibility fix applied")
PYQ

echo -e "${GREEN}✓ qasync compatibility checked${NC}"
echo -e "${GREEN}✓ Dependencies installed${NC}"

# ── Step 3: Install plasmoid ──────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}[3/5] Installing plasmoid...${NC}"

if [ ! -d "$PROJECT_DIR/plasmoid" ]; then
    echo -e "${RED}✗ plasmoid/ directory not found. Are you running this from the repo root?${NC}"
    exit 1
fi

STAGING_DIR="${PLASMOID_DEST}.staging"
BACKUP_DIR="${PLASMOID_DEST}.backup"

rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR"

cp -r "$PROJECT_DIR/plasmoid/contents" "$STAGING_DIR/"
cp "$PROJECT_DIR/plasmoid/metadata.json" "$STAGING_DIR/"

python3 - "$STAGING_DIR/metadata.json" <<'PYMETA'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as f:
    metadata = json.load(f)

if metadata.get("KPackageStructure") != "Plasma/Applet":
    raise SystemExit("ERROR: Invalid Plasma package structure")

if metadata.get("KPlugin", {}).get("Id") != "org.pralay.lyricflow":
    raise SystemExit("ERROR: Package is not the stable LyricFlow widget")
PYMETA

rm -rf "$BACKUP_DIR"
if [ -d "$PLASMOID_DEST" ]; then
    mv "$PLASMOID_DEST" "$BACKUP_DIR"
fi

if mv "$STAGING_DIR" "$PLASMOID_DEST"; then
    rm -rf "$BACKUP_DIR"
else
    [ ! -d "$BACKUP_DIR" ] || mv "$BACKUP_DIR" "$PLASMOID_DEST"
    echo -e "${RED}✗ Installation failed; previous widget restored${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Stable plasmoid installed to $PLASMOID_DEST${NC}"

# ── Step 4: Configure player monitor and backend ──────────────────────────────
echo ""
echo -e "${YELLOW}[4/5] Setting up automatic player detection...${NC}"

mkdir -p "$SYSTEMD_DIR"

# Backend service: starts only when requested by the monitor.
cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=LyricFlow Backend
Documentation=https://github.com/pralaynaskar/LyricFlow
StartLimitBurst=5
StartLimitIntervalSec=60

[Service]
Type=simple
WorkingDirectory=$PROJECT_DIR
ExecStart=$VENV_PYTHON $BACKEND_MAIN
Restart=on-failure
RestartSec=10
EOF

# Player monitor service.
cat > "$SYSTEMD_DIR/lyricflow-monitor.service" <<EOF
[Unit]
Description=LyricFlow Player Monitor
After=default.target

[Service]
Type=simple
ExecStart=$PROJECT_DIR/scripts/player-monitor.sh
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user disable --now lyricflow.service 2>/dev/null || true
systemctl --user enable --now lyricflow-monitor.service

echo -e "${GREEN}✓ Player monitor enabled${NC}"
echo -e "${GREEN}✓ Backend will start only when a player is detected${NC}"

# ── Step 5: Finish ────────────────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}[5/5] Finalizing installation...${NC}"
echo -e "${GREEN}✓ Installation files are ready${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}╔══════════════════════════════════════╗${NC}"
echo -e "${GREEN}║     Installation complete!           ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════╝${NC}"
echo ""
echo "Next steps:"
echo "  1. Start a music player; LyricFlow starts automatically."
echo "  2. Add the widget:     Right-click panel → Add Widgets → search 'LyricFlow'"

echo ""
echo "To check backend status:"
echo "  systemctl --user status lyricflow"
echo ""
echo "To disable automatic monitoring:"
echo "  systemctl --user disable --now lyricflow-monitor.service"
echo ""
echo "To view backend logs:"
echo "  journalctl --user -u lyricflow -f"
echo ""
