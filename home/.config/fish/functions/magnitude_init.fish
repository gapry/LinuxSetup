function magnitude_init
  magnitude_models_dir_init
  or return $status

  command mkdir -p -m 700 -- "$MAGNITUDE_MODELS_DIR" "$HOME/.magnitude"
  or return $status

  if test (stat -f -c %T -- "$MAGNITUDE_MODELS_DIR") = btrfs
    command chattr +C -- "$MAGNITUDE_MODELS_DIR"
    or return $status
  end

  command sh "$HOME/.magnitude/apply-config.sh"
  or return $status

  echo "Models: $MAGNITUDE_MODELS_DIR"
end
