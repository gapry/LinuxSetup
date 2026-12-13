import argparse
import hashlib
import json
from pathlib import Path


COMPONENTS = (
  ("", "strata-engine", "strata"),
  ("q4_lite", "strata-q4-lite", "strata"),
  ("hy4", "strata-hy4", "strata-hy4"),
  ("inkling2", "strata-inkling", "strata-inkling"),
  ("ling32", "strata-ling32", "strata-ling32"),
)


def describe_file(path: Path) -> dict:
  with path.open("rb") as binary:
    digest = hashlib.file_digest(binary, "sha256").hexdigest()

  return {
    "path": path.name,
    "sha256": digest,
    "bytes": path.stat().st_size,
  }


def write_manifest(
  folder: Path,
  shape: str,
  name: str,
  entrypoint: str,
  version: str,
  capability: str,
  min_driver: str,
) -> None:
  manifest_path = folder / "engine-component.json"
  files = [
    describe_file(path)
    for path in sorted(folder.iterdir())
    if path != manifest_path
  ]

  manifest = {
    "schema_version": 2,
    "id": name,
    "shape": shape,
    "version": version,
    "build_id": f"nix-{version}",
    "platform": "linux-x86_64",
    "backend": "cuda",
    "entrypoint": entrypoint,
    "archs": [f"sm_{capability}"],
    "min_driver": {"nvidia": min_driver},
    "files": files,
  }

  manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


def main() -> None:
  parser = argparse.ArgumentParser(description="Describe the fixed-up Strata engines.")
  parser.add_argument("components", type=Path)
  parser.add_argument("version")
  parser.add_argument("capability")
  parser.add_argument("min_driver")
  args = parser.parse_args()

  for shape, name, entrypoint in COMPONENTS:
    root = args.components / "shapes" / shape if shape else args.components
    write_manifest(
      root / "engine" / "nix",
      shape,
      name,
      entrypoint,
      args.version,
      args.capability,
      args.min_driver,
    )


if __name__ == "__main__":
  main()
