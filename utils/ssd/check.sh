#!/bin/sh

cat "$HOME/.config/smartctl-exporter/smartctl-exporter.service"
systemctl status smartctl-exporter.service --no-pager
