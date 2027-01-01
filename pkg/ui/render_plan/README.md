# ui.render_plan

Pure, zero-FFI ordered, device-independent render pass graph and external texture lease tracker (`namespace ui.render_plan`; `caps: []`). Tracks strictly backward pass dependencies, texture generations, and fences without crossing platform handles into the port.

## Key files

- `package.bld` — package manifest
- `contract.bld` - public `RenderPlan`, `Pass`, `PassId`, `PlanError`, and `LeaseTracker` API
  (backed by `gpu.LeaseTracker`, using `gpu.ResourceId` and `gpu.Fence` directly)
- `plan.bld` - pass-graph validation and zero-allocation submission scratch internals
- `plan_tests.bld` — unit tests

## Check & test

```sh
blood check pkg/ui/render_plan/
blood test pkg/ui/render_plan/
```
