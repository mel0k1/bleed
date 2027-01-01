# binfmt

Pure-Blood readers and writers for native toolchain binary formats (`caps: []`, zero `unsafe`, zero `.copy()`). Every read is bounds-checked and malformed input returns a typed refusal or `None`.

## Files

- `elf64.bld` — ELF64 and `ar` archives
- `macho64.bld`, `codesign.bld` — Mach-O 64 and ad-hoc code signatures
- `pe.bld` — PE32 / PE32+
- `dwarf_line.bld` — DWARF line tables
- `symbols.bld` — symbol tables, build IDs, offset-to-vaddr, and line lookup
- `x86_isa_scan.bld` — x86-64 instruction scanning
- `endian.bld`, `patch.bld` — endian helpers and binary patching

## Tests

```sh
blood check pkg/binfmt/
blood test pkg/binfmt/
```
