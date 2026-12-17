#!/bin/bash

sync_home() {
  bash utils/sync/sync.sh "$repo_root/home" "$backup_root"
}
