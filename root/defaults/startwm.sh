#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME

xterm -e sh -c 'echo "X11 mode is not supported on Fedora KDE, Plasma 6.8 no longer ships an X11 session. Set PIXELFLUX_WAYLAND=true to use Wayland mode"; sleep infinity'
