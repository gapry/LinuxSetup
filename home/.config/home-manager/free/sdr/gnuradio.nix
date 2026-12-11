{ pkgs, config, ... }:

let
  python = pkgs.python3.override {
    self = python;
    packageOverrides = pythonFinal: pythonPrev: {
      pyqtgraph = pythonPrev.pyqtgraph.overridePythonAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          # https://github.com/pyqtgraph/pyqtgraph/pull/3640#issuecomment-5828292812
          # https://github.com/pyqtgraph/pyqtgraph/issues/2486
          # https://github.com/pyqtgraph/pyqtgraph/pull/3642
          # https://github.com/pyqtgraph/pyqtgraph/commit/36b2206ff426e4dbd915a8e8247c483165f2a253
          ../../patches/pyqtgraph-qt612-compact-moveto.patch
        ];
      });
    };
  };

  gnuradio = pkgs.gnuradio.override {
    unwrapped = pkgs.gnuradio.unwrapped.override { inherit python; };
  };
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap gnuradio)
  ];
}
