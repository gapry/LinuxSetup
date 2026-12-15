#!/bin/sh

set -eu

config_dir="$HOME/.magnitude"
local_config="$config_dir/local-config.json"
config_file="$config_dir/config.json"

models_dir=$(jq -er '.models_dir | select(type == "string" and startswith("/") and length > 1)' "$local_config")
temp_file=$(mktemp "$config_dir/.config.XXXXXX")
trap 'rm -f "$temp_file"' 0

if [ -f "$config_file" ]; then
  jq --arg path "$models_dir" '.modelsDirectory = $path' "$config_file" > "$temp_file"
else
  jq -n --arg path "$models_dir" '{modelsDirectory: $path}' > "$temp_file"
fi

mv "$temp_file" "$config_file"
