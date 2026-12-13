set -euo pipefail

components="$out/libexec/strata/components"

install -Dm755 -t "$components/engine/nix" strata vision/bin/strata-vision
install -Dm755 -t "$components/shapes/q4_lite/engine/nix" qwen4/strata q4lite/strata-q4-lite vision/bin/strata-vision
install -Dm755 -t "$components/shapes/hy4/engine/nix" strata-hy4
install -Dm755 -t "$components/shapes/inkling2/engine/nix" src/inkling2/strata-inkling
install -Dm755 -t "$components/shapes/ling32/engine/nix" ling32/strata-ling32
