FROM debian:bookworm-slim

ENV TZ=Asia/Kolkata \
    DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:1 \
    HOME=/root

# ---- base desktop + vnc + tools ----
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl wget gnupg unzip git sudo procps \
        python3 python3-pip python3-venv \
        tigervnc-standalone-server tigervnc-common tigervnc-tools \
        xfce4 xfce4-terminal xfce4-goodies dbus-x11 x11-xserver-utils \
        fonts-dejavu fonts-liberation \
        nano htop neofetch tmux \
    && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
    && rm -rf /var/lib/apt/lists/*

# ---- pyngrok (PEP668 needs the break-system-packages flag on bookworm) ----
RUN pip3 install --no-cache-dir --break-system-packages pyngrok

# ---- google chrome (optional, comment out to shrink image ~400MB) ----
RUN curl -fsSL https://dl.google.com/linux/linux_signing_key.pub \
        | gpg --dearmor -o /usr/share/keyrings/google-chrome.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main" \
        > /etc/apt/sources.list.d/google-chrome.list \
    && apt-get update && apt-get install -y --no-install-recommends google-chrome-stable \
    && rm -rf /var/lib/apt/lists/*

# ---- noVNC + websockify ----
RUN git clone --depth 1 https://github.com/novnc/noVNC.git /opt/noVNC \
    && git clone --depth 1 https://github.com/novnc/websockify.git /opt/noVNC/utils/websockify \
    && ln -s /opt/noVNC/vnc.html /opt/noVNC/index.html

WORKDIR /app
COPY start.sh /app/start.sh
COPY ngrok_tunnel.py /app/ngrok_tunnel.py
RUN chmod +x /app/start.sh

ENV PORT=8080
EXPOSE 8080

CMD ["/app/start.sh"]
