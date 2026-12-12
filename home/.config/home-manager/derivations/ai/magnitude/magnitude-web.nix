{ pkgs, version, src, bunDeps }:

pkgs.stdenvNoCC.mkDerivation {
  pname = "magnitude-web";
  inherit version src;

  nativeBuildInputs = [ pkgs.bun pkgs.nodejs ];

  postPatch = ''
    cp -a ${bunDeps}/. .
    chmod -R u+w .
    patchShebangs --build node_modules/vite/bin
  '';

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    bun run packages/version/scripts/generate-version.ts
    bun run --cwd web build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/magnitude"
    cp -r web/dist "$out/share/magnitude/web"
    runHook postInstall
  '';
}
