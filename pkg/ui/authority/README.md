# ui.authority

Pure, zero-FFI kernel for synchronous control lifetimes, displayed input routes, and request admission (`namespace ui.authority`; `caps: []`). Keeps resident input addresses independent of declaration order and code images across windows and frames.

## Key files

- `package.bld` — package manifest
- `contract.bld` — public contract types (`ControlRegistry`, `DisplayedLatch`, `Owner`, `Target`, `Right`, `Ticket`, `RouteTable`)
- `authority.bld` — `Registry` and `Pipeline` state backing owner lifetimes and request tickets
- `picking.bld` — region picking (`pick_region`, `pick_region_below`), control/field lookup, and `check_right`
- `authority_tests.bld` — unit tests

## Check & test

```sh
blood check pkg/ui/authority/
blood test pkg/ui/authority/
```
