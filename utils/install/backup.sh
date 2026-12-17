#!/bin/bash

create_backup() {
  local timestamp
  timestamp=$(date +%Y%m%d%H%M%S)

  mkdir -p "$HOME/backup/LinuxSetup"
  backup_root=$(mktemp -d "$HOME/backup/LinuxSetup/install-$timestamp-XXXXXX")
}
