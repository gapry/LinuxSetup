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

nixpkgs-channel-update:
	cd "$(ROOT_DIR)" && sh ./pkgs/nixpkg/update_nix_channel.sh "$(version)"

nixpkgs-show-generations:
	home-manager generations

nixpkgs_derivations:
	cd "$(ROOT_DIR)" && sh ./pkgs/nixpkg/nixpkgs_derivations.sh "$(nixpkg)"

.PHONY: nixpkgs-init nixpkgs-update nixpkgs-gc nixpkgs-channel-version nixpkgs-channel-update nixpkgs-show-generations nixpkgs_derivations nixpkgs-remove-all-generations
