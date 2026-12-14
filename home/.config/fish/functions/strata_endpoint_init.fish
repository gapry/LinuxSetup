function strata_endpoint_init
  set -l config_home $HOME/.config

  if set -q XDG_CONFIG_HOME[1]; and test -n "$XDG_CONFIG_HOME"
    set config_home "$XDG_CONFIG_HOME"
  end

  set -l endpoint (command jq -er '"\(.host):\(.port)"' "$config_home/strata/local-config.json")
  or return $status

  set -g strata_server_endpoint "$endpoint"
end
