{ pkgs, wrapGL ? (pkg: pkg) }:

let
  repoOwner = "arwidcool";
  repoName = "BetterSPICE";
  commitRev = "7b8512c7547f74019830aecdd6ce62583b207b8c";
  version = "1.0.0";

  src = pkgs.fetchFromGitHub {
    owner = repoOwner;
    repo = repoName;
    rev = commitRev;
    hash = "sha256-ev5fIAkU5XP2S+NBaNHFVWUEu8W61opWNgNm98Bo+YM=";
  };

  wasmBindgenCli =
    pkgs.wasm-bindgen-cli_0_2_129 or pkgs.unstable.wasm-bindgen-cli_0_2_129;

  betterspiceWasm = pkgs.stdenv.mkDerivation {
    pname = "betterspice-wasm";
    inherit version src;

    cargoDeps = pkgs.rustPlatform.importCargoLock {
      lockFile = "${src}/Cargo.lock";
    };

    nativeBuildInputs = with pkgs; [
      rustPlatform.cargoSetupHook
      rustc
      cargo
      lld
      wasmBindgenCli
      binaryen
    ];

    CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_LINKER = "wasm-ld";

    buildPhase = ''
      runHook preBuild
      cargo build -p bs-wasm --target wasm32-unknown-unknown --release --features engine --offline -j "$NIX_BUILD_CORES"
      wasm-bindgen target/wasm32-unknown-unknown/release/bs_wasm.wasm --out-dir pkg --target web --typescript
      wasm-opt -O3 --enable-bulk-memory --enable-nontrapping-float-to-int --enable-sign-ext --enable-mutable-globals \
        --enable-reference-types --enable-multivalue pkg/bs_wasm_bg.wasm -o pkg/bs_wasm_bg.wasm
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp pkg/* $out/
      runHook postInstall
    '';
  };

  betterspiceUi = pkgs.stdenv.mkDerivation {
    pname = "betterspice-ui";
    inherit version src;

    npmRoot = "ui";
    npmDeps = pkgs.importNpmLock {
      package = pkgs.lib.importJSON "${src}/ui/package.json";
      packageLock = pkgs.lib.importJSON "${src}/ui/package-lock.json";
    };

    nativeBuildInputs = with pkgs; [
      nodejs_24
      importNpmLock.npmConfigHook
    ];

    buildPhase = ''
      runHook preBuild
      cd ui
      mkdir -p src/engine/wasm/pkg
      cp ${betterspiceWasm}/* src/engine/wasm/pkg/
      chmod -R u+w src/engine/wasm/pkg
      node_modules/.bin/tsc --noEmit
      node_modules/.bin/vite build --mode viewer
      node_modules/.bin/vite build --mode single
      node_modules/.bin/vite build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      cp -r dist $out
      runHook postInstall
    '';
  };

  tauriNixConfig = {
    build = {
      frontendDist = "${betterspiceUi}";
      beforeBuildCommand = null;
    };
  };

  rustTarget = pkgs.stdenv.hostPlatform.rust.rustcTarget;

  betterspice = pkgs.rustPlatform.buildRustPackage {
    pname = "betterspice";
    inherit version src;

    cargoLock.lockFile = "${src}/Cargo.lock";

    nativeBuildInputs = with pkgs; [
      cargo-tauri.hook
      pkg-config
      wrapGAppsHook3
    ];

    buildInputs = with pkgs; [
      webkitgtk_4_1
      gtk3
      glib
      libsoup_3
      openssl
      glib-networking
    ];

    buildAndTestSubdir = "src-tauri";
    tauriBuildFlags = [
      "--config"
      (builtins.toJSON tauriNixConfig)
    ];

    postBuild = ''
      cargo build -j "$NIX_BUILD_CORES" --target ${rustTarget} --offline --profile release -p bs-cli
    '';

    postInstall = ''
      install -Dm755 target/${rustTarget}/release/bspice $out/bin/bspice
      test -d $out/lib/BetterSPICE/examples
      test -f $out/share/mime/packages/betterspice.xml
    '';

    preFixup = ''
      gappsWrapperArgs+=(--set-default BSPICE_NGSPICE "${pkgs.libngspice}/lib/libngspice.so")
    '';

    doCheck = false;
  };
in
wrapGL betterspice
