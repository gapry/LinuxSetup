OPAM_SWITCH ?= $(shell head -n 1 "$(ROOT_DIR)/pkgs/opam/switch.list")

opam_init:
	opam init --bare --no-setup --enable-shell-hook --shell=fish --disable-sandboxing -y

opam_update:
	opam update -y

opam_switch_create:
	opam switch create "$(OPAM_SWITCH)" --empty -y

opam_switch_install:
	cd "$(ROOT_DIR)" && xargs -r opam install --switch="$(OPAM_SWITCH)" -y < "pkgs/opam/$(OPAM_SWITCH)/toolchains.list"

opam_install_package:
	cd "$(ROOT_DIR)" && xargs -r opam install --switch="$(OPAM_SWITCH)" -y < "pkgs/opam/$(OPAM_SWITCH)/packages.list"

.PHONY: opam_init opam_update opam_switch_create opam_switch_install opam_install_package
