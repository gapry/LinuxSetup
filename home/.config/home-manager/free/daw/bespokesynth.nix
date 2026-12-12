{ pkgs, config, ... }:

let
  bespokesynth = pkgs.symlinkJoin {
    name = "${pkgs.bespokesynth.name}-pipewire";
    paths = [ pkgs.bespokesynth ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (pkgs.bespokesynth) meta;
    postBuild = ''
      wrapProgram "$out/bin/BespokeSynth" \
        --set ALSA_PLUGIN_DIR "${pkgs.pipewire}/lib/alsa-lib"
    '';
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap bespokesynth)
  ];
}
