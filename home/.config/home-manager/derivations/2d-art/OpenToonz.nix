{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "1.8.0";

  src = pkgs.fetchFromGitHub {
    owner = "opentoonz";
    repo = "opentoonz";
    rev = "v${version}";
    hash = "sha256-2pF6TxEirCR2b0VPrlGZfpbTInp5lq7hfSQAflrNRdM=";
  };

  opentoonz = pkgs.stdenv.mkDerivation {
    pname = "opentoonz";
    inherit version src;

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
      qt5.wrapQtAppsHook
    ];

    buildInputs = with pkgs; [
      qt5.qtbase
      qt5.qtsvg
      qt5.qtscript
      qt5.qttools
      qt5.qtmultimedia
      qt5.qtserialport
      qt5.qtwayland
      boost
      superlu
      openblas
      lz4
      lzo
      xz
      zlib
      libusb1
      libpng
      libjpeg_turbo
      glew
      freeglut
      libGLU
      libGL
      freetype
      json_c
      libmypaint
      opencv
    ];

    cmakeDir = "../toonz/sources";

    cmakeFlags = [
      "-DCMAKE_BUILD_TYPE=Release"
      "-DWITH_TRANSLATION=OFF"
      "-DCMAKE_SKIP_BUILD_RPATH=ON"
      "-DCMAKE_BUILD_WITH_INSTALL_RPATH=ON"
      "-DCMAKE_INSTALL_RPATH=${placeholder "out"}/lib/opentoonz"
      "-DCMAKE_INSTALL_RPATH_USE_LINK_PATH=ON"
    ];

    postPatch = ''
      substituteInPlace toonz/sources/toonz/CMakeLists.txt \
        --replace-fail 'cp -r \$OPENTOONZ_BASE/share/opentoonz/stuff \$HOME/.config/OpenToonz' \
                       'cp -r --no-preserve=mode \$OPENTOONZ_BASE/share/opentoonz/stuff \$HOME/.config/OpenToonz'
    '';

    preConfigure = ''
      pushd thirdparty/tiff-4.0.3
      CFLAGS="-fPIC" CXXFLAGS="-fPIC" ./configure --with-pic --disable-jbig
      make -j$NIX_BUILD_CORES
      popd
    '';
  };
in
wrapGL opentoonz
