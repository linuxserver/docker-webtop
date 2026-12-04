FROM ghcr.io/linuxserver/baseimage-selkies:debiantrixie

# set version label
ARG BUILD_DATE
ARG VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="Debian MATE"

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/webtop-logo.png && \
  echo "**** install packages ****" && \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive \
  apt-get install -y --no-install-recommends \
    7zip \
    atril \
    caja-open-terminal \
    caja-rename \
    caja-sendto \
    caja-wallpaper \
    chromium \
    chromium-l10n \
    engrampa \
    eom \
    fonts-liberation \
    mate-applets \
    mate-calc \
    mate-desktop-environment-core \
    mate-media \
    mate-notification-daemon \
    mate-system-monitor \
    mate-utils \
    mozo \
    pluma \
    unzip \
    xdg-user-dirs \
    xwayland \
    zip && \
  echo "**** application tweaks ****" && \
  sed -i \
    's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' \
    /usr/share/applications/chromium.desktop && \
  echo "**** mate tweaks ****" && \
  rm -f \
    /etc/xdg/autostart/mate-power-manager.desktop \
    /etc/xdg/autostart/mate-screensaver.desktop \
    /usr/share/dbus-1/services/org.knopwob.dunst.service \
    /usr/share/dbus-1/services/org.mate.ScreenSaver.service && \
  echo "**** cleanup ****" && \
  apt-get autoclean && \
  rm -rf \
    /config/.cache \
    /usr/bin/mate-screensaver \
    /usr/share/gvfs/remote-volume-monitors/* \
    /var/lib/apt/lists/* \
    /var/tmp/* \
    /tmp/*

# add local files
COPY /root /

# ports and volumes
EXPOSE 3000
VOLUME /config
