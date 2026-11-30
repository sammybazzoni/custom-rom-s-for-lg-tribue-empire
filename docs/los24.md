# `los24` experiment (LG V19e source)

    kernel/build.sh work los24

**It compiles. It has never been booted. It does NOT run LineageOS 24. Do not flash it.**

## Changed
- 64-bit binder (protocol 8). LG's binder driver already had the code; the change is the default,
  plus three `(uintptr_t)` casts that 32-bit ARM needs in this mode (`kernel/los24/binder64.patch`).
- Options turned on: see `kernel/los24/config.fragment`.

Checked in the compiled kernel: `BINDER_VERSION` returns 8, `BINDER_WRITE_READ` is `0xc0306201`,
devices are `binder,hwbinder,vndbinder`. None of this has been tested running.

The phone's Android 8.1 vendor software uses 32-bit binder, so it is not expected to work with this kernel.
The vendor modules still do not match (189 of 350 checksums match, 161 differ).

## Still blocking LineageOS 24
- **eBPF.** `BPF_SYSCALL` is off. The source has only an early skeleton: no map types or program types
  in its public header, and `verifier.c` does not compile when enabled. There is no cgroup BPF.
  LineageOS 24 requires full eBPF backports.
- **System calls not wired up on ARM:** execveat, userfaultfd, membarrier, copy_file_range, statx,
  pidfd_open, pidfd_send_signal, clone3, close_range, faccessat2, rseq, io_uring_setup.
  (Presence on this list does not mean Android 17 needs every one.)
- **Not in the source:** PSI, binderfs, incremental FS, fs-verity.
- **Compiler:** LineageOS 24 requires kernels built without GCC. This build uses GCC 4.9; Clang is untried.
- **Android side:** there is no LineageOS 24 device tree for `mcv1s` here, and the vendor software is 8.1.

## References
- https://lineageos.org/Changelog-32/ (4.4 and 4.9 kernels are not accepted for 23.2/24.0)
- https://dev.to/gde/android-17-on-a-49-kernel-lineageos-240-on-the-pixel-3a-1mok (an unofficial port on 4.9
  that used an eBPF backport and changes to Android itself)
