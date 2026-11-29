# 64-bit binder experiment

**Status: compiles and links. Never booted or run. Do not flash it.**

## What changed (`kernel/patches/0001-binder-64bit.patch`)
- Binder driver files replaced with those from Android common kernel `deprecated/android-3.18`
  (commit `839523fc`, via https://github.com/aosp-mirror/kernel_common), which add `binder_alloc.c`.
- `CONFIG_ANDROID_BINDER_IPC_32BIT` now defaults off (it is a hidden option, so a `.config` edit cannot change it).
- `CONFIG_ANDROID_BINDER_DEVICES` added: `binder,hwbinder,vndbinder`.
- `mmput_async()` added to `kernel/fork.c` for the new driver, with one new field in `mm_struct`.

## Checked in the compiled kernel
- `binder_ioctl` returns protocol **8** for `BINDER_VERSION`.
- It handles `BINDER_WRITE_READ` as `0xc0306201` (48 bytes, 64-bit layout).
- The `binder,hwbinder,vndbinder` device list is built in.

These are build-time checks. They say nothing about whether binder works when running.

## Not solved
- The phone's Android 8.1 software, including LG's hardware software, was built for **32-bit** binder.
  It is not expected to work with this kernel.
- Everything else in [comparison.md](comparison.md) still applies: missing GPU and TEE drivers and
  other files, and different charging code.
- No full eBPF, so this does not make LineageOS 24 work.
