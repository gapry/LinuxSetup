#!/bin/sh

set -e

sudo install -m 644 "$HOME/.config/smartctl-exporter/smartctl-exporter.service" /etc/systemd/system/smartctl-exporter.service
sudo systemctl daemon-reload
sudo systemctl enable --now smartctl-exporter.service
