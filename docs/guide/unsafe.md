# Unsafe: Raw Doors and the Capability

`std.Unsafe` is the capability that marks everything Blood cannot verify: raw C pointers, machine
syscalls, unchecked buffer doors. Ownership, effects and bounds are checked until the door; past
it, the same rules as C apply - a bad address, a wrong type or a race is undefined behaviour, and
the kernel is trusted. The capability never switches the checker off inside the same module: it
moves one obligation across the door, and the code before and after stays ordinary Blood.

## Who holds it

- `std` and the compiler hold it; a local package declares `ffi: Ffi {}` in `package.bld` (with
  `symbols` only when it exports C names). External dependencies are refused, and every `Dep`
  leading to an `ffi` package needs `allow_ffi: true` (root: `Grant { via, source, allow_ffi: true }`).
- `main` or a test opens it: `provide { std.Unsafe } { .. }`; helpers declare `needs { std.Unsafe }`
  and hand it on. A pure package is refused the `needs` itself, so an integer can never mint a
  pointer outside a package that asked for the power.

```blood
fn put(fd: u64, c: std.ffi.CStr) needs { std.Unsafe, std.ffi.Sys } {
    let _ = std.ffi.Sys.syscall(1, fd, c.as_ptr(), c.len(), 0, 0, 0)
}
```

## What the door covers

- `std.ffi.Ptr<T>` / `MutPtr<T>`: `from_raw`, `read`, `write`, `add`, `byte_add`, `read_at`,
  `write_at` need `std.Unsafe`; `null`, `is_null`, `raw`, `as_const` don't. `read` traps on `NULL`
  before the load; every other bad address is C's undefined behaviour.
- The volatile doors on the same pointers: `read_volatile`, `write_volatile` and their `_at`
  forms move one exact-width register access across the door - the access the optimizer may
  not merge with a neighbour, drop as dead, or reorder past another volatile. `T` is the
  register's own width (`u8`, `u16`, `u32`, `u64`); volatile orders against volatile only and
  is neither atomic nor a fence. Device memory is read and written through these and never
  through a plain `read`/`write`.
- `std.ffi.CFn.from_raw`: a machine word is a callable pointer only on the holder's say-so.
- Union fields and `@repr(C)` `priv` writes need `std.Unsafe`.
- `std.ffi.Sys.syscall(nr, a1..a6) -> u64`: one raw machine call, Linux conventions on x86-64 and
  arm64; other targets report a gap. Validate every argument - the kernel is trusted after the door.
- `std.bytes.Bytes.unchecked_*` below: the bounds check moved to the caller.

## How this differs from C

C grants raw access to everyone and checks nothing. Blood checks ownership, effects and bounds
right up to the door, and the door hands out one narrow power: addresses C already vouched for,
kernel calls whose numbers the caller states, buffer reads the caller pre-checked. Inside the
door nothing re-checks; around it everything does. An `Unsafe` caller that lies about an index
still writes only the buffer it named - the shape of the lie is known, unlike C's.

## `Bytes` unchecked doors

For hot loops that check a range once and index without per-byte branches afterwards:

- `unchecked_byte(i) -> u8`, `unchecked_set(i, v)`: byte `i` with no bounds check; the caller
  guarantees `i < b.view_of().len()`. `unchecked_set` writes storage, `len` does not move.
- `unchecked_view_range(from, to) -> [u8]`: the bytes `from..to` unchecked; `to - from` may span
  spare capacity past `len`, whose bytes are whatever was last written there. Hold `b` while the
  view lives.
- `unchecked_str() -> str`: the filled bytes as `str` with no UTF-8 check; guarantee valid UTF-8,
  for example because [[std.bytes.validate_utf8]] accepted the same bytes earlier.

```blood
fn last_byte(b: std.bytes.Bytes) -> u8 needs { std.Unsafe } {
    b.unchecked_byte(b.len() - 1)
}
```

The checked forms (`byte`, `set`, `view_range`, `to_str`) stay the default: they trap instead of
lying, and the unchecked doors earn their keep only where a profiler shows the branches.
