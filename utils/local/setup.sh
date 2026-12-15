#!/bin/bash

set -e

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

source "$REPO_ROOT/utils/ansi/color.sh"
source "$REPO_ROOT/utils/sync/sync_file.sh"

timestamp=$(date +%Y%m%d%H%M%S)
backup_root="$HOME/backup/LinuxSetup/local-$timestamp"
mkdir -p "$backup_root"

sync_file "$REPO_ROOT/home" "$backup_root"

echo "--------------------------------------------------"
echo -e "${GREEN}Local Sync Completed Successfully.${RESET}"
echo -e "Backup saved at: ${BLUE}$backup_root${RESET}"
echo "--------------------------------------------------"

exec fish

