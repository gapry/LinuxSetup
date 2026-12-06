{ pkgs, config, ... }:

let
  cudaPkgs = import pkgs.path {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };

  pythonWithCuda = cudaPkgs.python3.override {
    packageOverrides = final: prev: {
      torch = prev.torch-bin;
    };
  };

  comfyui = cudaPkgs.comfyui.override {
    python3 = pythonWithCuda;
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap comfyui)
  ];
}
