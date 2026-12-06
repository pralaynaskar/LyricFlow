#!/bin/bash
# LyricFlow for KDE — Uninstall Script

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PLASMOID_ID="org.pralay.lyricflow"
PLASMOID_DEST="$HOME/.local/share/plasma/plasmoids/$PLASMOID_ID"

SYSTEMD_DIR="$HOME/.config/systemd/user"
BACKEND_SERVICE="$SYSTEMD_DIR/lyricflow.service"
MONITOR_SERVICE="$SYSTEMD_DIR/lyricflow-monitor.service"

CACHE_DIR="$HOME/.cache/lyricflow"
DATA_DIR="$HOME/.local/share/lyricflow"

echo ""
echo "╔══════════════════════════════════════╗"
echo "║    LyricFlow for KDE — Uninstall    ║"
echo "╚══════════════════════════════════════╝"
echo ""

# ── Step 1: Stop and remove systemd services ──────────────────────────────────
echo -e "${YELLOW}[1/3] Stopping systemd services...${NC}"

# Stop monitor first to prevent it restarting the backend.
systemctl --user disable --now lyricflow-monitor.service 2>/dev/null || true

# Stop backend.
systemctl --user stop lyricflow.service 2>/dev/null || true

# Remove service files.
rm -f "$MONITOR_SERVICE"
rm -f "$BACKEND_SERVICE"

# Reload systemd.
systemctl --user daemon-reload

# Reset failed states.
systemctl --user reset-failed lyricflow-monitor.service 2>/dev/null || true
systemctl --user reset-failed lyricflow.service 2>/dev/null || true

echo -e "${GREEN}✓ Both services removed${NC}"

# ── Step 2: Remove plasmoid ────────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}[2/3] Removing plasmoid...${NC}"

rm -rf "$PLASMOID_DEST"

echo -e "${GREEN}✓ Plasmoid removed${NC}"

# ── Step 3: Clean up cache and application data ───────────────────────────────
echo ""
echo -e "${YELLOW}[3/3] Cleaning up application data...${NC}"

rm -rf "$CACHE_DIR"
rm -rf "$DATA_DIR"

echo -e "${GREEN}✓ Cache and application data cleared${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo "╔══════════════════════════════════════╗"
echo "║       Uninstallation complete!       ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "LyricFlow has been successfully uninstalled."
echo "The project source directory has not been deleted."
echo ""
echo "You may log out and back in to fully reload Plasma."
echo ""
