{ pkgs, config, ... }:

let
  hydrogen = pkgs.symlinkJoin {
    name = "${pkgs.hydrogen.name}-pipewire";
    paths = [ pkgs.hydrogen ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (pkgs.hydrogen) meta;
    postBuild = ''
      wrapProgram "$out/bin/hydrogen" \
        --prefix LD_LIBRARY_PATH : "${pkgs.pipewire.jack}/lib" \
        --prefix GTK_PATH : "${pkgs.libcanberra-gtk3}${pkgs.libcanberra-gtk3.gtkModule}"
    '';
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap hydrogen)
  ];
}
