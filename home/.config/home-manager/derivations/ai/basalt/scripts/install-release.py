import argparse
import importlib
import shutil
import sys
from pathlib import Path
from types import ModuleType


def load_packager(source: Path) -> ModuleType:
  sys.path.insert(0, str(source / "tools"))
  return importlib.import_module("package_release")


def main() -> None:
  parser = argparse.ArgumentParser(description="Stage Basalt's release tree.")
  parser.add_argument("destination", type=Path)
  parser.add_argument("--source", type=Path, default=Path.cwd())
  args = parser.parse_args()

  source = args.source.resolve()
  packager = load_packager(source)

  for path, relative, executable in packager.members(source, False):
    target = args.destination / relative
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(path, target)
    target.chmod(0o755 if executable else 0o644)


if __name__ == "__main__":
  main()
