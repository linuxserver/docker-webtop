FROM ghcr.io/linuxserver/baseimage-selkies:alpine325

# set version label
ARG BUILD_DATE
ARG VERSION
ARG MATE_VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

# title
ENV TITLE="Alpine MATE"

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/webtop-logo.png && \
  echo "**** install packages ****" && \
  apk add --no-cache \
    7zip \
    atril \
    chromium \
    engrampa \
    eom \
    font-liberation \
    mate-desktop-environment \
    unzip \
    util-linux-misc \
    xdg-user-dirs \
    xwayland \
    zip && \
  echo "**** mate tweaks ****" && \
  sed -i \
    '/compositing-manager/{n;s/.*/      <default>false<\/default>/}' \
    /usr/share/glib-2.0/schemas/org.mate.marco.gschema.xml && \
    glib-compile-schemas /usr/share/glib-2.0/schemas/ && \
  rm -f \
    /etc/xdg/autostart/mate-power-manager.desktop \
    /etc/xdg/autostart/mate-screensaver.desktop \
    /usr/share/dbus-1/services/org.knopwob.dunst.service \
    /usr/share/dbus-1/services/org.mate.ScreenSaver.service && \
  sed -i \
    's:/usr/bin/chromium-browser:/usr/bin/chromium:g' \
    /usr/share/applications/chromium.desktop && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /usr/bin/mate-screensaver

# add local files
COPY /root /

# ports and volumes
EXPOSE 3000

VOLUME /config
