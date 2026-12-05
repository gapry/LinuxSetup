{ pkgs, python, pyVer, pythonEnv, boostPy }:

let
  version = "10.7.4.0";
in
pkgs.stdenv.mkDerivation {
  pname = "cortex";
  inherit version;

  src = pkgs.fetchFromGitHub {
    owner = "ImageEngine";
    repo = "cortex";
    rev = version;
    hash = "sha256-Uj5iPhi8mtkBXGreJTgIuV6D4QGdts31c4XVLbzpAjk=";
  };

  patches = [
    ../patches/cortex-boost-191.patch
    ../patches/cortex-openvdb-header.patch
    ../patches/cortex-monolithic-usd.patch
  ];

  nativeBuildInputs = [
    pkgs.scons
    pkgs.pkg-config
    pythonEnv
  ];

  buildInputs = [
    boostPy
    pkgs.tbb
    pkgs.imath
    pkgs.openexr
    pkgs.openimageio
    pkgs.opencolorio
    pkgs.openshadinglanguage
    pkgs.openvdb
    pkgs.alembic
    pkgs.hdf5
    pkgs.c-blosc
    pkgs.freetype
    pkgs.glew
    pkgs.libGL
    pkgs.libGLU
    pkgs.libx11
    pkgs.libxext
    pkgs.openusd
    pkgs.zlib
    python.pkgs.pybind11
    python.pkgs.nanobind
  ];

  hardeningDisable = [ "format" ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    export PYTHONUTF8=1
    export LANG=C.UTF-8

    NANOBIND_DIR="${python.pkgs.nanobind}/${python.sitePackages}/nanobind" \
    NANOBIND_OUT_DIR="$TMPDIR/nanobind" \
    PYTHON_INCLUDE_DIR="${python}/include/python${python.pythonVersion}" \
      bash ${../scripts/build-nanobind.sh}

    envVarsToImport=$(env | cut -d= -f1 | grep -E '^(PATH|NIX_|LOCALE|LANG|LC_|PYTHON|PKG_CONFIG|LD_|LIBRARY_PATH|CPATH|CPLUS_INCLUDE_PATH)' | tr '\n' ' ')

    scons -j$NIX_BUILD_CORES \
      INSTALL_PREFIX=$out \
      WARNINGS_AS_ERRORS=0 \
      BUILD_TYPE=RELEASE \
      CXXSTD=c++17 \
      WITH_GL=1 \
      WITH_USD_MONOLITHIC=1 \
      BOOST_LIB_SUFFIX="" \
      BOOST_PYTHON_LIB_SUFFIX="${pyVer}" \
      BOOST_INCLUDE_PATH="${pkgs.lib.getDev boostPy}/include" \
      BOOST_LIB_PATH="${pkgs.lib.getLib boostPy}/lib" \
      TBB_INCLUDE_PATH="${pkgs.lib.getDev pkgs.tbb}/include" \
      TBB_LIB_PATH="${pkgs.lib.getLib pkgs.tbb}/lib" \
      OPENEXR_INCLUDE_PATH="${pkgs.lib.getDev pkgs.openexr}/include" \
      OPENEXR_LIB_PATH="${pkgs.lib.getLib pkgs.openexr}/lib" \
      ILMBASE_INCLUDE_PATH="${pkgs.lib.getDev pkgs.imath}/include" \
      ILMBASE_LIB_PATH="${pkgs.lib.getLib pkgs.imath}/lib" \
      FREETYPE_INCLUDE_PATH="${pkgs.lib.getDev pkgs.freetype}/include/freetype2" \
      FREETYPE_LIB_PATH="${pkgs.lib.getLib pkgs.freetype}/lib" \
      OIIO_INCLUDE_PATH="${pkgs.lib.getDev pkgs.openimageio}/include" \
      OIIO_LIB_PATH="${pkgs.lib.getLib pkgs.openimageio}/lib" \
      OSL_INCLUDE_PATH="${pkgs.lib.getDev pkgs.openshadinglanguage}/include" \
      OSL_LIB_PATH="${pkgs.lib.getLib pkgs.openshadinglanguage}/lib" \
      VDB_INCLUDE_PATH="${pkgs.lib.getDev pkgs.openvdb}/include" \
      VDB_LIB_PATH="${pkgs.lib.getLib pkgs.openvdb}/lib" \
      ALEMBIC_INCLUDE_PATH="${pkgs.lib.getDev pkgs.alembic}/include" \
      ALEMBIC_LIB_PATH="${pkgs.lib.getLib pkgs.alembic}/lib" \
      HDF5_INCLUDE_PATH="${pkgs.lib.getDev pkgs.hdf5}/include" \
      HDF5_LIB_PATH="${pkgs.lib.getLib pkgs.hdf5}/lib" \
      BLOSC_INCLUDE_PATH="${pkgs.lib.getDev pkgs.c-blosc}/include" \
      BLOSC_LIB_PATH="${pkgs.lib.getLib pkgs.c-blosc}/lib" \
      GLEW_INCLUDE_PATH="${pkgs.lib.getDev pkgs.glew}/include" \
      GLEW_LIB_PATH="${pkgs.lib.getLib pkgs.glew}/lib" \
      USD_INCLUDE_PATH="${pkgs.lib.getDev pkgs.openusd}/include" \
      USD_LIB_PATH="${pkgs.lib.getLib pkgs.openusd}/lib" \
      PYBIND11_INCLUDE_PATH="${python.pkgs.pybind11}/include" \
      NANOBIND_INCLUDE_PATH="${python.pkgs.nanobind}/${python.sitePackages}/nanobind/include" \
      NANOBIND_LIB_PATH="$TMPDIR/nanobind" \
      PYTHON_CONFIG="${python}/bin/python3-config" \
      PYTHON="${pythonEnv}/bin/python3" \
      ENV_VARS_TO_IMPORT="$envVarsToImport" \
      install

    runHook postBuild
  '';

  dontInstall = true;
}
