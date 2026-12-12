{ pkgs, config, ... }:

let
  supercollider = pkgs.symlinkJoin {
    name = "${pkgs.supercollider.name}-pipewire";
    paths = [ pkgs.supercollider ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (pkgs.supercollider) meta;
    postBuild = ''
      for program in scide sclang scsynth supernova; do
        wrapProgram "$out/bin/$program" \
          --prefix LD_LIBRARY_PATH : "${pkgs.pipewire.jack}/lib" \
          --prefix GTK_PATH : "${pkgs.libcanberra-gtk3}${pkgs.libcanberra-gtk3.gtkModule}"
      done
    '';
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap supercollider)
  ];
}
