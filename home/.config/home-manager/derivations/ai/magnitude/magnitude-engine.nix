{ pkgs, version, src }:

let
  lib = pkgs.lib;
  cudaPkgs = import pkgs.path {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };

  cudaPackages = cudaPkgs.cudaPackages_12_9;

  nvrtc = lib.getLib cudaPackages.cuda_nvrtc;

  cpuArch = "rocketlake";

  rustFlags = [
    "-C"
    "target-cpu=${cpuArch}"
  ];

  cFlags = [
    "-march=${cpuArch}"
    "-mtune=${cpuArch}"
  ];

  engine = pkgs.rustPlatform.buildRustPackage {
    pname = "magnitude-inference";
    inherit version src;

    sourceRoot = "${src.name}/inference";

    cargoLock.lockFile = "${src}/inference/Cargo.lock";

    cargoBuildFlags = [
      "--package"
      "magnitude-service-server"
      "--bin"
      "magnitude-inference"
      "--package"
      "magnitude-service-catalog-tool"
      "--bin"
      "magnitude-service-catalog-tool"
    ];

    env = {
      RUSTFLAGS = lib.concatStringsSep " " rustFlags;
      NIX_CFLAGS_COMPILE = lib.concatStringsSep " " cFlags;
      CARGO_PROFILE_RELEASE_OPT_LEVEL = "3";
      CARGO_PROFILE_RELEASE_LTO = "fat";
      CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "1";
      CARGO_PROFILE_RELEASE_DEBUG = "0";
      CARGO_PROFILE_RELEASE_INCREMENTAL = "false";
    };

    doCheck = false;
    dontCargoUseSystemLibs = true;
  };

  catalog = pkgs.stdenvNoCC.mkDerivation {
    pname = "magnitude-catalog";
    inherit version;

    dontUnpack = true;

    nativeBuildInputs = [ pkgs.cacert ];

    buildPhase = ''
      runHook preBuild

      export HOME=$TMPDIR
      export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt

      ${engine}/bin/magnitude-service-catalog-tool build-bundle \
        --output $TMPDIR/model-planner-inputs.bundle \
        --model-store $TMPDIR/models \
        --cache-root $TMPDIR/cache

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm644 $TMPDIR/model-planner-inputs.bundle $out
      runHook postInstall
    '';

    outputHashMode = "flat";
    outputHashAlgo = "sha256";
    outputHash = "sha256-YQBvWUFOMRhIcaK2irAUnYdWglC7UUEVj6lQoMxL2iQ=";
  };

  installation = pkgs.stdenv.mkDerivation {
    pname = "magnitude-engine";
    inherit version;

    dontUnpack = true;

    nativeBuildInputs = [
      pkgs.jq
      pkgs.makeWrapper
    ];

    installPhase = ''
      runHook preInstall

      root=$out/libexec/magnitude

      install -Dm755 ${engine}/bin/magnitude-inference $root/bin/magnitude-inference
      install -Dm644 ${catalog} $root/catalog/model-planner-inputs.bundle

      mkdir -p $root/runtime
      ln -s ${nvrtc}/lib/libnvrtc.so.12 $root/runtime/libnvrtc.so.12
      ln -s ${nvrtc}/lib/libnvrtc-builtins.so.${cudaPackages.cudaMajorMinorVersion} \
        $root/runtime/libnvrtc-builtins.so.${cudaPackages.cudaMajorMinorVersion}

      nativeBuild=$(HOME=$TMPDIR $root/bin/magnitude-inference version --json | jq -r .native_build)
      jq -n --arg nativeBuild "$nativeBuild" '{ schemaVersion: 1, nativeBuild: $nativeBuild }' \
        > $root/installation.json

      makeWrapper $root/bin/magnitude-inference $out/bin/magnitude-inference
      makeWrapper $root/bin/magnitude-inference $out/bin/magnitude-serve \
        --add-flags "serve --installation $root/installation.json"

      runHook postInstall
    '';
  };
in
installation
