set -euo pipefail

commonFlags=(
  -G Ninja
  -DCMAKE_BUILD_TYPE=Release
  "-DCMAKE_CUDA_ARCHITECTURES=$CUDA_ARCH"
  -DCMAKE_CUDA_RUNTIME_LIBRARY=Shared
  "-DCUDAToolkit_ROOT=$CUDAToolkit_ROOT"
)

cmake -S ../terminal/tools/vision -B vision "${commonFlags[@]}" \
  -DSTRATA_VISION_CUDA=ON \
  -DSTRATA_PORTABLE=OFF \
  "-DSTRATA_VIT_OWN_CPU_ARCH=$CPU_ARCH"

cmake -S ../engine -B qwen4 "${commonFlags[@]}" \
  -DSTRATA_GEOMETRY=q4_lite \
  -DSTRATA_ENABLE_CUDA=ON \
  -DSTRATA_BUILD_TESTS=OFF \
  -DSTRATA_BUILD_INKLING2=OFF \
  -DSTRATA_NATIVE_EXPERTS=ON \
  -DSTRATA_OWN_CPU_QUANT=ON

cmake -S ../engine/src/q4lite -B q4lite "${commonFlags[@]}" \
  "-DQ4LITE_CUDA_ARCH=$CUDA_ARCH" \
  -DCMAKE_CXX_FLAGS=-DSTRATA_GGUF_MAIN_DISABLED=1

cmake --build vision --parallel "$NIX_BUILD_CORES" --target strata-vision

cmake --build qwen4 --parallel "$NIX_BUILD_CORES" --target strata

cmake --build q4lite --parallel "$NIX_BUILD_CORES" --target strata-q4-lite
