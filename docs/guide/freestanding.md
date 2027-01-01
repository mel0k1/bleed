# Freestanding: Programs Without a Host OS

`--target freestanding-x64` (`x86_64-unknown-none`) and `freestanding-arm64`
(`aarch64-unknown-none`) build static executables with no libc, no crt and no host runtime:
the compiler emits its own `_start`, links straight through `ld.lld`, and the runtime
allocator owns its memory. Boot loaders, UEFI helpers and bare-metal kernels are the point.

## Building and linking

```sh
blood build --target freestanding-x64 . -o app
```

The result is a static ELF with `_start` as the entry. The link bypasses the clang driver:
for `*-unknown-none` triples clang delegates to `gcc`, which does not understand `--ld-path`,
so the linker recipe runs `ld.lld -e _start objects -o app` directly - no CRT objects, no
library tail. `--emit ir` works on both freestanding targets and is host-free, which makes
the arm64 output checkable wherever a stock clang is installed.

What the binary gets:

- `_start` is a naked function with hand-written asm: it calls `main(0, null, null)` on the
  stack the kernel or loader handed over and leaves through an inline `syscall`/`svc`. A
  plain LLVM prologue assumed the ABI's `rsp % 16 == 8` entry state and broke on a kernel
  that hands over an aligned stack, hence naked.
- The runtime unit is the wasm freestanding runtime on native: the boundary-tag allocator,
  traps through `@__blood_last_trap`. Pages come from one `mmap` reservation the runtime
  makes with an inline syscall, placed under 4 GiB where the allocator's 32-bit address
  fields fit.
- TLS is off: the runtime is single-threaded, and thread-local cells degrade to plain
  globals.
- `@target(os: ...)` masks still cut `std/os` and `std/sys`. Bare metal shares the Linux ABI
  tag (the five-variant `Os` enum does not lower yet), so a stray libc-shaped call that
  survives the masks resolves against the runtime's own freestanding doors instead of
  failing to link.

## The doors stay doors

Freestanding does not weaken the checker. Raw pointers (`std.ffi.Ptr`/`MutPtr`), machine
syscalls (`std.ffi.Sys`) and the unchecked byte doors all sit behind `std.Unsafe` exactly as
in [unsafe.md](unsafe.md); ownership, effects and bounds are checked up to each door. A
package must declare `ffi` in its manifest to hold the capability at all.

```blood
fn paint(fb_base: u64) needs { std.Unsafe } {
    let fb = std.ffi.MutPtr<u8>.from_raw(fb_base)
    fb.write_at(0, 0x48u8)
}
```

## Booting the result

`examples/freestanding/mb-hello` is the end-to-end proof: `run.sh` builds the kernel with
bleed, wraps the ELF64 image in a multiboot1 ELF32 stub (trampoline to long mode, identity
pages, the kernel copied out of an incbin blob), boots it under QEMU through SeaBIOS and
reads the screen back over the GDB stub. The kernel paints text into a framebuffer in its
own bss and returns; the stub blits that buffer into VGA memory. Until a kernel has a real
video driver, this split is the expected shape: a relocated Blood function writes plain RAM,
the boot stub owns the display.

## Limits

- Single-threaded: no `pkg/concurrency` on bare metal, no TLS.
- Interrupts, timers and device I/O beyond raw `syscall` or MMIO behind `MutPtr` are the
  kernel author's job; the runtime stops at memory and traps.
- arm64 freestanding is IR-verified (clang accepts the objects) but has no QEMU boot proof
  yet; x64 runs natively and under QEMU.
