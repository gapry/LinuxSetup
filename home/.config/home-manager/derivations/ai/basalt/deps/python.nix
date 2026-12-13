{ pkgs }:

pkgs.python3.withPackages (ps: with ps; [
  jinja2
  markupsafe
  numpy
  pillow
  psutil
  pypdf
  pyyaml
  regex
  tqdm
])
