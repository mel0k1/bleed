# abi

`@derive(abi.C, abi.Metal, abi.Wgsl, abi.Hlsl)` layout calculation and prototype/header generation for C11, Metal, WGSL, and HLSL. Pure Blood (`caps: []`, no C sources).

## Files

- `bridge_derive.bld`, `crossing.bld` — derive expansion and ABI crossing checks
- `c_header.bld`, `c_layout.bld`, `c_names.bld`, `c_proto.bld` — C11 layout, naming, prototypes, and header emission
- `shader_decl.bld`, `type_spell.bld` — shader buffer/struct declarations and type spelling

## Tests

```sh
blood check pkg/abi/
blood test pkg/abi/
```
