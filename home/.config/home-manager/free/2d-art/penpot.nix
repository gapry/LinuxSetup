{ pkgs, config, ... }:

let
  penpot-desktop = pkgs.symlinkJoin {
    name = "${pkgs.penpot-desktop.name}-gtk";
    paths = [ pkgs.penpot-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (pkgs.penpot-desktop) meta;
    postBuild = ''
      wrapProgram "$out/bin/penpot-desktop" \
        --prefix GTK_PATH : "${pkgs.libcanberra-gtk3}${pkgs.libcanberra-gtk3.gtkModule}"
    '';
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap penpot-desktop)
  ];
}
