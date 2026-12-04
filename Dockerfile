FROM ghcr.io/linuxserver/baseimage-selkies:fedora44

# set version label
ARG BUILD_DATE
ARG VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="Fedora XFCE"

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/webtop-logo.png && \
  echo "**** install packages ****" && \
  dnf install -y --setopt=install_weak_deps=False --best \
    7zip \
    atril \
    chromium \
    desktop-backgrounds-compat \
    dex-autostart \
    greybird-dark-theme \
    greybird-xfwm4-theme \
    gtk-xfce-engine \
    gvfs \
    mousepad \
    pavucontrol \
    ristretto \
    Thunar \
    thunar-archive-plugin \
    tumbler \
    unzip \
    xarchiver \
    xdg-user-dirs \
    xfce4-appfinder \
    xfce4-datetime-plugin \
    xfce4-notifyd \
    xfce4-panel \
    xfce4-places-plugin \
    xfce4-pulseaudio-plugin \
    xfce4-screenshooter \
    xfce4-session \
    xfce4-settings \
    xfce4-taskmanager \
    xfce4-terminal \
    xfconf \
    xfdesktop \
    xfwm4 \
    xfwm4-themes \
    xorg-x11-server-Xwayland \
    zip && \
  echo "**** xfce tweaks ****" && \
  sed -i \
    's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' \
    /usr/share/applications/chromium-browser.desktop && \
  mv \
    /usr/bin/exo-open \
    /usr/bin/exo-open-real && \
  rm -f \
    /etc/xdg/autostart/xfce-polkit.desktop \
    /etc/xdg/autostart/xscreensaver.desktop \
    /usr/share/dbus-1/services/org.knopwob.dunst.service && \
  echo "**** cleanup ****" && \
  dnf autoremove -y && \
  dnf clean all && \
  rm -rf \
    /config/.cache \
    /tmp/*

# add local files
COPY /root /

# ports and volumes
EXPOSE 3000
VOLUME /config
