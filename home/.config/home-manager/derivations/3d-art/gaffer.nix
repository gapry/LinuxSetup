{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "1.7.8.0";

  src = pkgs.fetchurl {
    url = "https://github.com/GafferHQ/gaffer/releases/download/${version}/gaffer-${version}-linux.tar.gz";
    hash = "sha256-deOnZxtPByNW3+1+MRruGWrT8AUHd3Z6OficjS1AzvQ=";
  };

  gaffer = pkgs.stdenv.mkDerivation {
    pname = "gaffer";
    inherit version src;

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
    ];

    buildInputs = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      bzip2
      xz
      expat
      glib
      dbus
      fontconfig
      freetype
      libGL
      libGLU
      libdrm
      libgbm
      libxkbcommon
      libx11
      libxext
      libxrender
      libxi
      libxrandr
      libxcursor
      libxfixes
      libxcomposite
      libxdamage
      libxinerama
      libxtst
      libxt
      libsm
      libice
      libxcb
      libxcb-cursor
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      libxcb-wm
      wayland
      alsa-lib
      pulseaudio
      nss
      nspr
      gtk3
      krb5
      libuuid
      libxcrypt-legacy
      openssl
      sqlite
      ncurses
      readline
      libffi
      cups
    ];

    autoPatchelfIgnoreMissingDeps = [
      "libai.so"
      "libprman.so"
      "libpxrcore.so"
      "lib3delight.so"
      "libcuda.so.1"
      "libcudart.so.12"
      "liboptix.so*"
      "libclang.so.17"
      "libcrypto.so.1.1"
      "libssl.so.1.1"
    ];

    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/opt/gaffer $out/bin $out/share/icons/hicolor/96x96/apps
      cp -a . $out/opt/gaffer/
      ln -s $out/opt/gaffer/bin/gaffer $out/bin/gaffer
      cp $out/opt/gaffer/graphics/GafferLogoMini.png $out/share/icons/hicolor/96x96/apps/gaffer.png
      runHook postInstall
    '';
  };
in
wrapGL gaffer
