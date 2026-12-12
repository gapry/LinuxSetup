{ pkgs, config, ... }:

let
  puredata = pkgs.symlinkJoin {
    name = "${pkgs.puredata.name}-pipewire";
    paths = [ pkgs.puredata ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (pkgs.puredata) meta;
    postBuild = ''
      for program in pd pd-gui; do
        wrapProgram "$out/bin/$program" \
          --prefix LD_LIBRARY_PATH : "${pkgs.pipewire.jack}/lib"
      done
    '';
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap puredata)
  ];
}
