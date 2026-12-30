
# Jupyter base image compatible with Binder
FROM quay.io/jupyter/base-notebook:python-3.11

USER root

ENV DEBIAN_FRONTEND=noninteractive

# Install desktop environment, VNC, and supporting utilities.
RUN apt-get update && apt-get install -y --no-install-recommends \
    dbus-x11 \
    fluxbox \
    tigervnc-standalone-server \
    tigervnc-tools \
    websockify \
    x11-xserver-utils \
    x11-utils \
    xterm \
    nautilus \
    mousepad \
    htop \
    ncdu \
    curl \
    ca-certificates \
    fonts-noto \
    fonts-noto-color-emoji \
    xfonts-base \
    xfonts-terminus \
    locales \
    && rm -rf /var/lib/apt/lists/*

# Install noVNC 1.6.0 instead of the older Debian package.
RUN mkdir -p /opt/novnc \
    && curl -fL --retry 3 \
    https://github.com/novnc/noVNC/archive/refs/tags/v1.6.0.tar.gz \
    -o /tmp/novnc.tar.gz \
    && tar -xzf /tmp/novnc.tar.gz \
    --strip-components=1 -C /opt/novnc \
    && rm /tmp/novnc.tar.gz

# Configure English UTF-8 locale.
RUN sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Install Jupyter Server Proxy.
RUN python -m pip install --no-cache-dir jupyter-server-proxy

# Ensure the X11 socket directory has correct ownership.
RUN mkdir -p /tmp/.X11-unix \
    && chown root:root /tmp/.X11-unix \
    && chmod 1777 /tmp/.X11-unix

# Install Jupyter configuration.
COPY jupyter_server_config.py /etc/jupyter/jupyter_server_config.py

# Install desktop startup script.
COPY start /usr/local/bin/binder-start
RUN chmod +x /usr/local/bin/binder-start

# Start the desktop while preserving container process management.
ENTRYPOINT ["tini", "-g", "--", "/usr/local/bin/binder-start"]

# Run as the normal Jupyter user.
USER ${NB_UID}

WORKDIR ${HOME}
