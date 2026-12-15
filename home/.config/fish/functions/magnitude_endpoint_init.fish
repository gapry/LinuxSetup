function magnitude_endpoint_init
  set -l endpoint (command jq -er '.endpoint' "$HOME/.magnitude/local-config.json")
  or return $status

  set -g magnitude_server_endpoint "$endpoint"
end
