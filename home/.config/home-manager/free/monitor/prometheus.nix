{ pkgs, ... }:

{
  home.packages = [
    pkgs.prometheus
  ];
}
