#!/bin/sh

set -e

if ! command -v curl >/dev/null 2>&1; then
  printf 'Required command not found: curl\n' >&2
  exit 1
fi

xargs -r -n 1 sh -c 'curl -fsSL "$1" | sh' _ < pkgs/curl/sh/packages.list
xargs -r -n 1 sh -c 'curl -fsSL "$1" | bash' _ < pkgs/curl/bash/packages.list
