#!/bin/bash

# the desktop owns its cursor and Qt theme, not the base defaults
unset XCURSOR_THEME
ulimit -c 0

# Disable compositing and screen locking
if [ ! -f $HOME/.config/kwinrc ]; then
  kwriteconfig6 --file $HOME/.config/kwinrc --group Compositing --key Enabled false
fi
if [ ! -f $HOME/.config/kscreenlockerrc ]; then
  kwriteconfig6 --file $HOME/.config/kscreenlockerrc --group Daemon --key Autolock false
fi
if [ ! -f $HOME/.config/kdeglobals ]; then
  kwriteconfig6 --file $HOME/.config/kdeglobals --group KDE --key LookAndFeelPackage org.fedoraproject.fedora.desktop
fi

# Setup permissive clipboard rules
KWIN_RULES_FILE="$HOME/.config/kwinrulesrc"
RULE_DESC="wl-clipboard support"
if ! grep -q "$RULE_DESC" "$KWIN_RULES_FILE" 2>/dev/null; then
  echo "Applying KWin clipboard rule..."
  if command -v uuidgen &> /dev/null; then
    RULE_ID=$(uuidgen)
  else
    RULE_ID=$(cat /proc/sys/kernel/random/uuid)
  fi
  count=$(kreadconfig6 --file "$KWIN_RULES_FILE" --group General --key count --default 0)
  new_count=$((count + 1))
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group General --key count "$new_count"
  existing_rules=$(kreadconfig6 --file "$KWIN_RULES_FILE" --group General --key rules)
  if [ -z "$existing_rules" ]; then
    kwriteconfig6 --file "$KWIN_RULES_FILE" --group General --key rules "$RULE_ID"
  else
    kwriteconfig6 --file "$KWIN_RULES_FILE" --group General --key rules "$existing_rules,$RULE_ID"
  fi
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key Description "$RULE_DESC"
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key wmclass "wl-(copy|paste)"
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key wmclassmatch 3
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key skiptaskbar --type bool "true"
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key skiptaskbarrule 2
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key skipswitcher --type bool "true"
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key skipswitcherrule 2
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key fsplevel 3
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key fsplevelrule 2
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key noborder --type bool "true"
  kwriteconfig6 --file "$KWIN_RULES_FILE" --group "$RULE_ID" --key noborderrule 2
fi

# Power related
setterm blank 0
setterm powerdown 0

# Direcotries
mkdir -p "${HOME}/.config/autostart" "${HOME}/.XDG" "${HOME}/.local/share/"
chmod 700 "${HOME}/.XDG"
touch "${HOME}/.local/share/user-places.xbel"
if ! mkdir -p /tmp/.X11-unix 2>/dev/null || ! chmod 1777 /tmp/.X11-unix 2>/dev/null; then
  sudo mkdir -p /tmp/.X11-unix
  sudo chmod 1777 /tmp/.X11-unix
fi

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

# Start user systemd services
if [ -d "$HOME/.config/systemd/user" ]; then
  for service_file in "$HOME/.config/systemd/user/"*.service; do
    if [ -f "$service_file" ]; then
      service_name=$(basename "$service_file")
      echo "Initializing $service_name..."
      /usr/bin/systemctl start "$service_name"
    fi
  done
fi

# Plasma session environment
export XDG_CURRENT_DESKTOP=KDE
export XDG_SESSION_TYPE=wayland
export XDG_MENU_PREFIX=plasma-
export KDE_FULL_SESSION=true
export KDE_SESSION_VERSION=6
KDE_SESSION_UID="$(id -u)"
export KDE_SESSION_UID
export QT_QPA_PLATFORM=wayland
unset DISPLAY
export DISPLAY=:0
export SHELL=/bin/bash
export MOZ_ENABLE_WAYLAND=0
export KWIN_WAYLAND_NO_PERMISSION_CHECKS=1
XCURSOR_THEME=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme --default breeze_cursors)
XCURSOR_SIZE=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorSize --default 24)
export XCURSOR_THEME XCURSOR_SIZE
if [ "${PELORUS,,}" == "true" ]; then
  export QT_ACCESSIBILITY=1
  export QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1
  export GTK_MODULES=gail:atk-bridge
fi
if [[ "${LC_ALL:-en_US.UTF-8}" == "en_US.UTF-8" ]]; then
  KDE_LANG=$(kreadconfig6 --file plasma-localerc --group Formats --key LANG)
  KDE_LANGUAGE=$(kreadconfig6 --file plasma-localerc --group Translations --key LANGUAGE)
  if [[ -n "${KDE_LANG}" ]]; then
    unset LC_ALL
    export LANG="${KDE_LANG}"
  fi
  if [[ -n "${KDE_LANGUAGE}" ]]; then
    export LANGUAGE="${KDE_LANGUAGE}"
  fi
fi

# Plasma environment scripts
for ENV_SCRIPT in /etc/xdg/plasma-workspace/env/*.sh "${HOME}"/.config/plasma-workspace/env/*.sh; do
  if [ -r "${ENV_SCRIPT}" ]; then
    # shellcheck disable=SC1090
    . "${ENV_SCRIPT}"
  fi
done

# Global theme defaults layer
mkdir -p "${HOME}/.config/kdedefaults"
export XDG_CONFIG_DIRS="${HOME}/.config/kdedefaults:${XDG_CONFIG_DIRS:-/etc/xdg}"

# CPU rendering: with no render node
if [ -z "$(ls /dev/dri/renderD* /dev/nvidia0 2>/dev/null)" ]; then
  CPU_SHARE=$(nproc)
  if read -r QUOTA PERIOD < /sys/fs/cgroup/cpu.max 2>/dev/null && [ "${QUOTA}" != "max" ]; then
    CPU_SHARE=$(( (QUOTA + PERIOD - 1) / PERIOD ))
  elif [ -r /sys/fs/cgroup/cpu/cpu.cfs_quota_us ]; then
    QUOTA=$(cat /sys/fs/cgroup/cpu/cpu.cfs_quota_us)
    PERIOD=$(cat /sys/fs/cgroup/cpu/cpu.cfs_period_us)
    if [ "${QUOTA}" -gt 0 ] && [ "${PERIOD}" -gt 0 ]; then
      CPU_SHARE=$(( (QUOTA + PERIOD - 1) / PERIOD ))
    fi
  fi
  [ "${CPU_SHARE}" -lt 1 ] && CPU_SHARE=1
  [ "${CPU_SHARE}" -gt 8 ] && CPU_SHARE=8
  export LP_NUM_THREADS="${LP_NUM_THREADS:-${CPU_SHARE}}"
  kwriteconfig6 --file "${HOME}/.config/kdedefaults/kwinrc" --group Plugins --key translucencyEnabled --type bool false
  kwriteconfig6 --file "${HOME}/.config/kdedefaults/breezerc" --group Common --key ShadowSize ShadowNone
  echo "[startwm] No render node: llvmpipe on ${LP_NUM_THREADS} threads, Qt Quick software backend, shadows and translucency off"
fi

# Setup application DB
kbuildsycoca6

export SELKIES_WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"

# Plasma session init function
start_session() {
  PIDS=()
  KWIN_PID=""
  PLASMA_PID=""
  KWIN_SOCKET=""
  SOCKET_INDEX=0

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
    if [ -n "${KWIN_PID}" ] && ! kill -0 "${KWIN_PID}" 2>/dev/null && [ -n "${KWIN_SOCKET}" ]; then
      rm -f "${XDG_RUNTIME_DIR}/${KWIN_SOCKET}" "${XDG_RUNTIME_DIR}/${KWIN_SOCKET}.lock"
    fi
  }
  trap cleanup EXIT
  trap 'exit 143' INT TERM HUP

  # Compositor, nested in selkies, provides a free wayland socket and :0
  KWIN_SOCKET="wayland-${SOCKET_INDEX}"
  while [ "${KWIN_SOCKET}" = "${SELKIES_WAYLAND_DISPLAY}" ] || [ -e "${XDG_RUNTIME_DIR}/${KWIN_SOCKET}" ] || [ -e "${XDG_RUNTIME_DIR}/${KWIN_SOCKET}.lock" ]; do
    SOCKET_INDEX=$((SOCKET_INDEX + 1))
    KWIN_SOCKET="wayland-${SOCKET_INDEX}"
  done
  if [ -f /tmp/.X0-lock ]; then
    LOCK_PID=$(tr -dc '0-9' < /tmp/.X0-lock 2>/dev/null)
    if [ -z "${LOCK_PID}" ] || ! kill -0 "${LOCK_PID}" 2>/dev/null; then
      rm -f /tmp/.X0-lock /tmp/.X11-unix/X0
    fi
  elif [ -S /tmp/.X11-unix/X0 ]; then
    rm -f /tmp/.X11-unix/X0
  fi
  WAYLAND_DISPLAY="${SELKIES_WAYLAND_DISPLAY}" kwin_wayland --no-lockscreen --xwayland --socket "${KWIN_SOCKET}" &
  KWIN_PID=$!
  PIDS+=("${KWIN_PID}")
  for _ in $(seq 1 100); do
    if ! kill -0 "${KWIN_PID}" 2>/dev/null; then
      return 1
    fi
    if [ -S "${XDG_RUNTIME_DIR}/${KWIN_SOCKET}" ]; then
      break
    fi
    sleep 0.1
  done
  if [ ! -S "${XDG_RUNTIME_DIR}/${KWIN_SOCKET}" ]; then
    return 1
  fi
  export WAYLAND_DISPLAY="${KWIN_SOCKET}"
  dbus-update-activation-environment --all
  # selkies runs pipewire and wireplumber when the image ships them, only start them where it did not
  if [ ! -S "${XDG_RUNTIME_DIR}/pipewire-0" ]; then
    pipewire &
    PIDS+=($!)
    for _ in $(seq 1 100); do
      if [ -S "${XDG_RUNTIME_DIR}/pipewire-0" ]; then
        break
      fi
      sleep 0.1
    done
    LD_PRELOAD= wireplumber &
    PIDS+=($!)
  fi
  kcminit_startup
  kded6 &
  PIDS+=($!)
  if [ "${PELORUS,,}" == "true" ]; then
    dbus-send --session --dest=org.a11y.Bus --type=method_call \
      --print-reply /org/a11y/bus org.freedesktop.DBus.Properties.Set \
      string:org.a11y.Status string:IsEnabled variant:boolean:true 2>/dev/null || true
    pelorus &
    PIDS+=($!)
  fi
  xembedsniproxy &
  PIDS+=($!)
  plasmashell &
  PLASMA_PID=$!
  PIDS+=("${PLASMA_PID}")
  for _ in $(seq 1 300); do
    if ! kill -0 "${KWIN_PID}" 2>/dev/null || ! kill -0 "${PLASMA_PID}" 2>/dev/null; then
      return 1
    fi
    if dbus-send --session --print-reply --dest=org.freedesktop.DBus \
      /org/freedesktop/DBus org.freedesktop.DBus.NameHasOwner \
      string:org.kde.plasmashell 2>/dev/null | grep -q true; then
      break
    fi
    sleep 0.1
  done
  xdg-user-dirs-update
  gmenudbusmenuproxy &
  PIDS+=($!)
  xhost +si:localuser:root
  for ENTRY in "${HOME}"/.config/autostart/*.desktop; do
    if [ ! -f "${ENTRY}" ] || grep -q "^Hidden=true" "${ENTRY}"; then
      continue
    fi
    ENTRY_CMD=$(grep -m1 "^Exec=" "${ENTRY}" | cut -d= -f2- | sed 's/ %[a-zA-Z]//g')
    if [ -n "${ENTRY_CMD}" ]; then
      bash -c "${ENTRY_CMD}" &
    fi
  done
  wait -n "${KWIN_PID}" "${PLASMA_PID}"
}
exec dbus-run-session bash -c "$(declare -f start_session); start_session" > /dev/null 2>&1
