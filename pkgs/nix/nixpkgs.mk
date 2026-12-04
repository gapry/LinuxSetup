nixpkgs-init:
	fish -c 'nixpkg_init'

nixpkgs-update:
	fish -c 'nixpkg_update'

nixpkgs-gc:
	fish -c 'nixpkg_gc'

nixpkgs-remove-all-generations:
	nix-collect-garbage -d

nixpkgs-channel-version:
	nix eval --inputs-from ~/.config/home-manager nixpkgs#lib.version

nixpkgs-show-generations:
	home-manager generations

nixpkgs_derivations:
	cd "$(ROOT_DIR)" && sh ./pkgs/nix/nixpkgs_derivations.sh "$(nixpkg)"

.PHONY: nixpkgs-init nixpkgs-update nixpkgs-gc nixpkgs-channel-version nixpkgs-show-generations nixpkgs_derivations nixpkgs-remove-all-generations
