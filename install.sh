#!/bin/sh

set -eu

for tool in bash curl tar mktemp; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'Required command not found: %s\n' "$tool" >&2
    exit 1
  fi
done

temp_dir=$(mktemp -d)
trap 'rm -rf "$temp_dir"' 0
trap 'exit 1' HUP INT TERM

branch=main
upstream="https://github.com/gapry/LinuxSetup/archive/$branch.tar.gz"
printf '[Download] Fetching configurations from %s...\n' "$upstream"

curl -fsSL --output "$temp_dir/archive.tar.gz" "$upstream"
tar -xzf "$temp_dir/archive.tar.gz" -C "$temp_dir" --strip-components=1

if [ ! -d "$temp_dir/home" ] || [ ! -f "$temp_dir/utils/install/main.sh" ]; then
  printf 'Configuration source is missing home/ or utils/install/main.sh.\n' >&2
  exit 1
fi

bash "$temp_dir/utils/install/main.sh" </dev/null
