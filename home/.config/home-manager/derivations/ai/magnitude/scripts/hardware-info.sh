#!/bin/sh

set -eu

driver_version=

if command -v nvidia-smi >/dev/null 2>&1; then
  gpu_info=$(nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader,nounits 2>/dev/null || :)
  driver_version=$(printf '%s\n' "$gpu_info" | awk -F ', *' 'NR == 1 {print $2}')

  if [ -n "$gpu_info" ]; then
    printf 'GPU (name, driver, MiB): %s\n' "$gpu_info" >&2
  fi
fi

driver_paths=${LD_LIBRARY_PATH:-}
MAGNITUDE_CUDA_DRIVER_LIBRARY_PATH=
original_ifs=$IFS
IFS=:
set -f

for directory in $driver_paths; do
  if [ -f "$directory/libcuda.so.1" ] && \
    { [ -z "$driver_version" ] || [ -f "$directory/libcuda.so.$driver_version" ]; }; then
    MAGNITUDE_CUDA_DRIVER_LIBRARY_PATH=$directory
    break
  fi
done

IFS=$original_ifs
set +f

export MAGNITUDE_CUDA_DRIVER_LIBRARY_PATH
