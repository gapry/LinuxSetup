#!/bin/bash

check_user() {
  if [ "$(id -u)" -eq 0 ]; then
    printf 'Run this installer as your regular user, not as root.\n' >&2
    exit 1
  fi
}

check_arch() {
  if [ "$(uname -m)" != x86_64 ]; then
    printf 'This installer requires x86_64.\n' >&2
    exit 1
  fi
}

check_os() {
  local os_id
  os_id=$(. /etc/os-release && printf '%s' "${ID:-}")

  case "$os_id" in
    ubuntu|nixos) ;;
    *)
      printf 'This installer requires Ubuntu or NixOS.\n' >&2
      exit 1
      ;;
  esac

  if [ ! -f "os/$os_id/$os_id.sh" ]; then
    printf 'Configuration source is missing os/%s/%s.sh.\n' "$os_id" "$os_id" >&2
    exit 1
  fi
}

check_sudo() {
  if ! command -v sudo >/dev/null 2>&1; then
    printf 'Required command not found: sudo\n' >&2
    exit 1
  fi

  sudo -n true 2>/dev/null || sudo -v
}
