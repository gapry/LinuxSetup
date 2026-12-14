function basalt_endpoint_init
  set -l config_home $HOME/.config

  if set -q XDG_CONFIG_HOME[1]; and test -n "$XDG_CONFIG_HOME"
    set config_home "$XDG_CONFIG_HOME"
  end

  set -l endpoint (command jq -er '.server | "\(.host):\(.port)"' "$config_home/basalt/local-config.json")
  or return $status

  set -g basalt_server_endpoint "$endpoint"
end
