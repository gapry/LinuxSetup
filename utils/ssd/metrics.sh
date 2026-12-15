#!/bin/sh

curl -fsS http://127.0.0.1:9633/metrics | rtk proxy grep -E '^smartctl_device_(smart_status|percentage_used)'
