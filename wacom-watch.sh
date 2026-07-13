#!/bin/bash
# Wait for the Wacom pad to appear via XInput hierarchy events, then run
# wacom-setup.sh. Re-triggers on every disconnect-then-reconnect. Long-
# running; managed as a systemd user service.

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"

SETUP="$(dirname "$(readlink -f "$0")")/wacom-setup.sh"
PAD="Wacom Intuos BT M Pad pad"

# Wait for X to accept connections (service may start before Xorg is ready).
until xinput --list >/dev/null 2>&1; do
    sleep 2
done

present=0
check_and_apply() {
    if xsetwacom --list devices 2>/dev/null | grep -q "$PAD"; then
        if [[ $present -eq 0 ]]; then
            echo "wacom-watch: pad appeared, applying config"
            "$SETUP"
            present=1
        fi
    else
        if [[ $present -eq 1 ]]; then
            echo "wacom-watch: pad gone"
        fi
        present=0
    fi
}

# Handle the case where the tablet is already connected at startup.
check_and_apply

# Listen for device add/remove events. HierarchyChanged fires once per
# sub-device (stylus, eraser, pad, cursor), so we re-check on each event
# and only run setup on the 0->1 transition.
stdbuf -oL xinput test-xi2 --root 2>/dev/null | while read -r line; do
    if [[ "$line" == *"HierarchyChanged"* ]]; then
        # xsetwacom sometimes needs a beat after the XI event to see the
        # device by its full name.
        sleep 0.3
        check_and_apply
    fi
done
