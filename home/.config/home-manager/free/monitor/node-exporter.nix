{ pkgs, ... }:

{
  home.packages = [
    pkgs.prometheus-node-exporter
  ];
}
