function fm
  set -l tmp (mktemp -t "yazi-cwd.XXXXX")
  or return 1

  command yazi --cwd-file="$tmp" $argv
  set -l result $status

  if read -l cwd < "$tmp"; and test -n "$cwd"; and test "$cwd" != "$PWD"
    builtin cd -- "$cwd"
  end
  rm -f -- "$tmp"
  return $result
end
