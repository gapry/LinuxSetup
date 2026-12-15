function magnitude_models_dir_init
  set -l models_dir (command jq -er '.models_dir | select(type == "string" and startswith("/") and length > 1)' "$HOME/.magnitude/local-config.json")
  or return $status

  set -gx MAGNITUDE_MODELS_DIR "$models_dir"
end
