{ pkgs, src, version, engine }:

let
  python = import ./deps/python.nix { inherit pkgs; };
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "strata";
  inherit version src;

  nativeBuildInputs = [ pkgs.makeWrapper pkgs.python3 ];

  dontBuild = true;

  patches = [
    ./patches/nix-engine-components.patch
    ./patches/nix-managed-updates.patch
  ];

  installPhase = ''
    runHook preInstall

    app="$out/libexec/strata"

    export PYTHONDONTWRITEBYTECODE=1
    python3 ${./scripts/install-terminal.py} "$app"

    printf '%s\n' '${version}' > "$app/VERSION"

    install -Dm755 terminal/bin/strata "$app/bin/strata"
    install -Dm644 ${./scripts/configure.py} "$app/scripts/configure.py"
    install -Dm644 ${./configs/server.json} "$app/configs/server.json"

    ln -s ${python} "$app/python"

    makeWrapper "$app/bin/strata" "$out/bin/strata" \
      --set STRATA_PYTHON ${python}/bin/python3 \
      --set PYTHONNOUSERSITE 1 \
      --set STRATA_NO_HANDOVER 1 \
      --set NIX_STRATA_COMPONENTS ${engine}/libexec/strata/components

    makeWrapper ${python}/bin/python3 "$out/bin/strata-config" \
      --add-flags "$app/scripts/configure.py" \
      --set PYTHONNOUSERSITE 1 \
      --set STRATA_EXECUTABLE "$out/bin/strata"

    runHook postInstall
  '';

  passthru = { inherit engine; };

  meta = {
    mainProgram = "strata";
    platforms = [ "x86_64-linux" ];
  };
}
