function strata_init
  if not command -q strata-config
    echo "Error: Strata is not installed. Run make nixpkgs_derivations nixpkg=strata first." >&2
    return 1
  end

  command strata-config init $argv
  or return $status

  if set -q STRATA_MODELS_DIR
    command mkdir -p -m 700 -- $STRATA_MODELS_DIR
  end
end
