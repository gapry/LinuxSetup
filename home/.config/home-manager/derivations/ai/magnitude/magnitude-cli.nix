{ pkgs, version, src, bunDeps }:

pkgs.stdenv.mkDerivation {
  pname = "magnitude-cli";
  inherit version src;

  nativeBuildInputs = [ pkgs.bun ];

  patches = [ ./patch/cuda-driver-path.patch ];

  postPatch = ''
    cp -a ${bunDeps}/. .
    chmod -R u+w .
    mkdir -p packages/ripgrep/bin
    cp ${pkgs.ripgrep}/bin/rg packages/ripgrep/bin/rg
  '';

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    bun run packages/version/scripts/generate-version.ts
    MAGNITUDE_NODE_HEADERS=${pkgs.nodejs}/include/node \
      bun run packages/daemon-management/scripts/build-native.ts

    flags=(
      --compile
      --compile-executable-path=${pkgs.bun}/bin/bun
      --compile-exec-argv=--use-system-ca
      --no-compile-autoload-dotenv
      --no-compile-autoload-bunfig
    )

    bun build cli/src/index.ts "''${flags[@]}" --outfile=bin/magnitude \
      --external electron --external chromium-bidi \
      --define 'process.platform="linux"' --define 'process.arch="x64"'
    bun build packages/acn/src/binary.ts "''${flags[@]}" --outfile=bin/magnitude-service

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    resources="$out/libexec/magnitude/cli/${version}"
    install -Dm755 -t "$resources" bin/magnitude bin/magnitude-service \
      packages/daemon-management/dist/native/linux-x64/desktop-host.node \
      packages/daemon-management/dist/native/linux-x64/magnitude-command

    runHook postInstall
  '';

  dontStrip = true;
  dontPatchELF = true;
}
