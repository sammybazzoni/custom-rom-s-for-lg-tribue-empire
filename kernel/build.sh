#!/usr/bin/env bash
# Build the closest public LG MT6750 kernel source with the Tribute Empire's boot kernel settings.
# Usage: kernel/build.sh [work-dir] [binder64]
#   binder64: experimental newer binder driver, protocol 8, with hwbinder and vndbinder
# Result: <work-dir>/out/arch/arm/boot/zImage
# TEST BUILD ONLY. Not a replacement for LG's kernel; see docs/comparison.md.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
VARIANT=${2:-}
[ -z "$VARIANT" ] || [ "$VARIANT" = binder64 ] || { echo "unknown variant: $VARIANT" >&2; exit 2; }
WORK=$(mkdir -p "${1:-work}" && cd "${1:-work}" && pwd)

fetch() { # url commit dir
  [ -d "$3/.git" ] || { git init -q "$3"; git -C "$3" remote add origin "$1"; }
  git -C "$3" fetch -q --depth 1 origin "$2"
  git -C "$3" checkout -qf "$2"
}
fetch https://github.com/TadiT7/android_kernel_lge_mt6750 816fd44676e4683c1c50a1bc15becf6fa78268d9 "$WORK/src"
fetch https://github.com/LineageOS/android_prebuilts_gcc_linux-x86_arm_arm-linux-androideabi-4.9 111258a10e017f067b27e6cfcea7619d753f3309 "$WORK/gcc"
git -C "$WORK/src" clean -qfd -- drivers include kernel   # drop files added by an earlier patch run
if [ "$VARIANT" = binder64 ]; then
  git -C "$WORK/src" apply "$HERE/patches/0001-binder-64bit.patch"
fi

# The touch firmware list picks up folders as if they were files; list files only.
sed -i "s|^lge_touch_firmware := .*|lge_touch_firmware := \$(subst \$(srctree)/firmware/,,\$(shell find \$(srctree)/firmware/\$(fwpath) -type f -name '*.img' -o -type f -name '*.bin'))|" "$WORK/src/firmware/Makefile"

mkdir -p "$WORK/out"
python3 -I "$HERE/adjust.py" "$HERE/mcv1s-boot.config" "$WORK/src" "$WORK/out/.config"

mk() {
  make -C "$WORK/src" O="$WORK/out" ARCH=arm CROSS_COMPILE="$WORK/gcc/bin/arm-linux-androidkernel-" \
    HOSTCFLAGS="-fcommon -O2" \
    KCFLAGS="-Wno-error=array-bounds -Wno-error=unused-function -Wno-error=unused-variable" "$@"
}
mk olddefconfig
mk -j"$(nproc)" zImage
if [ "$VARIANT" = binder64 ]; then
  grep -qx '# CONFIG_ANDROID_BINDER_IPC_32BIT is not set' "$WORK/out/.config"
  grep -qx 'CONFIG_ANDROID_BINDER_DEVICES="binder,hwbinder,vndbinder"' "$WORK/out/.config"
fi
ls -l "$WORK/out/arch/arm/boot/zImage"
