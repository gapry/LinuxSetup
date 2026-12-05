{ pkgs, lib, ... }:

let
  defaultVersion = "python314";

  versions = {
    python313 = pkgs.python313;
    python313t = pkgs.python313FreeThreading;
    python314 = pkgs.python314;
    python314t = pkgs.python314FreeThreading;
    python315 = pkgs.python315;
    python315t = pkgs.python315FreeThreading;
    python316 = pkgs.python316;
    python316t = pkgs.python316FreeThreading;
  };

  otherNames = builtins.filter (name: name != defaultVersion) (builtins.attrNames versions);
  otherPackages = lib.imap0 (index: name: lib.setPrio (10 + index) versions.${name}) otherNames;
in
{
  home.packages = [ versions.${defaultVersion} ] ++ otherPackages;
}
