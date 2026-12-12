#!/bin/sh

set -eu

jvm="$(head -n 1 pkgs/coursier/jvm.list)"
state_dir="$HOME/.local/state/coursier"

if [ -z "$jvm" ]; then
  echo "No JVM specified in pkgs/coursier/jvm.list" >&2
  exit 1
fi

echo "Installing JVM $jvm..."
java_home="$(cs java-home --jvm "$jvm")"

mkdir -p "$state_dir"
printf '%s\n' "$java_home" > "$state_dir/java_home"

echo "JAVA_HOME set to $java_home"
