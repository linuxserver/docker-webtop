#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME QT_QPA_PLATFORMTHEME

# the session runs on its own Xwayland on :1
export DISPLAY=:1
export XDG_SESSION_TYPE=x11
unset WAYLAND_DISPLAY

# Launch DE
setterm blank 0
setterm powerdown 0
WAYLAND_DISPLAY=wayland-1 Xwayland :1 &
sleep 2
/usr/bin/dbus-launch /usr/bin/mate-session > /dev/null 2>&1
