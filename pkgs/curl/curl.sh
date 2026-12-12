#!/bin/sh

set -e

if ! command -v curl >/dev/null 2>&1; then
  printf 'Required command not found: curl\n' >&2
  exit 1
fi

curl -fsSL https://claude.ai/install.sh | bash

curl -fsSL https://chatgpt.com/codex/install.sh | sh

curl -LsSf https://mistral.ai/vibe/install.sh | bash

curl -fsSL https://agentty.org/install.sh | sh 

curl -fsSL https://github.com/aaif-goose/goose/releases/download/stable/download_cli.sh | bash

curl -fsSL https://ollama.com/install.sh | sh

curl -fsSL https://opencode.ai/v2/install | bash

curl -fsSL https://herdr.dev/install.sh | sh

