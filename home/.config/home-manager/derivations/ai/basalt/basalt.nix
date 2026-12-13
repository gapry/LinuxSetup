{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "0.7.2-ampere.1";

  # https://github.com/jesdga95/basalt/issues/398
  # https://github.com/OlegVAkulov/basalt-mixed-gpu-inference/blob/main/docs/experiment-history.md
  #
  # https://huggingface.co/ildargiv/Qwen4-35B-A3B-Basalt-sm86-3060-12gb
  # https://huggingface.co/models?other=basalt
  # https://huggingface.co/datasets/OlegAkulov/basalt-mixed-gpu-benchmarks
  #
  # https://corehu.com/run/spk1337--qwen4-35b-a3b-orcarouter-abliterated-mtp-dflash2-ninfer-v3
  #
  # nix-prefetch-git --url https://github.com/dunkman/Basalt-Ampere --rev refs/tags/v0.7.2-ampere.1 | jq '{hash}'
  src = pkgs.fetchFromGitHub {
    owner = "dunkman";
    repo = "Basalt-Ampere";
    tag = "v${version}";
    hash = "sha256-Yme4NHLPQKrDW23mA22nKZJOrXYg6XlI7tC0S42n+rM=";
  };

  engine = import ./basalt-engine.nix { inherit pkgs src version; };

  cli = import ./basalt-cli.nix { inherit pkgs src version engine; };
in
wrapGL cli
