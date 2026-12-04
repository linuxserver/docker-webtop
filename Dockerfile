FROM ghcr.io/linuxserver/baseimage-selkies:arch

# set version label
ARG BUILD_DATE
ARG VERSION
ARG XFCE_VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="Arch XFCE"

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/webtop-logo.png && \
  echo "**** install packages ****" && \
  pacman -Sy --noconfirm --needed \
    7zip \
    atril \
    chromium \
    gvfs \
    labwc \
    mousepad \
    pavucontrol \
    ristretto \
    thunar-archive-plugin \
    unzip \
    xarchiver \
    xdg-user-dirs \
    xfce4 \
    xfce4-notifyd \
    xfce4-pulseaudio-plugin \
    xfce4-screenshooter \
    xfce4-taskmanager \
    xorg-xwayland \
    zip && \
  echo "**** drop labwc file caps, containers do not grant CAP_SYS_NICE ****" && \
  setcap -r /usr/bin/labwc && \
  echo "**** xfce tweaks ****" && \
  sed -i \
    's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' \
    /usr/share/applications/chromium.desktop && \
  mv \
    /usr/bin/exo-open \
    /usr/bin/exo-open-real && \
  rm -f \
    /etc/xdg/autostart/xfce-polkit.desktop \
    /etc/xdg/autostart/xfce4-power-manager.desktop \
    /etc/xdg/autostart/xscreensaver.desktop \
    /usr/share/dbus-1/services/org.knopwob.dunst.service \
    /usr/share/xfce4/panel/plugins/power-manager-plugin.desktop && \
  echo "**** cleanup ****" && \
  rm -rf \
    /config/.cache \
    /tmp/* \
    /var/cache/pacman/pkg/* \
    /var/lib/pacman/sync/*

# add local files
COPY /root /

# ports and volumes
EXPOSE 3000
VOLUME /config
