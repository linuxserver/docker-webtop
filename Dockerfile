# syntax=docker/dockerfile:1
FROM ghcr.io/linuxserver/baseimage-selkies:fedora44

# set version label
ARG BUILD_DATE
ARG VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="Fedora KDE" \
    PIXELFLUX_WAYLAND=true \
    QT_QPA_PLATFORMTHEME=kde

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/webtop-logo.png && \
  echo "**** install packages ****" && \
  dnf install -y --setopt=install_weak_deps=False --best \
    aurorae \
    breeze-icon-theme \
    cargo \
    chromium \
    dolphin \
    kde-gtk-config \
    kde-settings-pulseaudio \
    kde-wallpapers \
    kdialog \
    kfind \
    kmenuedit \
    konsole5 \
    kvantum \
    kwrite \
    papirus-icon-theme \
    pipewire \
    plasma-breeze \
    plasma-desktop \
    plasma-discover \
    plasma-discover-packagekit \
    plasma-systemmonitor \
    qt5-qtscript \
    wireplumber \
    xdg-desktop-portal \
    xdg-desktop-portal-kde \
    xdg-user-dirs \
    xhost \
    xorg-x11-server-Xwayland \
    xsettingsd && \
  cargo install \
    wl-clipboard-rs-tools && \
  echo "**** replace wl-clipboard with rust ****" && \
  mv \
    /config/.cargo/bin/wl-* \
    /usr/bin/ && \
  echo "**** application tweaks ****" && \
  sed -i \
    's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' \
    /usr/share/applications/chromium-browser.desktop && \
  setcap -r \
    /usr/sbin/kwin_wayland && \
  ln -s \
    /usr/sbin/qdbus-qt6 \
    /usr/sbin/qdbus6 && \
  echo "**** kde tweaks ****" && \
  rm -f \
    /etc/xdg/autostart/at-spi-dbus-bus.desktop \
    /etc/xdg/autostart/gmenudbusmenuproxy.desktop \
    /etc/xdg/autostart/polkit-kde-authentication-agent-1.desktop \
    /etc/xdg/autostart/powerdevil.desktop \
    /usr/share/dbus-1/system-services/org.freedesktop.UDisks2.service && \
  sed -i \
    -e '/^InputMethod/d' \
    -e '/^VirtualKeyboardEnabled/d' \
    /usr/share/kde-settings/kde-profile/default/xdg/kwinrc && \
  echo "**** cleanup ****" && \
  dnf autoremove -y && \
  dnf clean all && \
  rm -rf \
    /config/.cargo \
    /config/.cache \
    /tmp/*

# add local files
COPY /root /
COPY --from=ghcr.io/linuxserver/selkies-layers:amd64-fedora44-kwin / /

# ports and volumes
EXPOSE 3001
VOLUME /config
