#!/bin/bash
set -euo pipefail
mesa_source=$(realpath -- "${1:?Pass a fresh Mesa 26.2.2 source directory}")
browser_source=$(cd -- "$(dirname -- "$0")" && pwd)
test "$(cat "$mesa_source/VERSION")" = 26.2.2
if ! grep -q 'GPUId(chip_id=0x44030000,' "$mesa_source/src/freedreno/common/freedreno_devices.py"; then
    patch --dry-run -d "$mesa_source" -p1 -i "$browser_source/patches/mesa-26.2.2-a825-support.patch"
    patch -d "$mesa_source" -p1 -i "$browser_source/patches/mesa-26.2.2-a825-support.patch"
fi
# Retain the upstream A722 backport and the existing musl build configuration.
exec "$browser_source/build-turnip-a722.sh" "$@"
