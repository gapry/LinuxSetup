{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "2.6-unstable-2026-12-05";

  src = pkgs.fetchFromGitHub {
    owner = "NatronGitHub";
    repo = "Natron";
    rev = "3afd2890df8d4b935195ce2738788430d3687247";
    fetchSubmodules = true;
    hash = "sha256-xP9fd0saqvlA1knUHhyDeI3KPbtjJbSMds3PQM7TS/Q=";
  };

  ocioConfigs = pkgs.fetchFromGitHub {
    owner = "NatronGitHub";
    repo = "OpenColorIO-Configs";
    rev = "d57a9b45201e7ff3eb0fa3716981131aa3613014";
    hash = "sha256-w3KW02A9NMHxn0jVwu53S/lqoaZYT1Viw5KSgMaE7dc=";
  };

  cimgHeader = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/dtschump/CImg/5a359b5b840892c49e97880ce691317163347f95/CImg.h";
    hash = "sha256-4Tjy3Kt9TDH2Y2qR+sOy1isrwm5WONXUvTp1eIqJ86w=";
  };

  cimgInpaint = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/dtschump/CImg/5a359b5b840892c49e97880ce691317163347f95/plugins/inpaint.h";
    hash = "sha256-mIUJTS6Jct/pMK8K+5Do8U5rciRFX+YYoYgVRLdmOxM=";
  };

  openfxIo = pkgs.stdenv.mkDerivation {
    pname = "openfx-io";
    version = "0-unstable-2026-12-04";

    src = pkgs.fetchFromGitHub {
      owner = "NatronGitHub";
      repo = "openfx-io";
      rev = "cad97a9b57582d0ceae6eb1f8349dc883188056c";
      fetchSubmodules = true;
      hash = "sha256-Q3eySJ94ffE0pGhl+CmvddAG18Chz4b/u9DCNPV40Qk=";
    };

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
    ];

    buildInputs = with pkgs; [
      opencolorio
      openexr
      imath
      ffmpeg
      openimageio
      libraw
      libpng
      lcms2
      boost
      zlib
      libGL
    ];

    cmakeFlags = [
      "-DCMAKE_BUILD_TYPE=Release"
      "-DBUILD_TESTING=OFF"
    ];
  };

  openfxMisc = pkgs.stdenv.mkDerivation {
    pname = "openfx-misc";
    version = "0-unstable-2026-12-04";

    src = pkgs.fetchFromGitHub {
      owner = "NatronGitHub";
      repo = "openfx-misc";
      rev = "c7de950e3abd3d4992050de84a6b1beb79ce7223";
      fetchSubmodules = true;
      hash = "sha256-0ss40d2Herms2BHMiIS108nLiBowux1GoWY7bpkyNTE=";
    };

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
    ];

    buildInputs = with pkgs; [
      fftw
      libGL
      libGLU
      glew
      libx11
    ];

    postPatch = ''
      cp ${cimgHeader} CImg/CImg.h
      chmod u+w CImg/CImg.h
      (cd CImg && sh patches/cimg-omp-rand.sh CImg.h && sh patches/cimg-run-realloc.sh CImg.h)
      cp ${cimgInpaint} CImg/Inpaint/inpaint.h
      chmod u+w CImg/Inpaint/inpaint.h
      patch -p0 -d CImg < CImg/Inpaint/inpaint.h.patch
      echo "5a359b5b840892c49e97880ce691317163347f95 6f3e1aa1e201135a01c32924200cb38e8c3ae7fe patches/cimg-omp-rand.sh patches/cimg-run-realloc.sh" > CImg/CImg.h.version
    '';

    cmakeFlags = [
      "-DCMAKE_BUILD_TYPE=Release"
      "-DFFT=fftw3"
      "-DBUILD_TESTING=OFF"
    ];
  };

  python3 = pkgs.python3;

  natron = pkgs.stdenv.mkDerivation {
    pname = "natron";
    inherit version src;

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
      qt6.wrapQtAppsHook
      python3.pkgs.shiboken6-generator
    ];

    buildInputs = with pkgs; [
      qt6.qtbase
      qt6.qtwayland
      boost
      expat
      cairo
      python3
      python3.pkgs.pyside6
      python3.pkgs.shiboken6
      python3.pkgs.qtpy
      libGL
      libGLU
      libx11
    ];

    cmakeFlags = [
      "-DCMAKE_BUILD_TYPE=Release"
      "-DNATRON_QT6=ON"
      "-DNATRON_BUILD_TESTS=OFF"
      "-DNATRON_OCIO_CONFIGS_DIR=${ocioConfigs}"
    ];

    qtWrapperArgs = [
      "--prefix"
      "PYTHONPATH"
      ":"
      (python3.pkgs.makePythonPath [
        python3.pkgs.qtpy
        python3.pkgs.pyside6
        python3.pkgs.shiboken6
      ])
      "--prefix"
      "OFX_PLUGIN_PATH"
      ":"
      "${openfxIo}/OFX/Plugins:${openfxMisc}/OFX/Plugins"
      "--set-default"
      "OCIO"
      "${placeholder "out"}/share/OpenColorIO-Configs/blender/config.ocio"
    ];

    postInstall = ''
      mkdir -p $out/share/icons/hicolor/256x256/apps
      cp $src/Gui/Resources/Images/natronIcon256_linux.png $out/share/icons/hicolor/256x256/apps/natron.png
      ln -sf $out/bin/Natron $out/bin/natron
      ln -sf $out/bin/NatronRenderer $out/bin/natron-renderer
    '';
  };
in
wrapGL natron
