{ pkgs, src, version }:

let
  lib = pkgs.lib;

  inherit (import ./configs/hardware.nix) cpuArch cudaCapability;

  cudaHostFlags = "-Xcompiler=-march=${cpuArch},-mtune=${cpuArch}";

  cudaPkgs = import pkgs.path {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };

  cuda = cudaPkgs.cudaPackages_13_0;

  ffmpeg = pkgs.ffmpeg-headless;

  programs = [ "basalt" "basalt-bench" "basalt-probe" "basalt-vision" ];
in
cuda.backendStdenv.mkDerivation {
  pname = "basalt-engine";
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
  ];

  env.NIX_CFLAGS_COMPILE = "-march=${cpuArch} -mtune=${cpuArch}";
  env.CUDAFLAGS = cudaHostFlags;

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaCapability)
    (lib.cmakeFeature "BASALT_MODELS" "all")
    (lib.cmakeBool "PEER_ADA" false)
    (lib.cmakeBool "PEER_AMPERE" false)
    (lib.cmakeBool "BASALT_NVTX" false)
    (lib.cmakeBool "BUILD_TESTING" false)
    (lib.cmakeBool "WERROR" false)
  ];

  ninjaFlags = programs;

  installPhase = ''
    runHook preInstall

    for program in ${lib.concatStringsSep " " programs}; do
      install -Dm755 "../bin/$program" "$out/libexec/basalt/bin/$program"
    done

    runHook postInstall
  '';

  postFixup = ''
    for program in ${lib.concatStringsSep " " programs}; do
      patchelf --add-rpath ${lib.getLib ffmpeg}/lib "$out/libexec/basalt/bin/$program"
    done
  '';
}
