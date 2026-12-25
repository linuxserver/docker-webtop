#!/usr/bin/with-contenv bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME QT_QPA_PLATFORMTHEME

# the session runs on its own Xwayland on :1
SELKIES_WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export DISPLAY=:1
export XDG_SESSION_TYPE=x11
unset WAYLAND_DISPLAY

# Default settings
if [ ! -d "${HOME}"/.config/xfce4/xfconf/xfce-perchannel-xml ]; then
  mkdir -p "${HOME}"/.config/xfce4/xfconf/xfce-perchannel-xml
  cp /defaults/xfce/* "${HOME}"/.config/xfce4/xfconf/xfce-perchannel-xml/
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

dbus-launch --exit-with-session /usr/bin/xfce4-session > /dev/null 2>&1 &
SESSION_PID=$!
PIDS+=("${SESSION_PID}")
wait -n "${XWAYLAND_PID}" "${SESSION_PID}"
