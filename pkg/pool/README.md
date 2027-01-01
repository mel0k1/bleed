# pool

Generic, bounded, linear-safe resource pools (`Pool` and `KeyedPool`) with LIFO idle reuse, idle TTL and max-lifetime expiration, linear checkout tickets, and empty-bucket pruning. Pure Blood with no FFI and no capabilities (`caps: []`).

## Files

- `pool.bld` — single-key `Pool`
- `keyed.bld` — multi-key `KeyedPool`
- `types.bld` — shared configuration and ticket types

## Tests

```sh
blood check pkg/pool/
blood test pkg/pool/
```
