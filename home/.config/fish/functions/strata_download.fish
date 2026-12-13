function strata_download
  if not command -q strata
    echo "Error: Strata is not installed. Run make nixpkgs_derivations nixpkg=strata first." >&2
    return 1
  end

  if contains -- --help $argv; or contains -- -h $argv
    command strata install -- --help
    return $status
  end

  strata_init
  or return $status

  set -lx STRATA_INSTALL_DIR (command strata-config path install)
  or return $status

  set -l data_dir (command strata-config path data)
  or return $status

  set -l models_dir $STRATA_MODELS_DIR

  if test -z "$models_dir"
    set models_dir (command strata-config path models)
    or return $status
  end

  command strata install -- --data-dir "$data_dir" --models-dir "$models_dir" $argv --no-start
  or return $status

  command strata-config select
end
