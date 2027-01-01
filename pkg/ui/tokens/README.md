# ui.tokens

Zero-C, zero-FFI shared UI tokens, key vocabulary, cell-lane layout constants, whole-cell `Area`, and grapheme-aware text wrapping/truncation (`namespace ui.tokens`; `caps: []`). Shared across `pkg/ui`, `pkg/terminal`, and `pkg/tui`.

## Key files

- `package.bld` — package manifest
- `keys.bld` - shared `KEY_*` and `MOD_*` tables
- `cell_bits.bld`, `area.bld` — packed 16-byte terminal cell-lane constants, SGR/color bits, and whole-cell `Area`
- `kitty.bld` - shared Kitty Unicode placeholder (`KITTY_PLACEHOLDER`), `KITTY_DIACRITIC_COUNT`, and 297-entry diacritic lookup (`kitty_diacritic_index`)
- `pt64.bld` — signed fixed-point `1/64` pt `Pt64` coordinates and dimensions
- `theme.bld`, `spec.bld` - surface/ink roles, `TokColor` and `FontSlot`, flat design-scale
  constants, and WCAG 2.1 contrast helpers
- `bidi.bld`, `measure.bld`, `text.bld`, `rich_text.bld` — UAX #9 bidi classes, cluster-boundary truncation, grapheme/width-aware wrapping, and `Pt64` rich-text layout
- `*_tests.bld` — unit tests (`pt64_tests.bld`, `rich_text_tests.bld`, `spec_tests.bld`, `text_tests.bld`, `theme_tests.bld`, `tokens_tests.bld`)

## Check & test

```sh
blood check pkg/ui/tokens/
blood test pkg/ui/tokens/
```
