# Adreno 722 browser runtime support

FroggerPro reports KGSL chip ID `0x43020100`. The published browser 1.5.4
Mesa 26.2.2 runtime rejects that ID before EGL can initialize.

Apply `mesa-26.2.2-a722-support.patch` to a fresh Mesa 26.2.2 source tree.
It backports this upstream change without modifying its GPU configuration:

- Commit: `803731f7ed4aa8e8265fe0aff08b85efb3f3c7e9`
- Author: Sahitya Kandru <kandru@qti.qualcomm.com>
- Title: `freedreno: Add chip support for a722`
- Source: <https://chromium.googlesource.com/external/gitlab.freedesktop.org/mesa/mesa/+/803731f7ed4aa8e8265fe0aff08b85efb3f3c7e9>

The change adds the exact and fuse-wildcard IDs, a single CCU and the upstream
tile geometry. The upstream commit describes this as basic support, using
A730 register settings as its initial baseline. Browser startup has been
confirmed on FroggerPro; this does not establish Vulkan conformance or
correctness for every workload.
Do not force an unrelated GPU ID or globally change the existing GPU entries.

Build only `src/freedreno/vulkan/libvulkan_freedreno.so`, using the existing
ARM64 musl sysroot. Mesa needs Meson, Mako, PyYAML, pkg-config and a native
glslangValidator >= 12.2. Use `source/build-turnip-a722.sh` with a Mesa cross
file, then strip the resulting library and replace only
`usr/lib/libvulkan_freedreno.so` in the verified public runtime before packing.
The worker, WebKit engine, EGL/Zink libraries and recovery are unchanged.

`source/check-turnip-devices.c` checks the generated device lookup on the
build host. Compile it with Mesa's `freedreno_dev_info.c`, generated common
headers, `UTIL_ARCH_LITTLE_ENDIAN=1`, `UTIL_ARCH_BIG_ENDIAN=0` and function/data
sections plus linker garbage collection. It checks exact/fused 722 IDs,
existing 730/740/830 IDs and rejection of an unknown chip.

The test package is based on the signed public browser 1.5.4 payload. Its
inventory comparison must show exactly one changed runtime member, the Turnip
library. Verify its dependency libraries and strong symbols against that
runtime, regenerate the payload hashes and sign the new manifest. Packaging
does not publish a store update.
