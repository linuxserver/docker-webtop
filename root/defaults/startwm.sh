#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME QT_QPA_PLATFORMTHEME

# Launch DE
setterm blank 0
setterm powerdown 0
exec /usr/bin/mate-session > /dev/null 2>&1
