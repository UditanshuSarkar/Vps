FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV TZ=Etc/UTC

# =========================
# Base system
# =========================
RUN apt update && apt install -y --no-install-recommends \
    tzdata \
    gnupg \
    lsb-release \
    software-properties-common \
    ca-certificates \
    curl wget git \
    vim net-tools \
    openssl \
    && ln -fs /usr/share/zoneinfo/$TZ /etc/localtime \
    && dpkg-reconfigure -f noninteractive tzdata \
    && apt clean && rm -rf /var/lib/apt/lists/*

# =========================
# Desktop + VNC
# =========================
RUN apt update && apt install -y --no-install-recommends \
    xfce4 xfce4-goodies \
    tigervnc-standalone-server \
    novnc websockify \
    xterm \
    dbus-x11 \
    x11-utils x11-xserver-utils x11-apps \
    xubuntu-icon-theme \
    && apt clean && rm -rf /var/lib/apt/lists/*

# =========================
# Firefox (DEB, no SNAP) – SAFE METHOD
# =========================
RUN add-apt-repository ppa:mozillateam/ppa -y && \
    printf "Package: firefox*\nPin: release o=LP-PPA-mozillateam\nPin-Priority: 1001\n" \
      > /etc/apt/preferences.d/mozilla-firefox && \
    apt update && \
    apt install -y firefox && \
    apt clean && rm -rf /var/lib/apt/lists/*

# =========================
# XFCE startup
# =========================
RUN mkdir -p /root/.vnc && \
    printf '#!/bin/sh\nunset SESSION_MANAGER\nunset DBUS_SESSION_BUS_ADDRESS\nexec startxfce4 &\n' \
      > /root/.vnc/xstartup && \
    chmod +x /root/.vnc/xstartup

RUN touch /root/.Xauthority

# =========================
# Render / single port
# =========================
EXPOSE 10000

# =========================
# Start VNC + noVNC
# =========================
CMD bash -c '\
    vncserver :1 -geometry 1280x720 -SecurityTypes None --I-KNOW-THIS-IS-INSECURE && \
    websockify --web=/usr/share/novnc/ --wrap-mode=ignore \
      ${PORT:-10000} localhost:5901'
