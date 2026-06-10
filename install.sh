#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root. sudo will be invoked only to remove a legacy udev rule (if any)." >&2
    exit 1
fi

WATCH_PATH="$SCRIPT_DIR/wacom-watch.sh"
SETUP_PATH="$SCRIPT_DIR/wacom-setup.sh"
SERVICE_DIR="$HOME/.config/systemd/user"
SERVICE_FILE="$SERVICE_DIR/wacom-setup.service"
LEGACY_UDEV="/etc/udev/rules.d/99-wacom-setup.rules"

chmod +x "$SETUP_PATH" "$WATCH_PATH"

# --- systemd user service ---
mkdir -p "$SERVICE_DIR"
sed "s|__WATCH_PATH__|$WATCH_PATH|g" \
    "$SCRIPT_DIR/wacom-setup.service" > "$SERVICE_FILE"
systemctl --user daemon-reload
systemctl --user enable wacom-setup.service
systemctl --user restart wacom-setup.service

# --- clean up legacy udev rule from an earlier install, if present ---
if [[ -f "$LEGACY_UDEV" ]]; then
    echo "Removing legacy udev rule at $LEGACY_UDEV (sudo)..."
    sudo rm -f "$LEGACY_UDEV"
    sudo udevadm control --reload
fi

echo
echo "Installed."
echo "  - Setup script:   $SETUP_PATH"
echo "  - Watcher:        $WATCH_PATH"
echo "  - User service:   $SERVICE_FILE  (running)"
echo
echo "Logs:  journalctl --user -u wacom-setup.service -f"
