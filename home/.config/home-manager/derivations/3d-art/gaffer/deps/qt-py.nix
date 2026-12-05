{ pkgs, python }:

python.pkgs.buildPythonPackage {
  pname = "Qt.py";

  version = "1.4.6";

  pyproject = true;

  src = pkgs.fetchFromGitHub {
    owner = "mottosso";
    repo = "Qt.py";
    rev = "1.4.6";
    hash = "sha256-J2FZsNS2kf0OXyRnXLrF/X0N+sX2Dh5r5bzZ+PdK+U8=";
  };

  patches = [
    ../patches/qt-py-pyside6-enums.patch
  ];

  build-system = [ python.pkgs.setuptools ];

  dontCheckRuntimeDeps = true;

  doCheck = false;
}
