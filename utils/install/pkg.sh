#!/bin/bash

detect_os() {
  local os_id
  os_id=$(. /etc/os-release && printf '%s' "${ID:-}")

  sh "os/$os_id/$os_id.sh"
}

install_home_manager() {
  local user
  user=$(id -un)

  sudo -u "$user" -- env HOME="$HOME" USER="$user" \
    NIX_CONFIG="experimental-features = nix-command flakes" \
    nix run github:nix-community/home-manager/release-26.11 -- \
    switch -b "$(basename "$backup_root")" \
    --flake "$HOME/.config/home-manager/#$user" --impure --option http2 false

  date +%s > "$HOME/.config/home-manager/.last_success"
}
