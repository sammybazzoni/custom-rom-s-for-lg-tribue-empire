#!/usr/bin/env bash
# Build LG's published LMX220PM (V19e) kernel source with the phone's own boot kernel settings.
# Usage: kernel/build.sh [work-dir] [los24|stockmatch]
#   stockmatch: restore older code so kernel interfaces match the phone's. REMOVES SECURITY FIXES; see docs/stockmatch.md.
#   MODULE_CERT=/path/cert.x509 (optional): also trust this module signing certificate (tools/extract_module_cert.py).
#   los24: experiment with 64-bit binder (protocol 8) and extra kernel options. Does NOT make LineageOS 24 work.
# Result: <work-dir>/out/arch/arm/boot/zImage-dtb
# TEST BUILD ONLY. It has never been booted; do not flash it. See docs/comparison.md.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
VARIANT=${2:-}
case "$VARIANT" in ""|los24|stockmatch) false;; esac && { echo "unknown variant: $VARIANT" >&2; exit 2; }
WORK=$(mkdir -p "${1:-work}" && cd "${1:-work}" && pwd)
REPO=https://github.com/sammybazzoni/custom-rom-s-for-lg-tribue-empire.git
SRC_COMMIT=a797528bbfd25501f13fdbfd9f1592491adab0af   # lg-source branch
SRC_SHA256=5298eacd660c4d993457240420260e1d7db6523e5c3ed5fc8786c08d3e770fe8

fetch() { # url commit dir
  [ -d "$3/.git" ] || { git init -q "$3"; git -C "$3" remote add origin "$1"; }
  git -C "$3" fetch -q --depth 1 origin "$2"
  git -C "$3" checkout -qf "$2"
}
fetch "$REPO" "$SRC_COMMIT" "$WORK/parts"
fetch https://github.com/LineageOS/android_prebuilts_gcc_linux-x86_arm_arm-linux-androideabi-4.9 111258a10e017f067b27e6cfcea7619d753f3309 "$WORK/gcc"

rm -rf "$WORK/src" "$WORK/out"
mkdir -p "$WORK/src" "$WORK/out"
cat "$WORK"/parts/LMX220PM_Android_Oreo_V19e.tar.gz.part00{1..9} > "$WORK/lg.tar.gz"
echo "$SRC_SHA256  $WORK/lg.tar.gz" | sha256sum -c -
tar -xzf "$WORK/lg.tar.gz" -C "$WORK/src" kernel-3.18
rm "$WORK/lg.tar.gz"
K="$WORK/src/kernel-3.18"
for p in "$HERE"/patches/*.patch; do patch -d "$K" -p1 --no-backup-if-mismatch < "$p"; done
if [ "$VARIANT" = los24 ]; then patch -d "$K" -p1 --no-backup-if-mismatch < "$HERE/los24/binder64.patch"; fi
if [ "$VARIANT" = stockmatch ]; then patch -d "$K" -p1 --no-backup-if-mismatch < "$HERE/stockmatch/phone-abi.patch"; fi
if [ -n "${MODULE_CERT:-}" ]; then cp "$MODULE_CERT" "$WORK/out/extra_module_cert.x509"; fi

cp "$HERE/mcv1s-boot.config" "$WORK/out/.config"
mk() {
  make -C "$K" O="$WORK/out" ARCH=arm CROSS_COMPILE="$WORK/gcc/bin/arm-linux-androidkernel-" \
    HOSTCFLAGS="-fcommon -O2" "$@"
}
if [ "$VARIANT" = los24 ]; then cat "$HERE/los24/config.fragment" >> "$WORK/out/.config"; fi
mk olddefconfig
if [ "$VARIANT" = los24 ]; then
  while read -r want; do
    grep -qxF "$want" "$WORK/out/.config" || { echo "option did not take effect: $want" >&2; exit 1; }
  done < "$HERE/los24/config.fragment"
  grep -qx '# CONFIG_ANDROID_BINDER_IPC_32BIT is not set' "$WORK/out/.config"
fi
mk -j"$(nproc)"
# Except in los24, the phone's settings must survive unchanged.
[ "$VARIANT" = los24 ] || diff <(grep '^CONFIG_' "$HERE/mcv1s-boot.config" | sort) <(grep '^CONFIG_' "$WORK/out/.config" | sort)
ls -l "$WORK/out/arch/arm/boot/zImage-dtb"
