import argparse
import json
import os
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class Layout:
  config: Path
  data: Path
  install: Path
  models: Path
  state: Path
  cache: Path

  @classmethod
  def from_environment(cls) -> "Layout":
    home = Path.home()
    data = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share") / "strata"

    return cls(
      config=Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config") / "strata",
      data=data,
      install=Path(os.environ.get("STRATA_INSTALL_DIR") or data / "install"),
      models=data / "models",
      state=Path(os.environ.get("XDG_STATE_HOME") or home / ".local/state") / "strata",
      cache=Path(os.environ.get("XDG_CACHE_HOME") or home / ".cache") / "strata",
    )


def initialize(layout: Layout, template: Path) -> None:
  for directory in (
    layout.config,
    layout.data,
    layout.install,
    layout.models,
    layout.state,
    layout.cache,
  ):
    directory.mkdir(parents=True, exist_ok=True, mode=0o700)

  destination = layout.config / "server.json"

  try:
    descriptor = os.open(destination, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
  except FileExistsError:
    return

  with os.fdopen(descriptor, "w", encoding="utf-8") as output:
    output.write(template.read_text(encoding="utf-8"))


def read_model_config(path: Path) -> dict:
  config = json.loads(path.read_text(encoding="utf-8"))

  if not isinstance(config, dict):
    raise ValueError(f"{path}: expected a model run config object")

  if any(not isinstance(config.get(key), str) or not config[key] for key in ("exe", "tokenizer")):
    raise ValueError(f"{path}: no model is configured; run strata_download first")

  arguments = config.get("args")

  if not isinstance(arguments, list) or not all(isinstance(arg, str) for arg in arguments):
    raise ValueError(f"{path}: expected an args array of strings")

  return config


def latest_model_config(directory: Path) -> Path:
  candidates = [
    path
    for path in directory.glob("strata-*.json")
    if path.is_file() and not path.name.endswith(".shared-settings.json")
  ]

  if not candidates:
    raise ValueError(f"No model run config found in {directory}; run strata_download first")

  return max(candidates, key=lambda path: (path.stat().st_mtime_ns, path.name))


def select_model_config(layout: Layout, source: Path) -> None:
  source = source.expanduser().resolve(strict=True)
  destination = layout.config / "server.json"

  if source == destination:
    raise ValueError("Select the original model run config, not server.json")

  read_model_config(source)

  with tempfile.TemporaryDirectory(prefix=".select-", dir=layout.config) as temporary:
    link = Path(temporary) / "server.json"
    link.symlink_to(source)
    link.replace(destination)

  print(f"Server config: {destination} -> {source}")


def check(layout: Layout) -> int:
  config = layout.config / "server.json"
  read_model_config(config)
  executable = os.environ.get("STRATA_EXECUTABLE", "strata")

  for arguments in (
    ("components", "engine", "--full"),
    ("doctor", "--profile", str(config), "--live"),
    ("serve", "--config", str(config), "--host", "127.0.0.1", "--port", "8085", "--plan"),
  ):
    result = subprocess.run([executable, *arguments], check=False)

    if result.returncode:
      return result.returncode

  return 0


def main() -> int:
  parser = argparse.ArgumentParser(description="Prepare Strata's user directories and server config.")
  commands = parser.add_subparsers(dest="command", required=True)

  init = commands.add_parser("init")
  init.add_argument("config", type=Path, nargs="?")

  select = commands.add_parser("select")
  select.add_argument("config", type=Path, nargs="?")

  path = commands.add_parser("path")
  path.add_argument("name", choices=("data", "install", "models"))
  commands.add_parser("check")
  args = parser.parse_args()

  layout = Layout.from_environment()
  template = Path(__file__).resolve().parents[1] / "configs" / "server.json"

  try:
    if args.command == "path":
      print(getattr(layout, args.name))
    elif args.command == "init":
      initialize(layout, template)

      if args.config is not None:
        select_model_config(layout, args.config)
      else:
        print(f"Strata directories and config are ready: {layout.config}")
    elif args.command == "select":
      source = args.config if args.config is not None else latest_model_config(layout.install)
      select_model_config(layout, source)
    else:
      return check(layout)
  except (OSError, ValueError) as error:
    print(f"strata-config: {error}", file=sys.stderr)
    return 1

  return 0


if __name__ == "__main__":
  raise SystemExit(main())
