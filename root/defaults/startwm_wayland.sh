#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME

# the session runs on its own Xwayland on :1
SELKIES_WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export DISPLAY=:1
export XDG_SESSION_TYPE=x11
unset WAYLAND_DISPLAY

# Disable compositing and screen locking
if [ ! -f $HOME/.config/kwinrc ]; then
  kwriteconfig6 --file $HOME/.config/kwinrc --group Compositing --key Enabled false
fi
if [ ! -f $HOME/.config/kscreenlockerrc ]; then
  kwriteconfig6 --file $HOME/.config/kscreenlockerrc --group Daemon --key Autolock false
fi

# Power related
setterm blank 0
setterm powerdown 0

# Direcotries
sudo rm -f /usr/share/dbus-1/system-services/org.freedesktop.UDisks2.service
mkdir -p "${HOME}/.config/autostart" "${HOME}/.XDG" "${HOME}/.local/share/"
chmod 700 "${HOME}/.XDG"
touch "${HOME}/.local/share/user-places.xbel"

# Create startup script if it does not exist (keep in sync with openbox)
STARTUP_FILE="${HOME}/.config/autostart/autostart.desktop"
if [ ! -f "${STARTUP_FILE}" ]; then
  echo "[Desktop Entry]" > $STARTUP_FILE
  echo "Exec=bash /config/.config/openbox/autostart" >> $STARTUP_FILE
  echo "Icon=dialog-scripts" >> $STARTUP_FILE
  echo "Name=autostart" >> $STARTUP_FILE
  echo "Path=" >> $STARTUP_FILE
  echo "Type=Application" >> $STARTUP_FILE
  echo "X-KDE-AutostartScript=true" >> $STARTUP_FILE
  chmod +x $STARTUP_FILE
fi

# Start DE
PIDS=()
XWAYLAND_PID=""
cleanup() {
  trap - EXIT INT TERM HUP
  if [ "${#PIDS[@]}" -gt 0 ]; then
    for pid in "${PIDS[@]}"; do
      kill "${pid}" 2>/dev/null || true
    done
    for _ in $(seq 1 50); do
      local alive=0
      for pid in "${PIDS[@]}"; do
        if kill -0 "${pid}" 2>/dev/null; then
          alive=1
          break
        fi
      done
      [ "${alive}" -eq 0 ] && break
      sleep 0.1
    done
    for pid in "${PIDS[@]}"; do
      kill -9 "${pid}" 2>/dev/null || true
    done
    wait "${PIDS[@]}" 2>/dev/null || true
  fi
  if [ -n "${XWAYLAND_PID}" ] && ! kill -0 "${XWAYLAND_PID}" 2>/dev/null; then
    rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
  fi
}
trap cleanup EXIT
trap 'exit 143' INT TERM HUP

if [ -f /tmp/.X1-lock ]; then
  LOCK_PID=$(tr -dc '0-9' < /tmp/.X1-lock 2>/dev/null)
  if [ -z "${LOCK_PID}" ] || ! kill -0 "${LOCK_PID}" 2>/dev/null; then
    rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
  fi
elif [ -S /tmp/.X11-unix/X1 ]; then
  rm -f /tmp/.X11-unix/X1
fi

WAYLAND_DISPLAY="${SELKIES_WAYLAND_DISPLAY}" Xwayland :1 &
XWAYLAND_PID=$!
PIDS+=("${XWAYLAND_PID}")
for _ in $(seq 1 100); do
  if ! kill -0 "${XWAYLAND_PID}" 2>/dev/null; then
    exit 1
  fi
  if [ -S /tmp/.X11-unix/X1 ]; then
    break
  fi
  sleep 0.1
done
if [ ! -S /tmp/.X11-unix/X1 ]; then
  exit 1
fi

dbus-launch --exit-with-session /usr/bin/startplasma-x11 > /dev/null 2>&1 &
SESSION_PID=$!
PIDS+=("${SESSION_PID}")
wait -n "${XWAYLAND_PID}" "${SESSION_PID}"
