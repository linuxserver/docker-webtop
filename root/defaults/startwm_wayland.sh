#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME QT_QPA_PLATFORMTHEME
ulimit -c 0

# Launch DE
setterm blank 0
setterm powerdown 0
WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}" exec dbus-launch --exit-with-session /usr/bin/sway --unsupported-gpu > /dev/null 2>&1
