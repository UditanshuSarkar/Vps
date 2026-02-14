FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV VNC_RESOLUTION=1280x720

# =========================
# Install everything
# =========================
RUN apt update && apt install -y --no-install-recommends \
    xfce4 xfce4-goodies \
    tigervnc-standalone-server \
    novnc websockify \
    xterm \
    firefox \
    vim net-tools \
    curl wget git tzdata \
    dbus-x11 \
    x11-utils x11-xserver-utils x11-apps \
    openssl ca-certificates \
    xubuntu-icon-theme \
    && apt clean && rm -rf /var/lib/apt/lists/*

# =========================
# XFCE auto-start
# =========================
RUN mkdir -p /root/.vnc && \
    printf '#!/bin/sh\n\
unset SESSION_MANAGER\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
xsetroot -solid grey\n\
startxfce4 &\n\
xterm &\n' > /root/.vnc/xstartup && \
    chmod +x /root/.vnc/xstartup

# X authority
RUN touch /root/.Xauthority

# =========================
# Ports
# =========================
EXPOSE 5901
EXPOSE 6080

# =========================
# FULL AUTO START
# =========================
CMD bash -c '\
    echo "[+] Starting VNC server..." && \
    vncserver :1 -localhost no -SecurityTypes None -geometry ${VNC_RESOLUTION} --I-KNOW-THIS-IS-INSECURE && \
    echo "[+] Generating SSL certificate..." && \
    openssl req -new -x509 -days 365 -nodes \
      -subj "/C=US/O=AutoVNC/CN=localhost" \
      -out /self.pem -keyout /self.pem && \
    echo "[+] Starting noVNC web server..." && \
    websockify -D \
      --web=/usr/share/novnc/ \
      --cert=/self.pem \
      6080 localhost:5901 && \
    echo "[✓] Desktop ready!" && \
    tail -f /dev/null'
