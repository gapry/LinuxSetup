#!/bin/sh

set -eu

update_version="${1:-}"

if [ -z "$update_version" ]; then
  echo "Usage: make nixpkgs-channel-update version=<YY.MM>" >&2
  exit 1
fi

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)

file="$repo_root/home/.config/home-manager/flake.nix"
sed -i \
  -e "s|nixos-[0-9][0-9]\.[0-9][0-9]|nixos-${update_version}|g" \
  -e "s|release-[0-9][0-9]\.[0-9][0-9]|release-${update_version}|g" \
  "$file"
printf '[Update] %s\n' "$file"

file="$repo_root/home/.config/home-manager/home.nix"
sed -i \
  -e "s|home\.stateVersion = \"[0-9][0-9]\.[0-9][0-9]\";|home.stateVersion = \"${update_version}\";|g" \
  "$file"
printf '[Update] %s\n' "$file"

file="$repo_root/etc/nixos/flake.nix"
sed -i \
  -e "s|nixos-[0-9][0-9]\.[0-9][0-9]|nixos-${update_version}|g" \
  "$file"
printf '[Update] %s\n' "$file"

file="$repo_root/home/.config/fish/functions/nixpkg_init.fish"
sed -i \
  -e "s|release-[0-9][0-9]\.[0-9][0-9]|release-${update_version}|g" \
  "$file"
printf '[Update] %s\n' "$file"

file="$repo_root/utils/install.sh"
sed -i \
  -e "s|release-[0-9][0-9]\.[0-9][0-9]|release-${update_version}|g" \
  "$file"
printf '[Update] %s\n' "$file"

file="$repo_root/tests/qemu/nixos/configuration.nix"
sed -i \
  -e "s|system\.stateVersion = \"[0-9][0-9]\.[0-9][0-9]\";|system.stateVersion = \"${update_version}\";|g" \
  "$file"
printf '[Update] %s\n' "$file"

nix --extra-experimental-features 'nix-command flakes' flake update --flake "path:$repo_root/home/.config/home-manager"
printf '[Update] %s\n' "$repo_root/home/.config/home-manager/flake.lock"

nix --extra-experimental-features 'nix-command flakes' flake update --flake "path:$repo_root/etc/nixos"
printf '[Update] %s\n' "$repo_root/etc/nixos/flake.lock"
