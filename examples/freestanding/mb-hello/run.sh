#!/bin/sh
# Builds the mbhello kernel with bleed, wraps it in a multiboot1 ELF32 stub and boots it
# under qemu-system-x86_64. The boot is paced through qemu's gdb stub (the machine still
# runs SeaBIOS and the multiboot handoff on its own); the VGA text buffer is then read back
# through the stub and must carry "hello from bleed" in cells 0..15, painted by the kernel
# itself through its volatile doors.
set -eu
cd "$(dirname "$0")"

BLOOD_BIN=${BLOOD_BIN:-/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/blood-dev}
CC=${CC:-/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/clang/clang}
LLD=${LLD:-/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/clang/root/usr/lib/llvm-19/bin/ld.lld}
QEMU=${QEMU:-/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/qemu-launch}
QEMU_ARGS=${QEMU_ARGS:--L /home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/root/usr/share/qemu -L /home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/root/usr/share/seabios -L /home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/root/usr/share/vgabios}

ulimit -c 0

rm -rf build
mkdir -p build

"$BLOOD_BIN" build --target freestanding-x64 . -o build/kernel.elf

main_vma=$(nm build/kernel.elf | grep -E '\.main\$[0-9a-f]+' | awk '{ print $1; exit }')
[ -n "$main_vma" ] || { echo "main symbol not found in kernel.elf" >&2; exit 1; }
printf 'kernel main at %s\n' "$main_vma"

printf '.globl main_addr\nmain_addr: .int 0x%s\n' "$main_vma" > build/main_addr.S

"$CC" -m32 -c boot32.S -o build/boot32.o
"$CC" -m32 -c build/main_addr.S -o build/main_addr.o
"$CC" -m32 -c -x assembler-with-cpp - <<'EOF' -o build/blob.o
.globl blob_start
blob_start:
.incbin "build/kernel.elf"
.globl blob_end
blob_end:
EOF

"$LLD" -m elf_i386 -T boot32.ld -e _start build/boot32.o build/main_addr.o build/blob.o -o build/kernel.mb.elf

python3 - <<'EOF'
import socket, subprocess, sys, time

proc = subprocess.Popen(
    ["/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/qemu-launch",
     "-L", "/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/root/usr/share/qemu",
     "-L", "/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/root/usr/share/seabios",
     "-L", "/home/z/projects/draft-bd1776c8-b678-482f-bcc9-8671b8a559a2/toolchain/qemu/root/usr/share/vgabios",
     "-display", "none", "-nic", "none", "-no-reboot",
     "-kernel", "build/kernel.mb.elf",
     "-monitor", "none", "-s", "-S"],
    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
time.sleep(2)
try:
    s = socket.create_connection(("127.0.0.1", 1234), timeout=30)
    buf = b""
    def recv_packet():
        global buf
        global buf
        global buf
        while True:
            i = buf.find(b"$")
            j = buf.find(b"#", i + 1) if i >= 0 else -1
            if i >= 0 and j >= 0 and len(buf) >= j + 3:
                body = buf[i + 1:j]
                buf = buf[j + 3:]
                return body
            d = s.recv(65536)
            if not d:
                raise EOFError
            buf += d
    def cmd(text):
        global buf
        pkt = b"$" + text.encode() + b"#"
        csum = 0
        for b in text.encode():
            csum = (csum + b) & 0xFF
        pkt += ("%02x" % csum).encode()
        s.sendall(pkt)
        ack = s.recv(1)
        while ack not in (b"+", b"-"):
            buf += ack
            ack = s.recv(1)
        return recv_packet().decode("latin-1")
    def send_raw(text):
        pkt = b"$" + text.encode() + b"#"
        csum = 0
        for b in text.encode():
            csum = (csum + b) & 0xFF
        pkt += ("%02x" % csum).encode()
        s.sendall(pkt)
    # hardware breakpoint on the kernel's main: the boot runs until the handoff reaches it
    main_vma = None
    import re
    for line in subprocess.run(["nm", "build/kernel.elf"], capture_output=True, text=True).stdout.splitlines():
        if re.search(r"\.main\$[0-9a-f]+$", line):
            main_vma = line.split()[0]
            break
    if main_vma is None:
        print("main symbol not found in kernel.elf")
        sys.exit(1)
    cmd("Z1," + main_vma + ",1")
    cmd("c")
    time.sleep(3)
    # main hit the breakpoint: relocation and handoff reached the kernel entry; disarm and
    # let the kernel paint the VGA through its volatile doors and park in the stub's hlt
    # (a halted guest reports nothing, so continue raw and read the VGA blind)
    cmd("z1," + main_vma + ",1")
    send_raw("c")
    time.sleep(3)
    vga = cmd("m b8000,40")
    for _ in range(3):
        if not vga.startswith(("T", "E")):
            break
        vga = cmd("m b8000,40")
    s.close()
finally:
    proc.kill()
    proc.wait()

cells = []
for i in range(0, len(vga) - 1, 2):
    cells.append(int(vga[i:i + 2], 16))
text = "".join(chr(c) if 32 <= c < 127 else "." for c in cells[0::2])
print("vga cells 0..20:", repr(text))
if text[0:16] != "hello from bleed":
    print("VGA check failed: expected 'hello from bleed' on screen")
    sys.exit(1)
print("VGA check ok: SeaBIOS -> multiboot1 -> stub -> long mode -> relocated main wrote the VGA through volatile doors")
EOF
