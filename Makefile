ROOT_DIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

include $(ROOT_DIR)/os/ubuntu/ubuntu.mk
include $(ROOT_DIR)/pkgs/snap/snap.mk
include $(ROOT_DIR)/pkgs/flatpak/flatpak.mk
include $(ROOT_DIR)/pkgs/curl/curl.mk
include $(ROOT_DIR)/pkgs/coursier/coursier.mk
include $(ROOT_DIR)/pkgs/pipx/pipx.mk
include $(ROOT_DIR)/pkgs/npm/npm.mk
include $(ROOT_DIR)/pkgs/opam/opam.mk
include $(ROOT_DIR)/pkgs/nixpkg/nixpkgs.mk
include $(ROOT_DIR)/models/strata/strata.mk
include $(ROOT_DIR)/models/basalt/basalt.mk
include $(ROOT_DIR)/models/magnitude/magnitude.mk
include $(ROOT_DIR)/os/nixos/nixos.mk
include $(ROOT_DIR)/tests/qemu/ubuntu/ubuntu.mk
include $(ROOT_DIR)/tests/qemu/nixos/nixos.mk
include $(ROOT_DIR)/tests/xmonad/xmonad.mk

local:
	bash "$(ROOT_DIR)/utils/local/setup.sh"

format:
	cd "$(ROOT_DIR)" && find . -path "./.git" -prune -o -name "*.nix" -exec nixpkgs-fmt {} +

flake-lock:
	sh "$(ROOT_DIR)/pkgs/nixpkg/flake_lock.sh"

.PHONY: local format flake-lock
