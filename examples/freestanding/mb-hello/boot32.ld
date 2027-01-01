OUTPUT_FORMAT(elf32-i386)
ENTRY(_start)
SECTIONS {
  .text 0x100000 : { *(.text*) *(.rodata*) *(.data*) *(.bss*) *(COMMON) }
  /DISCARD/ : { *(.comment) *(.eh_frame*) *(.note*) }
}
