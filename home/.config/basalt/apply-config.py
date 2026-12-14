import json
import os
import sys
from pathlib import Path


def read_json(path):
  return json.loads(path.read_text(encoding="utf-8"))


def apply_settings(config, settings):
  if not isinstance(config, dict) or not isinstance(settings, dict):
    raise ValueError("Basalt configuration must be a JSON object")

  for section in ("server", "engine"):
    if section in settings:
      if not isinstance(settings[section], dict) or not isinstance(config.get(section, {}), dict):
        raise ValueError(f"{section} must be a JSON object")

      config.setdefault(section, {}).update(settings[section])

  return config


def main():
  config_home = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
  config_dir = config_home / "basalt"
  config_path = config_dir / "basalt_config.json"

  settings = read_json(config_dir / "local-config.json")
  config = apply_settings(read_json(config_path), settings)
  config_path.write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
  try:
    main()
  except (OSError, ValueError) as error:
    print(f"basalt-server: {error}", file=sys.stderr)
    sys.exit(1)
