#!/bin/bash

set -euo pipefail

apt-get update -y
apt-get install -y docker.io docker-compose-v2

systemctl enable --now docker

mkdir -p /opt/monitoring/prometheus
mkdir -p /opt/monitoring/grafana/provisioning/datasources
mkdir -p /opt/monitoring/alertmanager

printf '%s' "${docker_compose_b64}" | base64 -d \
  > /opt/monitoring/docker-compose.yml

printf '%s' "${prometheus_config_b64}" | base64 -d \
  > /opt/monitoring/prometheus/prometheus.yml

printf '%s' "${alert_rules_b64}" | base64 -d \
  > /opt/monitoring/prometheus/alerts.yml

printf '%s' "${alertmanager_config_b64}" | base64 -d \
  > /opt/monitoring/alertmanager/alertmanager.yml

printf '%s' "${grafana_datasource_b64}" | base64 -d \
  > /opt/monitoring/grafana/provisioning/datasources/prometheus.yml

sed -i "s/APP_PRIVATE_IP_PLACEHOLDER/${app_private_ip}/g" \  #put correct private ip
  /opt/monitoring/prometheus/prometheus.yml

cd /opt/monitoring

docker compose up -d