{ pkgs, ... }:

let
  csound = pkgs.symlinkJoin {
    name = "${pkgs.csound.name}-renamed";
    paths = [ pkgs.csound ];
    inherit (pkgs.csound) meta;
    postBuild = ''
      mv "$out/bin/cs" "$out/bin/csound-cs"
    '';
  };
in
{
  home.packages = [
    csound
  ];
}

