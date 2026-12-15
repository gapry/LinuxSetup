{ pkgs, ... }:

{
  home.packages = [
    pkgs.prometheus.cli
  ];
}
