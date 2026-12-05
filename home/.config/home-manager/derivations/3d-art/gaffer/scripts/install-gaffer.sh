set -euo pipefail

mkdir -p "$out/bin" "$out/share/icons/hicolor/96x96/apps" "$out/opt/gaffer/qt" "$out/opt/gaffer/fonts"

ln -sf "$PYTHON_ENV/bin/python3" "$out/opt/gaffer/bin/python"

ln -sf "$QT_PLUGINS_DIR" "$out/opt/gaffer/qt/plugins"

ln -sf "$JEMALLOC_LIB" "$out/opt/gaffer/lib/libjemalloc.so"

for libFile in "$CORTEX_DIR"/lib/*; do
  ln -sf "$libFile" "$out/opt/gaffer/lib/$(basename "$libFile")"
done

for libFile in "$IMATH_PY_DIR"/lib/libPyImath*.so*; do
  ln -sf "$libFile" "$out/opt/gaffer/lib/$(basename "$libFile")"
done

for pyDir in "$CORTEX_PY_DIR" "$IMATH_PY_SITE_DIR" "$OPENVDB_PY_DIR" "$OCIO_PY_DIR"; do
  for pyItem in "$pyDir"/*; do
    ln -sf "$pyItem" "$out/opt/gaffer/python/$(basename "$pyItem")"
  done
done

for dirName in glsl fonts resources; do
  if [ -d "$CORTEX_DIR/$dirName" ]; then
    mkdir -p "$out/opt/gaffer/$dirName"
    cp -rs "$CORTEX_DIR/$dirName/." "$out/opt/gaffer/$dirName/"
  fi
done

for fontFile in "$VERA_FONTS_DIR"/*.ttf; do
  ln -sf "$fontFile" "$out/opt/gaffer/fonts/$(basename "$fontFile")"
done

ln -s "$out/opt/gaffer/bin/gaffer" "$out/bin/gaffer"

cp "$out/opt/gaffer/graphics/GafferLogoMini.png" "$out/share/icons/hicolor/96x96/apps/gaffer.png"
