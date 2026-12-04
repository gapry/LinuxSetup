{ pkgs, wrapGL ? (pkg: pkg) }:

let
  p = pkgs.unstable;

  version = "0.15.4";

  src = p.fetchFromGitHub {
    owner = "islandmed";
    repo = "SculptForge";
    rev = "v${version}";
    hash = "sha256-gK6q+P3GM0LSXWP7CkiHOqlQCgoES8Lds7yTQ0l2/rc=";
  };

  glmSrc = p.fetchFromGitHub {
    owner = "g-truc";
    repo = "glm";
    rev = "1.0.1";
    hash = "sha256-GnGyzNRpzuguc3yYbEFtYLvG+KiCtRAktiN+NvbOICE=";
  };

  imguiSrc = p.fetchFromGitHub {
    owner = "ocornut";
    repo = "imgui";
    rev = "v1.91.9";
    hash = "sha256-a9qmk7sN/ZZul5VvDoa11frblYDaZLcvfs/WQLZ2KJY=";
  };

  wasmtimeSrc = p.fetchzip {
    url = "https://github.com/bytecodealliance/wasmtime/releases/download/v51.0.0/wasmtime-v51.0.0-x86_64-linux-c-api.tar.xz";
    hash = "sha256-EAG/U3lbbZDJcLEoom5DQDAF3q1gnvS0rfswV1Yla8M=";
  };

  sculptforge = p.stdenv.mkDerivation {
    pname = "sculptforge";
    inherit version src;

    nativeBuildInputs = with p; [
      cmake
      pkg-config
    ];

    buildInputs = with p; [
      sdl3
      curl
      zstd
      libGL
    ];

    cmakeFlags = [
      "-DCMAKE_BUILD_TYPE=Release"
      "-DSCULPTFORGE_USE_SYSTEM_SDL=ON"
      "-DSCULPTFORGE_UPDATE_CHECK=OFF"
      "-DSCULPTFORGE_BUILD_TESTS=OFF"
      "-DSCULPTFORGE_WEBRTC=OFF"
      "-DSCULPTFORGE_MOLD=OFF"
      "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
      "-DFETCHCONTENT_SOURCE_DIR_GLM=${glmSrc}"
      "-DFETCHCONTENT_SOURCE_DIR_IMGUI=${imguiSrc}"
      "-DFETCHCONTENT_SOURCE_DIR_WASMTIME_LINUX_X86_64=${wasmtimeSrc}"
    ];
  };
in
wrapGL sculptforge
