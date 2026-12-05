# syntax=docker/dockerfile:1

FROM ghcr.io/linuxserver/baseimage-selkies:alpine325

# set version label
ARG BUILD_DATE
ARG VERSION
ARG KDE_VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="Alpine KDE" \
    PIXELFLUX_WAYLAND=true \
    QT_QPA_PLATFORMTHEME=kde

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/webtop-logo.png && \
  echo "**** install build packages ****" && \
  apk add --no-cache --upgrade --virtual=build-dependencies \
    cargo \
    libcap-utils \
    rust && \
  echo "**** install packages ****" && \
  apk add --no-cache \
    aurorae \
    breeze \
    chromium \
    discover \
    firefox \
    kde-applications-base \
    kquickcharts \
    kvantum \
    papirus-icon-theme \
    pipewire \
    plasma-desktop \
    plasma-pa \
    polkit \
    systemsettings \
    wireplumber \
    xdg-desktop-portal \
    xdg-desktop-portal-kde \
    xdg-user-dirs \
    xhost \
    xsettingsd \
    xwayland && \
  cargo install \
    wl-clipboard-rs-tools && \
  echo "**** replace wl-clipboard with rust ****" && \
  mv \
    /config/.cargo/bin/wl-* \
    /usr/bin/ && \
  echo "**** kde tweaks ****" && \
  if getcap /usr/bin/kwin_wayland | grep -q cap; then \
    setcap -r /usr/bin/kwin_wayland; \
  fi && \
  rm -f \
    /usr/share/dbus-1/system-services/org.freedesktop.UDisks2.service && \
  echo "**** cleanup ****" && \
  apk del --purge \
    build-dependencies && \
  rm -rf \
    /config/.cargo \
    /config/.cache \
    /etc/xdg/autostart/* \
    /etc/xdg/Xwayland-session.d/00-pulseaudio-x11 \
    /tmp/*

# add local files
COPY /root /
COPY --from=ghcr.io/linuxserver/selkies-layers:amd64-alpine325-kwin / /

# ports and volumes
EXPOSE 3001

VOLUME /config
