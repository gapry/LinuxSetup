{ pkgs }:

pkgs.python3.withPackages (ps: with ps; [
  jinja2
  numpy
  pillow
  psutil
  pyyaml
  regex
  requests
  textual
  tqdm
  truststore
  zstandard
])
