#!/bin/sh

set -e

if [ "$#" -ne 1 ] || ! [ "$1" -gt 0 ] 2>/dev/null; then
  printf 'Usage: sh fetch-model.sh <positive count>\n' >&2
  exit 1
fi

recommendations=$(magnitude models recommend --limit "$1" --json)

printf '%s\n' "$recommendations" | jq -er --argjson count "$1" '
  if .initializing then
    error("Recommendations are still being assessed")
  elif (.models | length) < $count then
    error("Fewer than the requested recommendations are available")
  else
    .models[:$count][].model.modelId
  end
'
