#!/bin/bash

set -e

echo "🔧 Enabling X11 forwarding for root user..."
sudo xhost local:root

echo "🐳 Starting pre-built Autoware-Actuation-Demo Docker container (with Message Converter) with X11 forwarding and mounted volumes..."
docker run -it \
  --net host \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  -v "${HOME}/.Xauthority:${HOME}/.Xauthority:rw" \
  -e XAUTHORITY="${HOME}/.Xauthority" \
  -e DISPLAY="${DISPLAY}" \
  ghcr.io/tum-avs/autoware-actuation-demo-guide:running \

