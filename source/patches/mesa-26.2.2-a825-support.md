# Adreno 825 browser test runtime

The Onyx log reports KGSL chip ID `0x44030000`, rejected by browser 1.5.5.
This adds the matching Adreno 825 configuration to the same Mesa 26.2.2
runtime, retaining the upstream A722 backport.

Configuration source (pinned, community driver support):
https://github.com/whitebelyash/mesa-unified/blob/9c7e022677dfa3abb356c2b6732cbd2e25783d01/src/freedreno/common/freedreno_devices.py

Credit: whitebelyash for A825 support, DVD and whitebelyash for subsequent
A825 configuration corrections. Commit IDs are recorded in the patch.
The A825 entry uses four CCUs, two slices, 64x32 tile alignment, corrected
cache/buffer configuration and 64 KiB compute shared memory from that fork.

Adaptation: omit the fork-only `gmem_size` property. Mesa 26.2.2 already gets
physical GMEM size from the KGSL device-info ioctl; adding an unused property
would require unnecessary ABI and driver changes. No other GPU entry, global
rendering option or recovery source is changed.

Use `source/build-turnip-a825.sh SOURCE BUILD CROSS_FILE` on fresh Mesa
26.2.2 sources. It applies both the A825 patch and existing A722 backport,
then uses the established ARM64 musl Turnip build. See the A722 support notes
for required tools and host lookup test compilation.

Validation performed:
- ARM64 musl driver build succeeds.
- Host device lookup recognizes the exact logged chip/gpu pair and checks
  its configuration; unknown neighboring IDs remain rejected.
- All 77 pre-existing generated GPU records/configurations match 1.5.5.
- All runtime members except libvulkan_freedreno.so are unchanged.
- Dependency libraries and strong ELF symbols resolve within the runtime.
- Package hashes, XZ integrity and Ed25519 manifest signature are checked.

Browser startup was confirmed on Onyx with the 1.5.6 test package before
release. This does not establish Vulkan conformance or support for every
A825 workload.
