# terminal

Terminal cell model, diff frame encoder, streaming input decoder, and synchronous host layer (`namespace terminal`; depends on `ansi` and `ui.tokens`). On macOS and Linux, host wait/wake/winsize live in `std/rt/term_exit/host.bld` and abnormal-exit cleanup lives in `std/rt/term_exit/` (zero POSIX C); on Windows, `win_console.bld` calls `kernel32` directly and pairs with `std/rt/term_exit/win_exit.bld` for abnormal-exit cleanup (zero Windows C).

## Key files

- `cell.bld`, `grid.bld`, `draw.bld`, `subcell.bld` — packed two-lane 16-byte cell grid, scissor-clipped drawing, and sub-cell glyphs
- `encode.bld`, `scroll.bld`, `screen.bld` — damaged-row diff encoder, scroll-band detection, and persistent `Screen`
- `color_caps.bld`, `sanitize.bld` — capability probing/fallback, root ground and palette policy, and escape-sequence sanitizer
- `input.bld`, `input/` (`escape.bld`, `replies.bld`, `stream.bld`) — streaming input decoder for Kitty keyboard, CSI/SS3, mouse, bracketed paste, and replies
- `host.bld`, `wake.bld`, `win_console.bld` — synchronous `Host` wait/present edge, cross-thread wake pipe, and Win32 Console backend
- [`AGENTS.md`](AGENTS.md) — package working notes and host-mode invariants
- `*_tests.bld` — unit and conformance tests

## Check & test

```sh
blood check pkg/terminal/
blood test pkg/terminal/
```
