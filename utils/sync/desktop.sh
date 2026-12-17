#!/bin/bash

list_desktop() {
  local LC_ALL=C
  desktop_files=("$1"/.local/share/applications/*.desktop)
}

sync_desktop() {
  local src_root="$1"
  local desktop_files
  local src_file
  local dst_file

  list_desktop "$src_root"

  for src_file in "${desktop_files[@]}"; do
    [ -f "$src_file" ] || continue

    dst_file="$HOME/.local/share/applications/${src_file##*/}"
    sed 's|\$HOME|'"$HOME"'|g' "$src_file" > "$dst_file"
  done
}

update_desktop_database() {
  local dir_applications="$HOME/.local/share/applications"

  if [ -d "$dir_applications" ] && command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$dir_applications"
  fi
}
