#!/usr/bin/env bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME

# Start DE
export XDG_CURRENT_DESKTOP=LXQt
exec dbus-launch --exit-with-session lxqt-session -w /usr/bin/openbox-session > /dev/null 2>&1
