{ pkgs }:

let
  version = "0.2.1";

  src = pkgs.fetchurl {
    url = "https://github.com/arwidcool/BetterSPICE/releases/download/betterspice-v${version}/BetterSPICE-${version}-Model-Library.zip";
    hash = "sha256-OJsn5ae5PYL3ah+JhfxOQml3mHxFyLVXul+irw8uwBQ=";
  };

  betterspiceModels = pkgs.stdenvNoCC.mkDerivation {
    pname = "betterspice-models";
    inherit version src;

    nativeBuildInputs = [ pkgs.unzip ];

    unpackPhase = ''
      runHook preUnpack
      unzip -q "$src"
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      test -f models/catalog/categories.json
      mkdir -p $out/share/betterspice
      mv models $out/share/betterspice/models
      runHook postInstall
    '';

    dontFixup = true;
    preferLocalBuild = true;
  };
in
betterspiceModels
