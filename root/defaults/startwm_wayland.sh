#!/usr/bin/with-contenv bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME QT_QPA_PLATFORMTHEME

# Purge default labwc config
rm -Rf $HOME/.config/labwc

# Start DE
WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}" exec startxfce4 --wayland > /dev/null 2>&1
