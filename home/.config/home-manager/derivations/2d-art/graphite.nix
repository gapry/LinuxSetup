{ pkgs, wrapGL ? (pkg: pkg) }:

let
  p = pkgs.unstable;
  repoOwner = "GraphiteEditor";
  repoName = "Graphite";
  commitRev = "9c9b393420531fccf2fba29a461078c6f15b6934";
  version = "0-unstable-2026-12-05";

  src = p.fetchFromGitHub {
    owner = repoOwner;
    repo = repoName;
    rev = commitRev;
    hash = "sha256-z6Pv5L7PZCpZDnS7i+TQyUAChUVqAol6puaHdFHQILk=";
  };

  cargoAbout = p.cargo-about.overrideAttrs (finalAttrs: _: {
    version = "0.9.3";
    src = p.fetchFromGitHub {
      owner = "EmbarkStudios";
      repo = "cargo-about";
      tag = finalAttrs.version;
      hash = "sha256-Jlr4TYNZkzYo5V77n0YYrx1e8m17ELN/1+ZcR/Bl0K4=";
    };
    cargoDeps = p.rustPlatform.fetchCargoVendor {
      inherit (finalAttrs) pname version src;
      hash = "sha256-kNGfQQumgvtDPhiQcqc9K2ohhEsTzuySeisHcNcmig8=";
    };
  });

  brandingTar = p.fetchurl (
    let
      lockContent = builtins.readFile "${src}/.branding";
      lines = builtins.filter (s: s != [ ]) (builtins.split "\n" lockContent);
    in
    {
      url = builtins.elemAt lines 0;
      sha256 = builtins.elemAt lines 1;
    }
  );

  branding = p.runCommand "graphite-branding" { } ''
    mkdir -p $out
    tar -xf ${brandingTar} -C $out --strip-components 1
  '';

  fastnoiseWgsl = p.fetchurl {
    url = "https://raw.githubusercontent.com/Keavon/FastNoiseLite/26c1ac62e124d68ff970c2423dcda2ef24344060/WGSL/FastNoiseLite.wgsl";
    hash = "sha256-zPqMneVUpCvY5healDmoMxMQQ4gnSNgjKIxpxMZAmPY=";
  };

  cefVersion = "156.0.8+g426920c+chromium-156.0.8078.48";
  cefHashes = {
    aarch64-linux = "sha256-txaNkuJmxyg5zYv5/G1MQ57b19xcEs1+XEw/2IqVSHY=";
    x86_64-linux = "sha256-3FisWT1Gwh7ixdULjbVzD6zvpCAYOODJ8961k3K/tPo=";
  };
  cefArch = {
    aarch64-linux = "linuxarm64";
    x86_64-linux = "linux64";
  }.${p.stdenv.hostPlatform.system};
  cefUrl = "https://cef-builds.spotifycdn.com/cef_binary_${cefVersion}_${cefArch}_minimal.tar.bz2";

  cefGlRpath = p.lib.makeLibraryPath [ p.stdenv.cc.cc ];
  cefRpath = p.lib.makeLibraryPath (with p; [
    glib
    nss
    nspr
    atk
    at-spi2-atk
    libdrm
    expat
    libxkbcommon
    libgbm
    gtk3
    pango
    cairo
    alsa-lib
    dbus
    at-spi2-core
    cups
    libGL
    udev
    systemdLibs
    libxcb
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxshmfence
  ]);

  cef = p.stdenv.mkDerivation {
    pname = "graphite-cef";
    version = builtins.head (builtins.split "\\+" cefVersion);

    src = p.fetchurl {
      url = cefUrl;
      hash = cefHashes.${p.stdenv.hostPlatform.system};
    };

    dontStrip = true;
    dontPatchELF = true;

    installPhase = ''
      runHook preInstall

      patchelf --set-rpath "${cefRpath}" --set-interpreter "${p.stdenv.cc.bintools.dynamicLinker}" Release/chrome-sandbox
      patchelf --add-needed libudev.so --set-rpath "${cefRpath}" Release/libcef.so
      if [ -e Release/libEGL.so ]; then
        patchelf --set-rpath "${cefGlRpath}" Release/libEGL.so
      fi
      if [ -e Release/libGLESv2.so ]; then
        patchelf --add-needed libGL.so.1 --set-rpath "${cefGlRpath}" Release/libGLESv2.so
      fi
      patchelf --set-rpath "${cefGlRpath}" Release/libvk_swiftshader.so
      patchelf --set-rpath "${cefGlRpath}" Release/libvulkan.so.1
      strip ./Release/*.so*

      mkdir -p $out/lib
      mv ./Release/* $out/lib/
      find "./Resources/locales" -maxdepth 1 -type f ! -name 'en-US.pak' -delete
      mv ./Resources/* $out/lib/
      mv ./include $out/lib/

      cat ./CREDITS.html | ${p.xz}/bin/xz -9 -e -c > $out/lib/CREDITS.html.xz

      echo '${builtins.toJSON {
        type = "minimal";
        name = builtins.baseNameOf cefUrl;
        sha1 = "";
      }}' > $out/lib/archive.json

      runHook postInstall
    '';
  };

  libraries = with p; [
    stdenv.cc.cc.lib
    stdenv.cc.libc.out
    wayland
    vulkan-loader
    libGL
    aws-lc
    openssl
    libraw
    cef
    libxkbcommon
    libxcursor
    libxcb
    libx11
  ];

  graphite = p.stdenv.mkDerivation {
    pname = "graphite";
    inherit version src;

    nativeBuildInputs = with p; [
      rustPlatform.cargoSetupHook
      rustc
      cargo
      lld
      pkg-config
      nodejs_24
      binaryen
      wasm-bindgen-cli_0_2_129
      cargoAbout
      removeReferencesTo
      importNpmLock.npmConfigHook
    ];

    buildInputs = libraries;

    cargoDeps = p.rustPlatform.fetchCargoVendor {
      pname = "graphite";
      inherit version src;
      hash = "sha256-GvHoVZGeDBIqnmJmk4vhA/L6Nx+UWMuKlAvmxYZOOAI=";
    };

    npmDeps = p.importNpmLock {
      npmRoot = "${src}/frontend";
    };
    npmRoot = "frontend";

    postPatch = ''
      mkdir branding
      cp -r ${branding}/* branding
      cp ${src}/.branding branding/.branding
      find "$cargoDepsCopy" -maxdepth 2 -type d -name 'fastnoise-lite-*' -exec cp ${fastnoiseWgsl} {}/FastNoiseLite.wgsl \;
    '';

    preBuild = ''
      touch -r frontend/package-lock.json -d '+1 year' frontend/node_modules/.install-timestamp
      export HOME="$TMPDIR"
    '';

    env = {
      CEF_PATH = "${cef}/lib";
      GRAPHITE_GIT_COMMIT_HASH = commitRev;
      GRAPHITE_GIT_COMMIT_DATE = "2026-12-05T00:00:00Z";
    };

    buildPhase = ''
      runHook preBuild
      cargo run build desktop
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      cp target/release/graphite $out/bin/graphite

      mkdir -p $out/share/applications
      cp ${src}/desktop/assets/*.desktop $out/share/applications/

      mkdir -p $out/share/icons/hicolor/scalable/apps
      cp ${branding}/app-icons/graphite.svg $out/share/icons/hicolor/scalable/apps/art.graphite.Graphite.svg
      mkdir -p $out/share/icons/hicolor/512x512/apps
      cp ${branding}/app-icons/graphite-512.png $out/share/icons/hicolor/512x512/apps/art.graphite.Graphite.png
      mkdir -p $out/share/icons/hicolor/256x256/apps
      cp ${branding}/app-icons/graphite-256.png $out/share/icons/hicolor/256x256/apps/art.graphite.Graphite.png
      mkdir -p $out/share/icons/hicolor/128x128/apps
      cp ${branding}/app-icons/graphite-128.png $out/share/icons/hicolor/128x128/apps/art.graphite.Graphite.png

      runHook postInstall
    '';

    postFixup = ''
      patchelf \
        --set-rpath "${p.lib.makeLibraryPath libraries}" \
        --add-needed libGL.so \
        --add-needed libEGL.so \
        $out/bin/graphite

      remove-references-to -t ${p.rustc} $out/bin/graphite
    '';
  };
in
wrapGL graphite
