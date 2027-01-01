# Multiboot1 boot stub for a 64-bit bleed kernel: lands in 32-bit protected mode from the
# loader, builds identity page tables, switches to long mode, relocates the embedded ELF64
# image to its load addresses and calls the kernel's main. The constant MAIN_VMA is injected
# by the run script from the built kernel's symbol table.
.code32
.text
.globl _start
.balign 4
.globl hdr_pad
hdr_pad: .byte 0, 0
_start:
    jmp 2f
1:  .int 0x1BADB002
    .int 0
    .int -(0x1BADB002)
2:
    cli
    cld
    movl $stack_top, %esp
    movl $0xB8000, %eax
    movb $'1', (%eax)

    movl $pml4, %eax
    movl $pdpt, %ecx
    movl $pd, %edx
    leal 3(%ecx), %ebx
    movl %ebx, (%eax)
    movl $0, 4(%eax)
    leal 3(%edx), %ebx
    movl %ebx, (%ecx)
    movl $0, 4(%ecx)
    xorl %esi, %esi
    movl %edx, %edi
1:  movl %esi, %eax
    shll $21, %eax
    orl $0x83, %eax
    movl %eax, (%edi)
    movl $0, 4(%edi)
    addl $8, %edi
    incl %esi
    cmpl $512, %esi
    jne 1b

    movl $pml4, %eax
    movl %eax, %cr3
    movl %cr4, %eax
    orl $0x20, %eax
    movl %eax, %cr4
    movl $0xC0000080, %ecx
    rdmsr
    orl $0x100, %eax
    wrmsr
    movl %cr0, %eax
    orl $0x80000000, %eax
    movl %eax, %cr0
    movl $0xB8000, %eax
    movb $'2', 2(%eax)

    lgdt (gdt_desc)
    ljmp $0x08, $long_entry

# Relocate the embedded ELF64 image while still addressable in 32-bit: every load segment
# (p_type == PT_LOAD) is copied from the blob to its p_vaddr and the bss tail is zeroed.
.code32
relocate:
    movl $blob_start, %esi
    movl 0x20(%esi), %eax          # e_phoff (low half, blob < 4 GiB)
    addl %esi, %eax
    movl %eax, %ebx                # phdr cursor
    movzwl 0x38(%esi), %ebp        # e_phnum
1:  cmpl $0, (%ebx)
    je 3f
    cmpl $1, (%ebx)
    jne 2f                         # PT_LOAD only
    pushl %esi
    movl 0x8(%ebx), %eax
    addl %esi, %eax                # src = blob + p_offset
    movl %eax, %esi                # rep movsb reads %ds:(%esi)
    movl 0x10(%ebx), %edi          # dst = p_vaddr
    movl 0x20(%ebx), %ecx          # p_filesz
    cld
    rep movsb
    movl 0x28(%ebx), %ecx          # p_memsz
    subl 0x20(%ebx), %ecx          # minus p_filesz = bss tail
    xorl %eax, %eax
    rep stosb
    popl %esi
2:  addl $0x38, %ebx               # e_phentsize of ELF64
    subl $1, %ebp                  # single-byte dec (4D) is a REX prefix in long mode
    jnz 1b
3:  ret

.code64
long_entry:
    xorl %esi, %esi
    xorl %edi, %edi
    movb $0xff, %al
    out %al, $0x21
    out %al, $0xa1
    movq $0xB8000, %rax
    movb $'3', 4(%rax)
    call relocate
    movq $0xB8000, %rax
    movb $'4', 6(%rax)
    movq $stack_top, %rsp
    movq $0xB8000, %rax
    movb $'5', 8(%rax)
    movl main_addr, %eax
    call *%rax
    # the kernel filled its 0x20E000 framebuffer in RAM; copy the 16 text cells
    # to the VGA with byte stores (the proven movb form)
    movq $0x20E002, %rsi
    movq $0xB8002, %rdi
    movl $32, %ecx
    xorl %edx, %edx
9:  movb (%rsi,%rdx), %al
    movb %al, (%rdi,%rdx)
    movb $0x0F, 1(%rdi,%rdx)
    incl %edx
    cmpl %ecx, %edx
    jne 9b
    hlt
8:  jmp 8b


gdt:
    .quad 0
    .quad 0x00AF9A000000FFFF
    .quad 0x00CF92000000FFFF
gdt_desc:
    .word 23
    .long gdt

.section .data, "aw"
.align 4096
pml4: .space 4096
pdpt: .space 4096
pd: .space 4096
.align 16
stack_bottom:
.space 65536
stack_top:
