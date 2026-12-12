set -l java_home_file "$HOME/.local/state/coursier/java_home"

if test -f "$java_home_file"
  set -gx JAVA_HOME (cat "$java_home_file")

  if test -d "$JAVA_HOME/bin"
    fish_add_path --path "$JAVA_HOME/bin"
  end
end
