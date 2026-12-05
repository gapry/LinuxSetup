{ config, ... }:

let
  backends = {
    nixgl = config.lib.nixGL.wrap;
  };

  defaultBackend = "nixgl";

  wrapWith = backend: pkg:
    if builtins.hasAttr backend backends then
      backends.${backend} pkg
    else
      throw "Unknown GPU driver backend: ${backend}";
in
{
  imports = [ ./nixgl.nix ];

  lib.gpuDriver = {
    inherit backends defaultBackend wrapWith;
    wrap = wrapWith defaultBackend;
  };
}
