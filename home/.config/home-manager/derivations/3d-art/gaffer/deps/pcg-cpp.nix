{ pkgs }:

pkgs.runCommand "pcg-cpp"
{
  src = pkgs.fetchFromGitHub {
    owner = "imneme";
    repo = "pcg-cpp";
    rev = "428802d1a5634f96bcd0705fab379ff0113bcf13";
    hash = "sha256-pQq5ltuX0CHD8VOi230qFZRTSSZMWh7+bJQ+s0RZnXA=";
  };
} ''
  mkdir -p $out/include/pcg
  cp -r $src/include/* $out/include/pcg/
''
