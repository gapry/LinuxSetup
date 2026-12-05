{ pkgs, python, boostPy }:

pkgs.imath.overrideAttrs (old: {
  pname = "imath-python";

  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ python ];

  buildInputs = (old.buildInputs or [ ]) ++ [ boostPy python python.pkgs.numpy ];

  cmakeFlags = (old.cmakeFlags or [ ]) ++ [
    "-DPYTHON=ON"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
    "-DPYIMATH_OVERRIDE_PYTHON_INSTALL_DIR=${placeholder "out"}/${python.sitePackages}"
  ];
})
