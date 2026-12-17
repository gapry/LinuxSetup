#!/bin/bash

set -e
set -o pipefail

src_root="$1"
backup_root="$2"

if [ ! -d "$src_root" ]; then exit 0; fi

sync_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)

source "$sync_dir/../ansi/color.sh"
source "$sync_dir/config.sh"
source "$sync_dir/desktop.sh"

sync_config "$src_root" "$backup_root"
bash "$sync_dir/zellij.sh" "$src_root"
sync_desktop "$src_root"

update_desktop_database
