p = '/tmp/bleed/std/os.blood'
s = open(p).read()
def rep(old, new, n=1):
    global s
    if s.count(new) >= n and s.count(old) < n:
        return
    assert s.count(old) == n, (s.count(old), old[:70])
    s = s.replace(old, new)

rep('''/// `@target(os = ...)` mask bits (`0..=3`) and `std.os.target_os()`.
@derive(std.Eq, std.Ord, std.Hash, std.Show, bind.Pack, Copy)
pub enum std.os.Os {
    Linux,
    MacOs,
    Windows,
    Wasm,
}''',
'''/// `@target(os = ...)` mask bits (`0..=3`) and `std.os.target_os()`. `Bare` (tag `4`) is bare
/// metal: it names no `@target(os = ...)` mask word, so nothing gated to a host OS is reachable
/// on it, and `std.os.target()` answers `.Bare` under the freestanding targets.
@derive(std.Eq, std.Ord, std.Hash, std.Show, bind.Pack, Copy)
pub enum std.os.Os {
    Linux,
    MacOs,
    Windows,
    Wasm,
    Bare,
}''')

rep('''/// Which OS this build targets as a raw tag: `0` Linux, `1` macOS, `2` Windows, `3` WASM.
/// Prefer''',
'''/// Which OS this build targets as a raw tag: `0` Linux, `1` macOS, `2` Windows, `3` WASM,
/// `4` bare metal. Prefer''')

rep('''/// Maps a raw `std.os.target_os()` tag (`0` Linux, `1` macOS, `2` Windows, else WASM) to `std.os.Os`.
priv fn os_from_tag(tag: u8) -> std.os.Os {
    match tag {
        0u8 => std.os.Os.Linux,
        1u8 => std.os.Os.MacOs,
        2u8 => std.os.Os.Windows,
        _ => std.os.Os.Wasm,
    }
}''',
'''/// Maps a raw `std.os.target_os()` tag (`0` Linux, `1` macOS, `2` Windows, `3` WASM, `4` bare
/// metal) to `std.os.Os`.
priv fn os_from_tag(tag: u8) -> std.os.Os {
    match tag {
        0u8 => std.os.Os.Linux,
        1u8 => std.os.Os.MacOs,
        2u8 => std.os.Os.Windows,
        4u8 => std.os.Os.Bare,
        _ => std.os.Os.Wasm,
    }
}''')

rep('''        .Wasm => std.os.OsNames {
            exe_suffix: "", test_bin_suffix: ".bin", dll_prefix: "lib", dll_suffix: ".so", null_device: "/dev/null",
        },
    }
}''',
'''        .Wasm | .Bare => std.os.OsNames {
            exe_suffix: "", test_bin_suffix: ".bin", dll_prefix: "lib", dll_suffix: ".so", null_device: "/dev/null",
        },
    }
}''')
open(p, 'w').write(s)

p = '/tmp/bleed/std/os/errno_gen.blood'
s = open(p).read()
rep('.Linux => ERRNO_SPECS[idx].linux,', '.Linux | .Bare => ERRNO_SPECS[idx].linux,')
open(p, 'w').write(s)

p = '/tmp/bleed/std/os/net.blood'
s = open(p).read()
pairs = [
('af_inet6: match os { .Windows => 23, .Linux => 10, .MacOs | .Wasm => 30 },',
 'af_inet6: match os { .Windows => 23, .Linux => 10, .MacOs | .Wasm | .Bare => 30 },'),
('pub const std.os.SO_REUSEPORT: i32 = match std.os.target() { .Linux => 15, .MacOs => 512, .Windows | .Wasm => 0 };',
 'pub const std.os.SO_REUSEPORT: i32 = match std.os.target() { .Linux => 15, .MacOs => 512, .Windows | .Wasm | .Bare => 0 };'),
('priv const std.NET_MSG_DONTWAIT: i32 = match std.os.target() { .Linux => 64i32, .MacOs => 128i32, .Windows | .Wasm => 0i32 };',
 'priv const std.NET_MSG_DONTWAIT: i32 = match std.os.target() { .Linux => 64i32, .MacOs => 128i32, .Windows | .Wasm | .Bare => 0i32 };'),
('priv const std.NET_SO_RCVTIMEO: i32 = match std.os.target() { .Linux => 20i32, .MacOs | .Windows => 4102i32, .Wasm => 0i32 };',
 'priv const std.NET_SO_RCVTIMEO: i32 = match std.os.target() { .Linux => 20i32, .MacOs | .Windows => 4102i32, .Wasm | .Bare => 0i32 };'),
('priv const std.NET_SO_SNDTIMEO: i32 = match std.os.target() { .Linux => 21i32, .MacOs | .Windows => 4101i32, .Wasm => 0i32 };',
 'priv const std.NET_SO_SNDTIMEO: i32 = match std.os.target() { .Linux => 21i32, .MacOs | .Windows => 4101i32, .Wasm | .Bare => 0i32 };'),
('priv const std.NET_SO_ACCEPTCONN: i32 = match std.os.target() { .Linux => 30i32, .Windows => 2i32, .MacOs | .Wasm => 0i32 };',
 'priv const std.NET_SO_ACCEPTCONN: i32 = match std.os.target() { .Linux => 30i32, .Windows => 2i32, .MacOs | .Wasm | .Bare => 0i32 };'),
('priv const std.NET_SO_TYPE: i32 = match std.os.target() { .Linux => 3i32, .MacOs | .Windows => 4104i32, .Wasm => 0i32 };',
 'priv const std.NET_SO_TYPE: i32 = match std.os.target() { .Linux => 3i32, .MacOs | .Windows => 4104i32, .Wasm | .Bare => 0i32 };'),
('        .Windows | .Wasm => false,',
 '        .Windows | .Wasm | .Bare => false,'),
('pub const std.os.IPV6_V6ONLY: i32 = match std.os.target() { .Linux => 26i32, .MacOs | .Windows => 27i32, .Wasm => 0i32 };',
 'pub const std.os.IPV6_V6ONLY: i32 = match std.os.target() { .Linux => 26i32, .MacOs | .Windows => 27i32, .Wasm | .Bare => 0i32 };'),
('pub const std.os.TCP_FASTOPEN: i32 = match std.os.target() { .Linux => 23, .MacOs => 261, .Windows | .Wasm => 15 };',
 'pub const std.os.TCP_FASTOPEN: i32 = match std.os.target() { .Linux => 23, .MacOs => 261, .Windows | .Wasm | .Bare => 15 };'),
]
for old, new in pairs:
    rep(old, new)
open(p, 'w').write(s)

p = '/tmp/bleed/std/os/unix.blood'
s = open(p).read()
rep('pub const std.os.UNIX_PATH_MAX: u64 = match std.os.target() { .Linux => 107, .MacOs => 103, .Windows | .Wasm => 0 };',
    'pub const std.os.UNIX_PATH_MAX: u64 = match std.os.target() { .Linux => 107, .MacOs => 103, .Windows | .Wasm | .Bare => 0 };')
open(p, 'w').write(s)

p = '/tmp/bleed/std/sys/dns.blood'
s = open(p).read()
rep('        .Linux => DnsEaiConsts {', '        .Linux | .Bare => DnsEaiConsts {')
open(p, 'w').write(s)

p = '/tmp/bleed/std/sys/net.blood'
s = open(p).read()
rep('        .MacOs | .Windows | .Wasm => 12i32,', '        .MacOs | .Windows | .Wasm | .Bare => 12i32,')
s = s.replace('                .Wasm => fail std.os.Errno { code: std.os.ENOSYS },',
              '                .Wasm | .Bare => fail std.os.Errno { code: std.os.ENOSYS },')
open(p, 'w').write(s)
print("std os bare growth applied")
