{ pkgs, src, version, engine }:

let
  python = import ./deps/python.nix { inherit pkgs; };
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "basalt";
  inherit version src;

  nativeBuildInputs = [ pkgs.python3 ];

  dontBuild = true;
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    app="$out/libexec/basalt"
    export PYTHONDONTWRITEBYTECODE=1
    mkdir -p bin
    cp ${engine}/libexec/basalt/bin/* bin/
    python3 ${./scripts/install-release.py} "$app"

    ln -s ${python} "$app/.venv"
    mkdir -p "$out/bin"
    ln -s "$app/bin/basalt" "$out/bin/basalt"
    ln -s "$app/bin/basalt-bench" "$out/bin/basalt-bench"
    ln -s "$app/bin/basalt-probe" "$out/bin/basalt-probe"

    runHook postInstall
  '';

  passthru = { inherit engine; };

  meta = {
    mainProgram = "basalt";
    platforms = [ "x86_64-linux" ];
  };
}
