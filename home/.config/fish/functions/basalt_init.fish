function basalt_init
  if not set -q BASALT_MODELS_DIR
    echo "Error: BASALT_MODELS_DIR is not set." >&2
    return 1
  end

  set -l config_dir $HOME/.config/basalt

  if set -q XDG_CONFIG_HOME
    set config_dir $XDG_CONFIG_HOME/basalt
  end

  set -l config $config_dir/basalt_config.json

  command mkdir -p -m 700 -- $BASALT_MODELS_DIR $config_dir
  or return $status

  if test (stat -f -c %T -- $BASALT_MODELS_DIR) = btrfs
    command chattr +C -- $BASALT_MODELS_DIR
    or return $status
  end

  if not test -e $config
    command cp -- $config_dir/init-config.json $config
    or return $status
  end

  echo "Models: $BASALT_MODELS_DIR"
  echo "Config: $config"
end
