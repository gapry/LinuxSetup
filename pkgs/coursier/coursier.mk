coursier:
	cd "$(ROOT_DIR)" && sh ./pkgs/coursier/set_jvm.sh
	cd "$(ROOT_DIR)" && xargs -r cs install < pkgs/coursier/packages.list

.PHONY: coursier
