#!/bin/sh

set -eu

nixpkg="${1:-}"

derivations_dir="$HOME/.config/home-manager/derivations"

if [ -z "$nixpkg" ]; then
  echo "Usage: make nixpkgs_derivations nixpkg=<name>" >&2
  exit 1
fi

out_path="$(nix build -L --impure --no-link --print-out-paths -f "$derivations_dir" "$nixpkg")"

pkg_name="$(basename "$out_path" | sed -E 's/^[^-]+-//; s/-[0-9].*$//')"

nix profile remove "$pkg_name" 2>/dev/null || true

nix profile install "$out_path"
