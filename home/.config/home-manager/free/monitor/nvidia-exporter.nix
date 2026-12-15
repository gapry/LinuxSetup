{ pkgs, ... }:

{
  home.packages = [
    pkgs.prometheus-nvidia-gpu-exporter
  ];
}
