#!/bin/bash
# Watch for the Wacom pad to appear (i.e. tablet connected and registered
# by X), then run wacom-setup.sh. Trigger again on every disconnect-then-
# reconnect. Long-running; managed as a systemd user service.

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"

SETUP="$(dirname "$(readlink -f "$0")")/wacom-setup.sh"
PAD="Wacom Intuos BT M Pad pad"

present=0
while true; do
    if xsetwacom --list devices 2>/dev/null | grep -q "$PAD"; then
        if [[ $present -eq 0 ]]; then
            "$SETUP"
            present=1
        fi
    else
        present=0
    fi
    sleep 2
done
