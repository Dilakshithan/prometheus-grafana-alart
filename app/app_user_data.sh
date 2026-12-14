#!/bin/bash

set -e

apt-get update -y
apt-get install -y docker.io

systemctl enable docker
systemctl start docker

docker run -d \
  --name node-exporter \
  --restart unless-stopped \
  --network host \
  --pid host \
  -v "/:/host:ro,rslave" \
  prom/node-exporter:latest \
  --path.rootfs=/host