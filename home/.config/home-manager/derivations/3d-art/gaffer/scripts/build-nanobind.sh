set -euo pipefail

mkdir -p "$NANOBIND_OUT_DIR"

$CXX -std=c++17 -O2 -fPIC \
  -I"$NANOBIND_DIR/include" \
  -I"$NANOBIND_DIR/ext/robin_map/include" \
  -I"$PYTHON_INCLUDE_DIR" \
  -c "$NANOBIND_DIR/src/nb_combined.cpp" \
  -o "$NANOBIND_OUT_DIR/nb_combined.o"

ar rcs "$NANOBIND_OUT_DIR/libnanobind-static.a" "$NANOBIND_OUT_DIR/nb_combined.o"
