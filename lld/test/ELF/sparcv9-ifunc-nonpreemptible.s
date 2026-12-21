# REQUIRES: sparc
## Calls, GOT loads and the address of a non-preemptible ifunc go to an IPLT
## entry, which jumps to the address in its .igot.plt slot. An R_SPARC_IRELATIVE
## relocation sets the slot to the result of the resolver.

# RUN: rm -rf %t && split-file %s %t && cd %t
# RUN: llvm-mc -filetype=obj -triple=sparcv9 -position-independent a.s -o a.o
# RUN: llvm-mc -filetype=obj -triple=sparcv9 iplt.s -o iplt.o
# RUN: ld.lld a.o iplt.o -o a
# RUN: llvm-readelf -S -r -s -x .data a | FileCheck %s
# RUN: llvm-objdump -d --no-show-raw-insn a | FileCheck %s --check-prefix=DIS
# RUN: ld.lld -pie a.o -o a.pie
# RUN: llvm-readelf -r a.pie | FileCheck %s --check-prefix=PIE
# RUN: ld.lld -pie --apply-dynamic-relocs --check-dynamic-relocations a.o -o a.apply
# RUN: llvm-readelf -x .got.plt a.apply | FileCheck %s --check-prefix=APPLY
# RUN: ld.lld a.o iplt.o --section-start=.got.plt=0x100000 -o neg
# RUN: llvm-objdump -d --no-show-raw-insn -j .iplt neg | FileCheck %s --check-prefix=NEG

# CHECK:      .rela.dyn RELA     00000000001001c8
# CHECK:      .iplt     PROGBITS 0000000000200220
# CHECK:      .got      PROGBITS 0000000000300250
# CHECK:      .got.plt  PROGBITS 0000000000400278

# CHECK:      Relocation section '.rela.dyn' {{.*}} contains 2 entries:
# CHECK:      0000000000400278 {{.*}} R_SPARC_IRELATIVE 2001f8
# CHECK-NEXT: 0000000000400280 {{.*}} R_SPARC_IRELATIVE 200200

# CHECK:      0000000000200200 0 IFUNC  LOCAL  DEFAULT 2 bar
# CHECK:      0000000000300250 0 NOTYPE LOCAL  HIDDEN  4 _GLOBAL_OFFSET_TABLE_
# CHECK:      00000000001001c8 0 NOTYPE LOCAL  HIDDEN  1 __rela_iplt_start
# CHECK:      00000000001001f8 0 NOTYPE LOCAL  HIDDEN  1 __rela_iplt_end
# CHECK:      00000000002001f8 0 IFUNC  GLOBAL DEFAULT 2 foo
# CHECK:      0000000000200238 0 FUNC   GLOBAL DEFAULT 3 bar

## _GLOBAL_OFFSET_TABLE_, bar (its IPLT entry), __rela_iplt_start and
## __rela_iplt_end.
# CHECK:      Hex dump of section '.data':
# CHECK-NEXT: 0x00400258 00000000 00300250 00000000 00200238
# CHECK-NEXT: 0x00400268 00000000 001001c8 00000000 001001f8

# DIS:      <_start>:
# DIS-NEXT:   call 0x200220
# DIS-NEXT:   nop
# DIS-NEXT:   call 0x200238
# DIS-NEXT:   nop
## The GOT slot of foo is its .got.plt slot: 0x300250 + 0x100028 = 0x400278.
# DIS-NEXT:   sethi 0x400, %g1
# DIS-NEXT:   ldx [%l7+0x28], %g1
# DIS-EMPTY:
# DIS-NEXT: Disassembly of section .iplt:
# DIS-EMPTY:
# DIS-NEXT: <.iplt>:
## 0x200220 + 0x200058 = 0x400278
# DIS-NEXT:   200220: rd %pc, %g5
# DIS-NEXT:   sethi 0x800, %g1
# DIS-NEXT:   xor %g1, 0x58, %g1
# DIS-NEXT:   ldx [%g5+%g1], %g1
# DIS-NEXT:   jmp %g1
# DIS-NEXT:   nop
# DIS-EMPTY:
# DIS-NEXT: <bar>:
## 0x200238 + 0x200048 = 0x400280
# DIS-NEXT:   200238: rd %pc, %g5
# DIS-NEXT:   sethi 0x800, %g1
# DIS-NEXT:   xor %g1, 0x48, %g1
# DIS-NEXT:   ldx [%g5+%g1], %g1
# DIS-NEXT:   jmp %g1
# DIS-NEXT:   nop

# PIE:      Relocation section '.rela.dyn' {{.*}} contains 4 entries:
# PIE:      00000000003003d8 {{.*}} R_SPARC_RELATIVE  2003d0
# PIE-NEXT: 00000000003003e0 {{.*}} R_SPARC_RELATIVE  1002e8
# PIE-NEXT: 00000000003003e8 {{.*}} R_SPARC_IRELATIVE 1002a8
# PIE-NEXT: 00000000003003f0 {{.*}} R_SPARC_IRELATIVE 1002b0

# APPLY:      Hex dump of section '.got.plt':
# APPLY-NEXT: 0x003003e8 00000000 001002a8 00000000 001002b0

## .got.plt is below .iplt: 0x300070 - 0x200070 = 0x100000.
# NEG:      300070: rd %pc, %g5
# NEG-NEXT:   sethi 0x800, %g1
# NEG-NEXT:   xor %g1, -0x70, %g1

#--- a.s
.text
.type foo, @gnu_indirect_function
.globl foo
foo:
  retl
  nop

.type bar, @gnu_indirect_function
.globl bar
bar:
  retl
  nop

.globl _start
_start:
  call foo
  nop
  call bar
  nop
## With -position-independent, these are R_SPARC_GOT22 and R_SPARC_GOT10.
  sethi %hi(foo), %g1
  ldx [%l7 + %lo(foo)], %g1

.data
.xword _GLOBAL_OFFSET_TABLE_
.xword bar

#--- iplt.s
.data
.xword __rela_iplt_start
.xword __rela_iplt_end
