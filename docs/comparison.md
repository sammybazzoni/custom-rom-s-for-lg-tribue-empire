# LG's boot kernel vs. our build of LG's source (LM-X220PM, mcv1s)

Source: LG's open source package `LMX220PM_Android_Oreo_V19e.tar.gz` (parts on the `lg-source` branch).
Settings: those embedded in the phone's boot kernel, unchanged.

**Status: it builds. It has never been booted. Do not flash it.**

| | Phone | Our build |
|---|---|---|
| Version | 3.18.79 (built Jan 10, 2019) | 3.18.79 |
| Compiler | Linaro GCC 6.3.1 | Android GCC 4.9 (LG's compiler was not used) |
| Uncompressed Image bytes | 21,917,696 | 21,922,928 |
| Enabled options | 1407 | 1407, all identical |
| Function names (T/t symbols) | 47,974 | 49,947 (46,909 shared) |

The function name differences have not been split into compiler effects and real code differences.
GPU, Trustonic TEE, MODVERSIONS and module signing are all on.

## One fix
`patches/0001-dw8767-fix-build.patch`: the backlight driver used `pwm_en` outside the option that declares it.
The phone's compiled `dw8767_set_led_mode` does not use it either.

## The phone's seven vendor modules
- All 349 kernel symbols they need exist in our build.
- Of 350 checksums (including `module_layout`), **189 match and 161 differ**. As built, they should not load.
- On the phone's own kernel the required checksums all match.
- The cause of the differences is not known yet.
- Across 8056 exports present in both kernels, 2992 checksums are identical.

## LineageOS 24
This build uses 32-bit binder and has no `bpf()` system call. It does not run LineageOS 24.
