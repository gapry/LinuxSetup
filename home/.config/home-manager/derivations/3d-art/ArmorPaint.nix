{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "0-unstable-2026-12-03";
  rev = "6a9e631fa8a2d4595606964cc859dfd79346d89c";

  src = pkgs.fetchFromGitHub {
    owner = "armory3d";
    repo = "armorpaint";
    inherit rev;
    hash = "sha256-ZGZVt1AbeS8BkfY4kZAnrX/w5PT7wy6u7RCKGw3hT1g=";
  };

  runtimeLibs = with pkgs; [
    vulkan-loader
    gtk3
    openssl
    alsa-lib
    libx11
    libxi
    libxrandr
    libxcursor
  ];

  armorpaint = pkgs.stdenv.mkDerivation {
    pname = "armorpaint";
    inherit version src;

    nativeBuildInputs = with pkgs; [
      clang
      gnumake
      pkg-config
      makeWrapper
    ];

    buildInputs = runtimeLibs ++ (with pkgs; [
      vulkan-headers
      glib
      pango
      cairo
      gdk-pixbuf
      atk
      harfbuzz
    ]);

    postPatch = ''
      patchShebangs base/make
      substituteInPlace base/project.c \
        --replace-fail 'os_popen("git log --pretty=format:\"%h\" -n 1")' '"6a9e631"'
    '';

    buildPhase = ''
      runHook preBuild
      export NIX_CFLAGS_COMPILE="$NIX_CFLAGS_COMPILE $(pkg-config --cflags gtk+-3.0)"
      cd paint
      bash ../base/make --compile
      cd ..
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/armorpaint $out/bin $out/share/icons/hicolor/256x256/apps
      cp -r paint/build/out/* $out/share/armorpaint/
      cp paint/icon.png $out/share/icons/hicolor/256x256/apps/armorpaint.png
      makeWrapper $out/share/armorpaint/ArmorPaint $out/bin/armorpaint \
        --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath runtimeLibs}
      runHook postInstall
    '';
  };
in
wrapGL armorpaint
