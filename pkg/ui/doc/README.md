# ui.doc

Pure, zero-FFI committed UTF-8 document shared by independent editor sessions (`namespace ui.doc`; `caps: []`). Marked text, fonts, hit testing, and OS editing policies live outside this package.

## Key files

- `package.bld` — package manifest
- `contract.bld` — public `Document`, `EditorSession`, `Selection`, `ByteSpan`, `Edge`, `Edit`, `EditDelta`, `HistoryLimit`, and `remap_span` API
- `doc.bld` — committed splice storage and undo/redo replay internals
- `limit.bld` - grapheme-safe `LengthLimit` and `LengthLimit.Unit` helpers
- `doc_tests.bld`, `limit_tests.bld` - unit and property tests

## Check & test

```sh
blood check pkg/ui/doc/
blood test pkg/ui/doc/
```
