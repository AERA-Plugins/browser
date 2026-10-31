#!/bin/bash
set -euo pipefail

# Use a fresh Mesa 26.2.2 source tree and an ARM64 musl Meson cross file.
# MESON and NINJA can point at tools installed in a separate build environment.
mesa_source=$(realpath -- "${1:?Pass a fresh Mesa 26.2.2 source directory}")
mesa_build=$(realpath -m -- "${2:?Pass the Mesa output directory}")
cross_file=$(realpath -- "${3:?Pass an ARM64 musl Meson cross file}")
browser_source=$(cd -- "$(dirname -- "$0")" && pwd)
test "$(cat "$mesa_source/VERSION")" = 26.2.2
if ! grep -q 'GPUId(chip_id=0x43020100,' \
    "$mesa_source/src/freedreno/common/freedreno_devices.py"; then
    patch --dry-run -d "$mesa_source" -p1 \
        -i "$browser_source/patches/mesa-26.2.2-a722-support.patch"
    patch -d "$mesa_source" -p1 \
        -i "$browser_source/patches/mesa-26.2.2-a722-support.patch"
fi

"${MESON:-meson}" setup "$mesa_build" "$mesa_source" \
    --cross-file "$cross_file" \
    -Dvulkan-drivers=freedreno -Dfreedreno-kmds=msm,kgsl \
    -Dgallium-drivers= -Dplatforms= -Dglx=disabled -Degl=disabled \
    -Dgbm=disabled -Dgles1=disabled -Dgles2=disabled -Dopengl=false \
    -Dllvm=disabled -Dvideo-codecs= -Dbuild-tests=false
"${NINJA:-ninja}" -C "$mesa_build" -j"${AERA_BROWSER_JOBS:-8}" \
    src/freedreno/vulkan/libvulkan_freedreno.so
