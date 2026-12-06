{ pkgs, wrapGL ? (pkg: pkg) }:

let
  lib = pkgs.lib;
  version = "9.11";
  majorVersion = lib.versions.major version;

  videoInputs = with pkgs; [
    harvid
    xjadeo
  ];

  bundledContent = pkgs.fetchzip {
    url = "https://web.archive.org/web/20221026200824/http://stuff.ardour.org/loops/ArdourBundledMedia.zip";
    hash = "sha256-IbPQWFeyMuvCoghFl1ZwZNNcSvLNsH84rGArXnw+t7A=";
    stripRoot = false;
  };

  ardour = pkgs.stdenv.mkDerivation {
    pname = "ardour";
    inherit version;

    src = pkgs.fetchgit {
      url = "https://github.com/Ardour/ardour.git";
      tag = version;
      hash = "sha256-V2q9ccDcH/UPbBEkI5pHPKQVDWcF/6fzD/EPmpOiePg=";
    };

    postPatch = ''
      printf '#include "libs/ardour/ardour/revision.h"\nnamespace ARDOUR { const char* revision = "${version}"; const char* date = ""; }\n' > libs/ardour/revision.cc
      patchShebangs ./tools/
      substituteInPlace libs/ardour/wscript \
        --replace-fail "if bld.env['build_target'] == 'mingw':" "if True:"
      substituteInPlace libs/ardour/video_tools_paths.cc \
        --replace-fail 'ffmpeg_exe = X_("");' 'ffmpeg_exe = X_("${lib.getExe pkgs.ffmpeg}");' \
        --replace-fail 'ffprobe_exe = X_("");' 'ffprobe_exe = X_("${lib.getExe' pkgs.ffmpeg "ffprobe"}");' \
        --replace-fail 'harvid_exe = "";' 'harvid_exe = "${lib.getExe pkgs.harvid}";' \
        --replace-fail 'xjadeo_exe = X_("");' 'xjadeo_exe = X_("${lib.getExe' pkgs.xjadeo "xjremote"}");'
    '';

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
      ffmpeg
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
      cp -rp "${bundledContent}"/* "$out/share/ardour${majorVersion}/media"
      wrapProgram "$out/bin/ardour${majorVersion}" \
        --prefix PATH : "${lib.makeBinPath videoInputs}"
      ln -s "ardour${majorVersion}" "$out/bin/ardour"
    '';
  };
in
wrapGL ardour
