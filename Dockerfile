FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1

# =========================
# Base + Desktop + VNC
# =========================
RUN apt update && apt install -y --no-install-recommends \
    xfce4 xfce4-goodies \
    tigervnc-standalone-server \
    novnc websockify \
    xterm \
    dbus-x11 \
    x11-utils x11-xserver-utils x11-apps \
    vim net-tools \
    curl wget git tzdata \
    openssl ca-certificates \
    software-properties-common \
    xubuntu-icon-theme \
    && apt clean && rm -rf /var/lib/apt/lists/*

# =========================
# Firefox (NON-SNAP)
# =========================
RUN add-apt-repository ppa:mozillateam/ppa -y && \
    echo "Package: *" > /etc/apt/preferences.d/mozilla-firefox && \
    echo "Pin: release o=LP-PPA-mozillateam" >> /etc/apt/preferences.d/mozilla-firefox && \
    echo "Pin-Priority: 1001" >> /etc/apt/preferences.d/mozilla-firefox && \
    echo 'Unattended-Upgrade::Allowed-Origins:: "LP-PPA-mozillateam:jammy";' \
      > /etc/apt/apt.conf.d/51unattended-upgrades-firefox && \
    apt update && apt install -y firefox && \
    apt clean && rm -rf /var/lib/apt/lists/*

# =========================
# XFCE startup
# =========================
RUN mkdir -p /root/.vnc && \
    echo '#!/bin/sh\n\
unset SESSION_MANAGER\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
exec startxfce4 &' \
    > /root/.vnc/xstartup && \
    chmod +x /root/.vnc/xstartup

# X authority
RUN touch /root/.Xauthority

# =========================
# Render uses ONE port
# =========================
EXPOSE 10000

# =========================
# Start VNC + noVNC
# =========================
CMD bash -c '\
    vncserver :1 -geometry 1280x720 -SecurityTypes None --I-KNOW-THIS-IS-INSECURE && \
    websockify --web=/usr/share/novnc/ --wrap-mode=ignore \
      ${PORT:-10000} localhost:5901'
