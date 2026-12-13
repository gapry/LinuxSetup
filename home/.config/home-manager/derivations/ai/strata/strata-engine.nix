{ pkgs, src, version }:

let
  lib = pkgs.lib;

  inherit (import ./configs/hardware.nix) cpuArch cudaCapability minDriver;

  cudaArch = "${cudaCapability}-real";

  cudaHostFlags = "-Xcompiler=-march=${cpuArch},-mtune=${cpuArch}";

  cudaPkgs = import pkgs.path {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };

  cuda = cudaPkgs.cudaPackages_13_0;
in
cuda.backendStdenv.mkDerivation {
  pname = "strata-engine";
  inherit version src;

  nativeBuildInputs = [
    pkgs.cmake
    pkgs.ninja
    pkgs.python3
    pkgs.autoAddDriverRunpath
    cuda.cuda_nvcc
  ];

  buildInputs = [
    cuda.cccl
    cuda.cuda_cudart
    cuda.libcublas
    pkgs.zstd
  ];

  env.NIX_CFLAGS_COMPILE = "-march=${cpuArch} -mtune=${cpuArch}";
  env.CUDAFLAGS = cudaHostFlags;
  env.CPU_ARCH = cpuArch;
  env.CUDA_ARCH = cudaArch;

  patches = [ ./patches/vision-cpu-architecture.patch ];

  cmakeDir = "../engine";

  cmakeFlags = [
    (lib.cmakeBool "STRATA_ENABLE_CUDA" true)
    (lib.cmakeBool "STRATA_BUILD_HY4" true)
    (lib.cmakeBool "STRATA_BUILD_HY4_FLASH" true)
    (lib.cmakeBool "STRATA_BUILD_INKLING2" true)
    (lib.cmakeBool "STRATA_BUILD_LING32" true)
    (lib.cmakeBool "STRATA_BUILD_TESTS" false)
    (lib.cmakeBool "STRATA_NATIVE_EXPERTS" true)
    (lib.cmakeBool "STRATA_OWN_CPU_QUANT" true)
    (lib.cmakeBool "LING32_CUDA" true)
    (lib.cmakeFeature "LING32_CUDA_ARCH" cudaArch)
    (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaArch)
    (lib.cmakeFeature "CMAKE_CUDA_RUNTIME_LIBRARY" "Shared")
  ];

  ninjaFlags = [ "strata" "strata-hy4" "strata-inkling" "strata-ling32" ];

  postBuild = ''
    CUDAToolkit_ROOT="$CUDAToolkit_ROOT" bash ${./scripts/build-engine.sh}
  '';

  installPhase = ''
    runHook preInstall

    bash ${./scripts/install-engine.sh}

    runHook postInstall
  '';

  postPhases = [ "writeComponentManifests" ];

  writeComponentManifests = ''
    engineVersion=$(sed -n 's/^project(strata VERSION \([0-9.]*\).*/\1/p' ../engine/CMakeLists.txt)
    test -n "$engineVersion"
    python3 ${./scripts/write-component-manifests.py} \
      "$out/libexec/strata/components" "$engineVersion" "${cudaCapability}" "${minDriver}"
  '';
}
