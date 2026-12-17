#!/bin/bash

set -eu

src_root="$1"
dir_home=$HOME
src_file="$src_root/.config/zellij/config.kdl"
dst_file="$dir_home/.config/zellij/config.kdl"

[ -f "$src_file" ] || exit 0

sed "s|\\\$HOME|$dir_home|g" "$src_file" > "$dst_file"
