# REQUIRES: sparc
## The assembler uses R_SPARC_UA64 for a 64-bit word at a misaligned offset,
## such as a pointer in a packed struct. In a PIC output it needs a dynamic
## relocation. Against a preemptible symbol, it is R_SPARC_UA64 against the
## symbol. Against a non-preemptible symbol, R_SPARC_RELATIVE only works at an
## aligned location, since the dynamic linker applies it with an aligned store;
## otherwise it is R_SPARC_UA64 against the section symbol of the output
## section, with S + A as the addend, as GNU ld does.

# RUN: llvm-mc -filetype=obj -triple=sparcv9 %s -o %t.o
# RUN: ld.lld -shared %t.o -o %t.so
# RUN: llvm-readelf -S -r --dyn-syms %t.so | FileCheck %s --check-prefixes=CHECK,SHARED
# RUN: ld.lld -pie %t.o -o %t.pie
# RUN: llvm-readelf -S -r --dyn-syms %t.pie | FileCheck %s --check-prefixes=CHECK,PIE
# RUN: ld.lld -shared --apply-dynamic-relocs %t.o -o %t2.so
# RUN: llvm-objdump -s -j .data %t2.so | FileCheck %s --check-prefix=APPLY

## The section symbols are local and precede the other symbols of .dynsym.
# CHECK:      .dynsym DYNSYM {{.*}} 18 A 4 3 8
# CHECK:      .rodata PROGBITS [[#%.16x,RODATA:]]
# CHECK:      .data PROGBITS [[#%.16x,DATA:]]

# CHECK:           Relocation section '.rela.dyn' {{.*}} contains 4 entries:
# CHECK:           [[#%.16x,DATA+0x20]] 0000000000000016 R_SPARC_RELATIVE [[#%x,DATA+0x30]]
# PIE-NEXT:        [[#%.16x,DATA+1]] 0000000100000036 R_SPARC_UA64 [[#%.16x,DATA]] .data + [[#%x,DATA+0x28]]
# CHECK-NEXT:      [[#%.16x,DATA+9]] 0000000100000036 R_SPARC_UA64 [[#%.16x,DATA]] .data + [[#%x,DATA+0x2c]]
# CHECK-NEXT:      [[#%.16x,DATA+0x11]] 0000000200000036 R_SPARC_UA64 [[#%.16x,RODATA]] .rodata + [[#%x,RODATA+1]]
# SHARED-NEXT:     [[#%.16x,DATA+1]] 0000000300000036 R_SPARC_UA64 [[#%.16x,DATA+0x28]] ext + 0

# CHECK:      Symbol table '.dynsym'
# CHECK:      1: [[#%.16x,DATA]] 0 SECTION LOCAL DEFAULT [[#]] .data
# CHECK-NEXT: 2: [[#%.16x,RODATA]] 0 SECTION LOCAL DEFAULT [[#]] .rodata
# SHARED-NEXT: 3: [[#%.16x,DATA+0x28]] 0 NOTYPE GLOBAL DEFAULT [[#]] ext

# APPLY:      Contents of section .data:
# APPLY-NEXT: 3003c8 01000000 00000000 00000000 00003003
# APPLY-NEXT: 3003d8 f4000000 00000003 11000000 00000000
# APPLY-NEXT: 3003e8 00000000 003003f8 00000000 00000000

.data
.balign 8
.globl ext
  .byte 1
  .xword ext
  .xword loc + 4
  .xword str + 1
  .balign 8
  .reloc ., R_SPARC_UA64, loc + 8
  .xword 0
ext:
loc:
  .xword 0

.section .rodata.str1.1,"aMS",@progbits,1
str:
  .asciz "hello"
