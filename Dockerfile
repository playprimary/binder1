
# Use a tagged Jupyter image that is compatible with Binder.
FROM quay.io/jupyter/base-notebook:python-3.11

USER root

ENV DEBIAN_FRONTEND=noninteractive

# Install the Linux desktop, VNC server, and noVNC browser client.
RUN apt-get update && apt-get install -y --no-install-recommends \
    dbus-x11 \
    fluxbox \
    tigervnc-standalone-server \
    tigervnc-tools \
    novnc \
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

# Configure an English UTF-8 locale.
RUN sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Install the Jupyter extension that exposes the desktop through a
# token-protected Binder URL, rather than exposing VNC directly.
RUN python -m pip install --no-cache-dir jupyter-server-proxy

COPY jupyter_server_config.py /etc/jupyter/jupyter_server_config.py
# Install and enable the Binder startup script.
COPY start /usr/local/bin/binder-start
RUN chmod +x /usr/local/bin/binder-start

ENTRYPOINT ["tini", "-g", "--", "/usr/local/bin/binder-start"]
# Binder runs the notebook as its designated non-root user.
USER ${NB_UID}

WORKDIR ${HOME}
