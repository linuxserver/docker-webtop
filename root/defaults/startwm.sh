#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME

xterm -e sh -c 'echo "X11 mode is not supported on Alpine KDE, kwin-x11 is no longer packaged for Alpine. Set PIXELFLUX_WAYLAND=true to use Wayland mode"; sleep infinity'
