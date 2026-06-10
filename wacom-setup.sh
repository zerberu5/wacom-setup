#!/bin/bash
export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-/home/jamie/.Xauthority}"

PAD="Wacom Intuos BT M Pad pad"
STYLUS="Wacom Intuos BT M Pen stylus"
ERASER="Wacom Intuos BT M Pen eraser"
MONITOR="HDMI-1"

for i in {1..20}; do
    if xsetwacom --list devices | grep -q "$PAD"; then
        break
    fi
    sleep 1
done

xsetwacom --set "$PAD" Button 1 "key b"
xsetwacom --set "$PAD" Button 2 "key f"
xsetwacom --set "$PAD" Button 3 "key u"
xsetwacom --set "$PAD" Button 8 "key c"

if xrandr --listmonitors | grep -q "$MONITOR"; then
    xsetwacom --set "$STYLUS" MapToOutput "$MONITOR"
    xsetwacom --set "$ERASER" MapToOutput "$MONITOR"
fi
