FROM jupyter/base-notebook:latest

USER root

RUN apt-get update && apt-get install -y \
    tigervnc-standalone-server \
    tigervnc-common \
    fluxbox \
    dbus-x11 \
    x11-utils \
    xterm \
    nautilus \
    mousepad \
    novnc \
    websockify \
    fonts-noto \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY scripts/ /usr/local/bin/
COPY binder/start /usr/local/bin/binder-start

RUN chmod +x /usr/local/bin/binder-start \
    /usr/local/bin/start-desktop.sh

USER ${NB_UID}

CMD ["jupyterhub-singleuser"]
