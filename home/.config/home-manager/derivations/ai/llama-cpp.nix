{ pkgs, wrapGL ? (pkg: pkg) }:

let
  lib = pkgs.lib;
  version = "1.1.1";

  cudaPkgs = import pkgs.path {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };

  cudaPackages = cudaPkgs.cudaPackages;

  llamaCpp = cudaPackages.backendStdenv.mkDerivation {
    pname = "llama-cpp";
    inherit version;

    # nix-prefetch-url --unpack https://github.com/ggml-org/llama.cpp/archive/refs/tags/v1.1.1.tar.gz | xargs nix hash convert --hash-algo sha256 --to sri
    #
    # nix-prefetch-git --url https://github.com/ggml-org/llama.cpp --rev refs/tags/v1.1.1 | jq '{hash}'
    src = pkgs.fetchFromGitHub {
      owner = "ggml-org";
      repo = "llama.cpp";
      tag = "v${version}";
      hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
    };

    nativeBuildInputs = [
      pkgs.cmake
      pkgs.ninja
      pkgs.pkg-config
      pkgs.installShellFiles
      pkgs.autoAddDriverRunpath
      cudaPackages.cuda_nvcc
    ];

    buildInputs = [
      pkgs.openssl
      cudaPackages.cccl
      cudaPackages.cuda_cudart
      cudaPackages.cuda_nvml_dev
      cudaPackages.libcublas
    ];

    cmakeFlags = [
      (lib.cmakeBool "BUILD_SHARED_LIBS" true)
      (lib.cmakeBool "LLAMA_BUILD_EXAMPLES" false)
      (lib.cmakeBool "LLAMA_BUILD_SERVER" true)
      (lib.cmakeBool "LLAMA_BUILD_TESTS" false)
      (lib.cmakeBool "LLAMA_TESTS_INSTALL" false)
      (lib.cmakeBool "LLAMA_OPENSSL" true)
      (lib.cmakeBool "GGML_NATIVE" false)
      (lib.cmakeBool "GGML_CPU_ALL_VARIANTS" false)
      (lib.cmakeBool "GGML_AVX" true)
      (lib.cmakeBool "GGML_AVX2" true)
      (lib.cmakeBool "GGML_FMA" true)
      (lib.cmakeBool "GGML_F16C" true)
      (lib.cmakeBool "GGML_BMI2" true)
      (lib.cmakeBool "GGML_AVX512" true)
      (lib.cmakeBool "GGML_AVX512_VBMI" true)
      (lib.cmakeBool "GGML_AVX512_VNNI" true)
      (lib.cmakeBool "GGML_CUDA" true)
      (lib.cmakeBool "GGML_CUDA_FA_ALL_QUANTS" true)
      (lib.cmakeBool "GGML_CUDA_F16" true)
      (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" "86")
    ];

    postInstall = ''
      installShellCompletion --cmd llama-server --bash <($out/bin/llama-server --completion-bash)
    '';
  };
in
wrapGL llamaCpp
