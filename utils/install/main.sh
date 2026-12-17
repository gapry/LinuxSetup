#!/bin/bash

set -e
set -o pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$repo_root"

source utils/install/check.sh
source utils/install/backup.sh
source utils/install/sync.sh
source utils/install/pkg.sh

check_user
check_arch
check_os
check_sudo

create_backup
sync_home
detect_os
install_home_manager

printf '%s\n' '--------------------------------------------------'
printf 'Installation completed successfully.\n'
printf 'Backup saved at: %s\n' "$backup_root"
printf 'Log out and log back in for group changes to take effect.\n'
printf '%s\n' '--------------------------------------------------'
