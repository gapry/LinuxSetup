{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "0.2.29";

  # nix-prefetch-git --url https://github.com/Niko1221/Strata --rev refs/tags/v0.2.29 | jq '{hash}'
  src = pkgs.fetchFromGitHub {
    owner = "Niko1221";
    repo = "Strata";
    tag = "v${version}";
    hash = "sha256-R6x4TS2vj+8aZYD5hf2Jh5QJ5G9BGKelgNyRwxhM6f0=";
  };

  engine = import ./strata-engine.nix { inherit pkgs src version; };

  cli = import ./strata-cli.nix { inherit pkgs src version engine; };
in
wrapGL cli
