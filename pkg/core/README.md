# core

Relocatable workspace member (`namespace blood_core`) providing shared value types and content-addressed helpers for assets, snapshots, caching, identity, and queries. Consumers can mount this directory under any name.

## Files

- `assets.bld` — relative UTF-8 asset paths and namespace path mapping
- `cache.bld`, `store.bld` — content-addressed digests and storage helpers
- `identity.bld`, `query.bld`, `snapshot.bld` — identifiers, queries, and snapshot records

## Tests

```sh
blood check pkg/core/
blood test pkg/core/
```
