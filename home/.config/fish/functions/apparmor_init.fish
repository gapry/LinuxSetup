function apparmor_init
  discord_init $argv
  or return $status

  electron_init $argv
end
