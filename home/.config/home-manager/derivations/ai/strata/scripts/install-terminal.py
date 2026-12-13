import argparse
import importlib
import shutil
import sys
from pathlib import Path
from types import ModuleType


def load_packager(source: Path) -> ModuleType:
  sys.path.insert(0, str(source / "tools" / "packaging"))
  return importlib.import_module("package_terminal")


def copy_payload(packager: ModuleType, destination: Path) -> None:
  for item in packager.PAYLOAD:
    source = packager.source_of(item)
    target = destination / item
    target.parent.mkdir(parents=True, exist_ok=True)

    if source.is_dir():
      shutil.copytree(source, target, ignore=packager.ignore)
    else:
      shutil.copy2(source, target)


def copy_tools(packager: ModuleType, destination: Path) -> None:
  tools = destination / "tools"
  tools.mkdir(exist_ok=True)

  for name in packager.TOOLS_SUBSET:
    shutil.copy2(packager.ROOT / "tools" / name, tools / name)


def main() -> None:
  parser = argparse.ArgumentParser(description="Stage Strata's terminal sources.")
  parser.add_argument("destination", type=Path)
  parser.add_argument("--source", type=Path, default=Path.cwd())
  args = parser.parse_args()

  packager = load_packager(args.source.resolve())
  copy_payload(packager, args.destination)
  copy_tools(packager, args.destination)
  packager.add_installer(args.destination)


if __name__ == "__main__":
  main()
