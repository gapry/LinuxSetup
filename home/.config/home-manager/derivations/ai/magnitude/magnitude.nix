{ pkgs, wrapGL ? (pkg: pkg) }:

let
  version = "0.3.28";

  src = pkgs.fetchFromGitHub {
    owner = "magnitudedev";
    repo = "magnitude";
    tag = "@magnitudedev/cli@${version}";
    hash = "sha256-l9jaOpz02Qaokc/JhvbfHg/gjiKAE/uohImJtZzi5AA=";
  };

  bunDeps = pkgs.stdenvNoCC.mkDerivation {
    pname = "magnitude-bun-deps";
    inherit version src;

    nativeBuildInputs = [ pkgs.bun pkgs.cacert ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild
      export HOME="$TMPDIR"
      export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
      bun install --frozen-lockfile --ignore-scripts
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      find . -type d -name node_modules -prune -exec cp -a --parents -t "$out" '{}' +
      runHook postInstall
    '';

    dontFixup = true;
    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-UntwkR/G2BhfUbWCWOIr2w/kkLngOMnTEgA5P4QthDM=";
  };

  engine = import ./magnitude-engine.nix { inherit pkgs version src; };
  cli = import ./magnitude-cli.nix { inherit pkgs version src bunDeps; };
  web = import ./magnitude-web.nix { inherit pkgs version src bunDeps; };

  magnitude = pkgs.stdenvNoCC.mkDerivation {
    pname = "magnitude";
    inherit version;

    nativeBuildInputs = [ pkgs.makeWrapper ];

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      makeWrapper ${cli}/libexec/magnitude/cli/${version}/magnitude "$out/bin/magnitude" \
        --set MAGNITUDE_ICN_PATH ${engine}/libexec/magnitude/installation.json \
        --set MAGNITUDE_WEB_DIST ${web}/share/magnitude/web \
        --run '. ${./scripts/hardware-info.sh}'

      ln -s ${engine}/bin/magnitude-inference "$out/bin/magnitude-inference"
      ln -s ${engine}/bin/magnitude-serve "$out/bin/magnitude-serve"

      runHook postInstall
    '';

    passthru = { inherit bunDeps; };

    meta = {
      mainProgram = "magnitude";
      platforms = [ "x86_64-linux" ];
    };
  };
in
wrapGL magnitude
