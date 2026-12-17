#!/bin/sh

set -eu

DIR_HOME="$HOME"
src_file="$1/.config/zellij/config.kdl"
dst_file="$DIR_HOME/.config/zellij/config.kdl"

[ -f "$src_file" ] || exit 0

sed "s|\\\$HOME|$DIR_HOME|g" "$src_file" > "$dst_file"
