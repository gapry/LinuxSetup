pipx:
	cd "$(ROOT_DIR)" && xargs -r -I '{}' pipx install '{}' < pkgs/pipx/packages.list

pipx-reinstall-all:
	pipx reinstall-all

.PHONY: pipx pipx-reinstall-all
