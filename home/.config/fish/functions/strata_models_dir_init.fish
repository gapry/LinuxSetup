function strata_models_dir_init
  set -l config_home $HOME/.config

  if set -q XDG_CONFIG_HOME[1]; and test -n "$XDG_CONFIG_HOME"
    set config_home "$XDG_CONFIG_HOME"
  end

  set -l models_dir (command jq -er '.models_dir' "$config_home/strata/local-config.json")
  or return $status

  set -gx STRATA_MODELS_DIR "$models_dir"
end
