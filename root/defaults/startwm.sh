#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME QT_QPA_PLATFORMTHEME

# Disable blanking
setterm blank 0
setterm powerdown 0

# Start DE
exec dbus-launch --exit-with-session /usr/bin/mate-session > /dev/null 2>&1
