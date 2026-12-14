import json
import os
import sys
from pathlib import Path


def config_directory(variable, default):
  return Path(os.environ.get(variable) or Path.home() / default) / "strata"


def read_json(path):
  return json.loads(path.read_text(encoding="utf-8"))


def validate_local_config(settings):
  if not isinstance(settings, dict) or not {"host", "port", "max_context"}.issubset(settings):
    raise ValueError("local-config.json must define host, port and max_context")

  host, port, context = settings["host"], settings["port"], settings["max_context"]

  if not isinstance(host, str) or not host or any(char.isspace() for char in host):
    raise ValueError("host must be a nonempty address without whitespace")

  if type(port) is not int or not 1 <= port <= 65535:
    raise ValueError("port must be an integer from 1 to 65535")

  if type(context) is not int or context < 1:
    raise ValueError("max_context must be a positive integer")


def set_context(arguments, context):
  if not isinstance(arguments, list) or not all(isinstance(arg, str) for arg in arguments):
    raise ValueError("model arguments must be an array of strings")

  result = []
  index = 0

  while index < len(arguments):
    arg = arguments[index]

    if arg == "--max-context":
      if index + 1 < len(arguments) and not arguments[index + 1].startswith("--"):
        index += 1
    elif not arg.startswith("--max-context="):
      result.append(arg)

    index += 1

  return result + ["--max-context", str(context)]


def apply_context(config, context):
  if not isinstance(config, dict):
    raise ValueError("server.json must contain a model run config")

  if any(not isinstance(config.get(key), str) or not config[key] for key in ("exe", "tokenizer")):
    raise ValueError("no model is configured; run strata_download first")

  config["args"] = set_context(config.get("args"), context)

  for key in ("args_written", "user_args"):
    if config.get(key) is not None:
      config[key] = set_context(config[key], context)

  return config


def write_json(destination, config):
  destination.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
  destination.write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")


def main():
  config_dir = config_directory("XDG_CONFIG_HOME", ".config")
  state_dir = config_directory("XDG_STATE_HOME", ".local/state")

  settings = read_json(config_dir / "local-config.json")
  validate_local_config(settings)

  config = apply_context(read_json(config_dir / "server.json"), settings["max_context"])
  write_json(state_dir / "server-effective.json", config)

  print(settings["host"])
  print(settings["port"])


if __name__ == "__main__":
  try:
    main()
  except (OSError, ValueError) as error:
    print(f"strata-server: {error}", file=sys.stderr)
    sys.exit(1)
