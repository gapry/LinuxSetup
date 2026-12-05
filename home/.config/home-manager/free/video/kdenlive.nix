{ pkgs, config, ... }:

{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap pkgs.kdePackages.kdenlive)
  ];
}
