# LG's boot kernel vs. our source build (LM-X220PM, mcv1s)

Phone kernel: unpacked from the phone's `boot` partition. It is LZ4 compressed, **not encrypted**.
Build: [TadiT7/android_kernel_lge_mt6750](https://github.com/TadiT7/android_kernel_lge_mt6750) at `816fd446`
(LG MT6750 source for a related phone), using the settings embedded in the phone's boot kernel.

**Status: it compiles. It has never been booted. It cannot replace LG's kernel.**

| | LG (phone) | Our build |
|---|---|---|
| Version | 3.18.79 (Jan 2019) | 3.18.35+ |
| Compiler | Linaro GCC 6.3.1 | Android GCC 4.9 |
| Image / zImage bytes | 21,917,696 / 9,046,144 | about 24.4 MB / 10.3 MB |
| Enabled options | 1407 | 1377 (1365 with identical values) |
| Function names (T/t symbols) | 47,974 | 50,703 (44,446 shared) |

Function counts are a rough guide: different compilers inline and rename functions differently.
Full lists: `functions-phone-only.txt`, `functions-build-only.txt`.

## Important gaps in the source
| Gap | Effect |
|---|---|
| Only the `binder` device; LG's has `binder,hwbinder,vndbinder` | The phone's Android 8.1 relies on hwbinder/vndbinder, so it would not run properly |
| Older binder driver (no `binder_alloc.c`) | Same area as above |
| Mali **r18p0** graphics driver missing (turned off) | No matching GPU driver for the phone's graphics libraries |
| Trustonic TEE 311c missing (turned off) | Features backed by the secure environment (such as keys/encryption) can be expected to fail |
| `hi846_lgit` camera sensor missing | That camera module has no driver |
| TD4100 CV1S and FT8006P screen drivers missing | Other hardware variants. This phone's log shows **TCL FT8006M**, which is included |
| No `CONFIG_VDSO`, no DTBO feature, MTK sensors-1.0 option absent | Differences in timing, device tree and sensor support; effects untested |

A file-name check also found no copy of: a GED graphics file, two lens drivers, an LG thermal file,
a MET and a performance-control file, a video layering file, and an audio "deep buffer" file.
Most other audio files are present under a different folder (`mt_soc_audio_6750`).

## Changes needed to compile
- `CONFIG_MODVERSIONS` off (the build crashed with a segmentation fault until it was off; likely the `genksyms` helper)
- GPU and Trustonic TEE off; missing screen/camera drivers removed from the lists
- `LGE_PM_CHARGE_SCENARIO_OTP`, `..._THERMAL` and `LGE_USE_PANEL_DUALIZATION` on (the source needs them)
- Firmware list fixed to include files only; three compiler warnings no longer treated as errors

The charging options mean the **charging code differs from LG's**. Treat charging behavior as untested and unsafe to rely on.

## What this means for LineageOS 24
This build does **not** update the kernel toward Android 17. Both kernels use 32-bit binder (protocol 7);
Android 17 needs protocol 8. Neither has the `bpf()` system call enabled, and 3.18 lacks most of the eBPF
features LineageOS 24 requires. This source is also *older* than what the phone already runs.
