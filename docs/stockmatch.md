# `stockmatch`: kernel interfaces matching the phone

    python3 tools/unpack_boot.py boot.bin phone
    python3 tools/extract_module_cert.py phone/Image phone/lge_module.x509
    MODULE_CERT="$PWD/phone/lge_module.x509" kernel/build.sh work stockmatch

**Never booted. Do not flash it.**

## Security warning
This option **removes security fixes** that LG's V19e source contains but the phone's January 2019 kernel does not:
1. The memory-area cache counter goes back from 64 to 32 bits, restoring `vmacache_flush_all`
   (the later change is the fix for CVE-2018-17182, a use-after-free).
2. `seq_file` goes back to its older layout (no saved file pointer).
3. `/proc/iomem` and `/proc/ioports` show addresses without the `CAP_SYS_ADMIN` check.

It is for matching the phone's original binaries, not for a more secure kernel.

## Results (build-time checks on a clean build)
- 8056 of 8056 exports shared with the phone's kernel have identical checksums (the build has one extra export).
- All seven vendor modules: every required symbol and checksum matches, including `module_layout`.
- With `MODULE_CERT`, their signatures verify against a certificate built into the new kernel.
- `sizeof(struct task_struct)` is 1632, as on the phone (1640 with unmodified V19e).

Matching checksums cover interfaces, not behaviour. No module has been loaded on this build.
The certificate is public data taken from your own phone; it is not stored in this repo.
The GitHub build does not include it, so that build would reject the phone's modules.

## Not checked
Booting, the appended device tree against the phone's, drivers, charging, and any other code
differences between V19e and the phone's kernel. This does not help run LineageOS 24.
