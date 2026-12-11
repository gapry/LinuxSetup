{ pkgs, wrapGL ? (pkg: pkg) }:

let
  lib = pkgs.lib;
  version = "9.11";
  majorVersion = lib.versions.major version;

  videoInputs = with pkgs; [
    ffmpeg
    harvid
    xjadeo
  ];

  ardour = pkgs.stdenv.mkDerivation {
    pname = "ardour";
    inherit version;

    src = pkgs.fetchgit {
      url = "https://git.ardour.org/ardour/ardour.git";
      tag = version;
      hash = "sha256-V2q9ccDcH/UPbBEkI5pHPKQVDWcF/6fzD/EPmpOiePg=";
    };

    patches = [
      ./patches/nix-asm-flags.patch
      ./patches/nix-revision.patch
      ./patches/nix-video-tools.patch
    ];

    nativeBuildInputs = with pkgs; [
      doxygen
      graphviz
      installShellFiles
      itstool
      makeWrapper
      perl
      pkg-config
      python3
      wafHook
    ];

    buildInputs = (with pkgs; [
      alsa-lib
      aubio
      boost
      cairomm_1_0
      cppunit
      curl
      dbus
      fftw
      fftwSinglePrec
      flac
      fluidsynth
      glibmm_2_4
      hidapi
      itstool
      kissfft
      libarchive
      libjack2
      libjpeg
      liblo
      libltc
      libogg
      libpulseaudio
      librdf_rasqal
      libsamplerate
      libsigcxx_2_0
      libsndfile
      libusb1
      libuv
      libwebsockets
      libxi
      libxinerama
      libxml2
      libxrandr
      libxslt
      lilv
      lrdf
      lv2
      pango
      pangomm_1_4
      perl
      python3
      qm-dsp
      readline
      rubberband
      serd
      sord
      soundtouch
      sratom
      suil
      taglib
      vamp-plugin-sdk
    ]) ++ videoInputs;

    wafConfigureFlags = [
      "--cxx17"
      "--docs"
      "--freedesktop"
      "--no-phone-home"
      "--optimize"
      "--ptformat"
    ];

    env = {
      NIX_CFLAGS_COMPILE = toString [
        "-I${lib.getInclude pkgs.serd}/include/serd-0"
        "-I${lib.getInclude pkgs.sratom}/include/sratom-0"
        "-I${lib.getInclude pkgs.sord}/include/sord-0"
        "-D_GNU_SOURCE"
      ];
      LINKFLAGS = "-lpthread";
    };

    postInstall = ''
      installManPage ardour.1
      install -vDm 644 "build/gtk2_ardour/ardour.xml" \
        -t "$out/share/mime/packages"
      install -vDm 644 "build/gtk2_ardour/ardour${majorVersion}.desktop" \
        -t "$out/share/applications"
      for size in 16 22 32 48 256 512; do
        install -vDm 644 "gtk2_ardour/resources/Ardour-icon_''${size}px.png" \
          "$out/share/icons/hicolor/''${size}x''${size}/apps/ardour${majorVersion}.png"
      done
      wrapProgram "$out/bin/ardour${majorVersion}" \
        --prefix PATH : "${lib.makeBinPath videoInputs}"
      ln -s "ardour${majorVersion}" "$out/bin/ardour"
    '';
  };
in
wrapGL ardour
