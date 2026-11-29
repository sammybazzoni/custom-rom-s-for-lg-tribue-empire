# Custom ROM work for the LG Tribute Empire (LM-X220PM, `mcv1s`)

**There is no working ROM here yet.** This repo currently holds a kernel source experiment.

> **Do not flash the built kernel to `boot`.** It is untested and missing drivers; see [the comparison](docs/comparison.md).

## Build
On GitHub: **Actions → Build test kernel → Run workflow**.

On Linux (needs `git make gcc bc python3`):

    kernel/build.sh work

## Compare with your phone's kernel
Needs `lz4` and [vmlinux-to-elf](https://github.com/marin-m/vmlinux-to-elf). Keep your `boot.bin` out of the repo.

    python3 tools/unpack_boot.py boot.bin phone
    python3 tools/compare.py phone work/out report

## Contents
- `kernel/mcv1s-boot.config`: settings embedded in the phone's boot kernel
- `kernel/adjust.py`: the changes needed to build with the related source
- `docs/comparison.md`: results

Related recovery work (TWRP, LineageOS recovery): https://github.com/sammybazzoni/twrp-lg-tribute-empire
