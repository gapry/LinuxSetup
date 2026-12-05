{ pkgs, python }:

pkgs.openvdb.overrideAttrs (old: {
  pname = "openvdb-python";

  outputs = [ "out" ];

  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ python ];

  buildInputs = (old.buildInputs or [ ]) ++ [
    pkgs.openvdb
    python
    python.pkgs.nanobind
    python.pkgs.numpy
  ];

  cmakeFlags = (old.cmakeFlags or [ ]) ++ [
    "-DOPENVDB_BUILD_CORE=OFF"
    "-DOPENVDB_BUILD_BINARIES=OFF"
    "-DOPENVDB_BUILD_NANOVDB=OFF"
    "-DOPENVDB_BUILD_PYTHON_MODULE=ON"
    "-Dnanobind_DIR=${python.pkgs.nanobind}/${python.sitePackages}/nanobind/cmake"
  ];
  postFixup = "";
})
