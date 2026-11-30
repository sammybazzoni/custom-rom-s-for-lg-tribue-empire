# Custom ROM work for the LG Tribute Empire (LM-X220PM, `mcv1s`)

**There is no working ROM here yet.** This repo holds kernel work.

> **Do not flash the built kernel to `boot`.** It has never been booted. See [the comparison](docs/comparison.md).

## Build
On GitHub: **Actions → Build test kernel → Run workflow**.

On Linux (needs `git make patch gcc bc python3` and openssl for module signing):

    kernel/build.sh work

Experiment with 64-bit binder (see [docs/los24.md](docs/los24.md); it does not run LineageOS 24):

    kernel/build.sh work los24

Match the phone's kernel interfaces (**removes security fixes**, see [docs/stockmatch.md](docs/stockmatch.md)):

    kernel/build.sh work stockmatch

The script rebuilds from LG's V19e source on the `lg-source` branch. Keep that branch.

## Compare with your phone's kernel
Needs `lz4` and [vmlinux-to-elf](https://github.com/marin-m/vmlinux-to-elf). Keep your `boot.bin` out of the repo.

    python3 tools/unpack_boot.py boot.bin phone
    python3 tools/compare.py phone work/out report

## Contents
- `kernel/mcv1s-boot.config`: settings embedded in the phone's boot kernel
- `kernel/patches/`: changes to LG's source
- `docs/comparison.md`: results

Related recovery work (TWRP, LineageOS recovery): https://github.com/sammybazzoni/twrp-lg-tribute-empire
