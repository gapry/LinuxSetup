function reload_shepherd
  herd load root "$HOME/.config/shepherd/init.scm"
  herd status
end
