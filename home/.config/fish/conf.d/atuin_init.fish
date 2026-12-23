if status is-interactive
  if type -q atuin
    atuin init fish | source
    if not test -e ~/.atuin/fish-history-imported
      atuin import fish; and touch ~/.atuin/fish-history-imported
    end
  end
end
