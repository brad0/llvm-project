# RUN: llvm-mc -triple=mips-linux-gnu -filetype=obj %s -o %t.eb.o
# RUN: llvm-readobj -r %t.eb.o | FileCheck %s
# RUN: llvm-objdump -s -j .text %t.eb.o | FileCheck %s --check-prefix=EB
# RUN: llvm-mc -triple=mipsel-linux-gnu -filetype=obj %s -o %t.el.o
# RUN: llvm-readobj -r %t.el.o | FileCheck %s
# RUN: llvm-objdump -s -j .text %t.el.o | FileCheck %s --check-prefix=EL

## An extended MIPS16 branch to a symbol in another section gets
## R_MIPS16_PC16_S1, against the symbol, like GNU as. The addend in the
## instruction is the offset from the next instruction, in halfwords.

# CHECK:      Section ({{[0-9]+}}) .rel.text {
# CHECK-NEXT:   0x0 R_MIPS16_PC16_S1 bar
# CHECK-NEXT:   0x4 R_MIPS16_PC16_S1 bar
# CHECK-NEXT:   0x8 R_MIPS16_PC16_S1 bar
# CHECK-NEXT:   0xC R_MIPS16_PC16_S1 bar
# CHECK-NEXT:   0x10 R_MIPS16_PC16_S1 bar
# CHECK-NEXT:   0x14 R_MIPS16_PC16_S1 ext
# CHECK-NEXT:   0x18 R_MIPS16_PC16_S1 loc
# CHECK-NEXT: }

# EB:      0000 f7ff101e f7ff601e f7ff611e f7ff221e
# EB-NEXT: 0010 f7ff2a1e f0001002 f7ff101e
# EL:      0000 fff71e10 fff71e60 fff71e61 fff71e22
# EL-NEXT: 0010 fff71e2a 00f00210 fff71e10

  .set mips16
  .text
foo:
  b bar
  bteqz bar
  btnez bar
  beqz $2, bar
  bnez $2, bar
  b ext+8
  b loc

  .section .text.b,"ax",@progbits
  nop
loc:
  nop
  .globl bar
bar:
  jrc $ra
