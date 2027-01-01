# System services (`std/sys`)

`std/sys/` holds the standard library's granular capability services (`Fs`, `Net`, `Poll`, `Signals`, `Env`, and others), together with their machine layers, platform PALs, and focused test layers. It is a plain subfolder of `std` with no nested `package.bld`. The `Process` service itself is declared in sibling `../sys.bld`, while `process.bld` provides `SystemProcess` and `Process.Test`. Production (non-test) `.bld` files keep flat `namespace` headers (`std`, `std.sys`, or `std.rt`), though `dns.bld`, `shared_rw_map.bld`, and `uring.bld` switch between them mid-file; `*_tests.bld` files may use dedicated test namespaces. `Host` is not a separate service: it is a composite layer bundle in `host.bld`.

## Subfolders

| Folder | Role |
| --- | --- |
| `fs/` | Host filesystem helpers (`os.bld`, `stat.bld`, `tree.bld`), exposed through the `fs.bld` facade |
| `host/` | Host directory helpers, exposed through the `host.bld` facade |
| `pal/watch/` | Recursive filesystem-watch backends: `darwin.bld`, `linux.bld`, `linux_guard.bld`, `windows.bld`, fronted by the `pal/watch.bld` facade |
| `pal/win/` | Windows PAL modules: `fs/`, `host/`, `net/`, `kernel`, `paths`, `poll`, `signals`, `tls_roots`, with sibling facades `fs.bld`, `host.bld`, and `net.bld` beside `fs/`, `host/`, and `net/` |
| `poll/` | Readiness-queue backend and in-memory test layer (`poll.bld` facade) |
| `process/` | Cross-platform child-process spawn and stream-capture entry points (with `.Windows`/`.Wasm` guards and dispatch) alongside the POSIX spawn path (`capture/`, `process.bld` facade) |
| `signals/` | POSIX signal, SIGPIPE, and Linux TID handling with a test layer (`signals.bld` facade) |
| `win_process/` | Windows process launch, overlapped pipes, batching, and offline helpers (`argv_env.bld`, `batch.bld`, `pipes.bld`, `read_pipe.bld`, `run.bld`, `spawn.bld`) backing root `win_process.bld` |

## Top-level modules

- Filesystem: `fs.bld`
- Networking: `net.bld`, `dns.bld`, `ip.bld`, `socket_addr.bld`, `unix.bld`, `tls_roots.bld`, `darwin_tls_roots.bld`
- Async and shared I/O: `uring.bld`, `advise.bld`, `shared_map.bld`, `shared_rw_map.bld`, `timer_heap.bld`
- Processes and shell: `env.bld`, `sh.bld`, `read_pipe.bld`
- Terminal: `color.bld`
- Threads: `thread.bld` (`Threads`, `Thread<T>`, `ThreadId`; backed by `../rt/thread.bld`, excluded from `Host`)
- Runtime and capabilities: `caps.bld`, `telemetry.bld`
- Other top-level services and facades: `host.bld`, `poll.bld`, `process.bld`, `signals.bld`, `win_process.bld`

Each root facade fronts the folder of the same name:

- `fs.bld` fronts `fs/`
- `host.bld` fronts `host/`
- `poll.bld` fronts `poll/`
- `process.bld` fronts `process/`
- `signals.bld` fronts `signals/`
- `win_process.bld` fronts `win_process/`

## `read_pipe.bld` layering

The three `read_pipe.bld` files are not duplicates (paths relative to `std/sys/`):

- `process/capture/read_pipe.bld` — defines `ReadPipeChild` and the cross-platform public entry points (`spawn_stdout_raw`, `ReadPipeChild.read_some`, `ReadPipeChild.close`, `ReadPipeChild.abort`, and `run_raw_inherit`), guarding `.Wasm`, dispatching `.Windows` to `win_process/read_pipe.bld`, and running POSIX inline
- `read_pipe.bld` — adds `ReadPipeChild.pid`, `ReadPipeChild.read_within`, and POSIX-only `read_fd_within` (`ENOSYS` on Windows and Wasm)
- `win_process/read_pipe.bld` — holds the private `win_*` Windows helpers, including `win_read_pipe_until` backing `read_within` (note `win_run_raw_inherit` runs with `iocp = 0` rather than IOCP)

## Test layers

`poll/test_layer.bld` and `signals/test_layer.bld` provide fake or test layers beside their services. Broader filesystem, environment, and network test and simulation layers live in `std/test/`, `std/sim/fs.bld`, `std/sim/env.bld`, and `std/sim/net.bld`.

## Check

```sh
blood check std/sys/
blood test std/sys/process_tests.bld   # narrow; use --all-reaching std/sys/ for the full folder
```
