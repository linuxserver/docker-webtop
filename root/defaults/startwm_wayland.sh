#!/usr/bin/env bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME

# Start DE
ulimit -c 0
export XCURSOR_THEME=breeze
export XCURSOR_SIZE=24
export XKB_DEFAULT_LAYOUT=us
export XKB_DEFAULT_RULES=evdev
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=LXQt:labwc:wlroots

if [ "${PELORUS,,}" == "true" ]; then
  export QT_ACCESSIBILITY=1
  export QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1
  export GTK_MODULES=gail:atk-bridge
  export MOZ_ENABLE_WAYLAND=0
  start_session() {
    PIDS=()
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
    }
    trap cleanup EXIT
    trap 'exit 143' INT TERM HUP

    /usr/libexec/at-spi2-registryd &
    PIDS+=($!)
    pelorus &
    PELORUS_PID=$!
    PIDS+=("${PELORUS_PID}")
    labwc -S "lxqt-session -w /bin/true" &
    LABWC_PID=$!
    PIDS+=("${LABWC_PID}")
    wait -n "${LABWC_PID}" "${PELORUS_PID}"
  }
  exec dbus-run-session bash -c "$(declare -f start_session); start_session" > /dev/null 2>&1
else
  exec dbus-run-session labwc -S "lxqt-session -w /bin/true" > /dev/null 2>&1
fi
