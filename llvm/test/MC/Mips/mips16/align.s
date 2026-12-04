# RUN: llvm-mc -triple=mips-linux-gnu -filetype=obj %s -o %t.eb.o
# RUN: llvm-objdump -s -j .text %t.eb.o | FileCheck %s --check-prefix=EB
# RUN: llvm-mc -triple=mipsel-linux-gnu -filetype=obj %s -o %t.el.o
# RUN: llvm-objdump -s -j .text %t.el.o | FileCheck %s --check-prefix=EL

## Like GNU as, alignment in MIPS16 code is padded with the MIPS16 nop,
## after a zero byte if the padding is odd. MIPS32 code is padded with zero.

# EB:      0000 65006500 65006500 e8a00000 65006500
# EB-NEXT: 0010 e8a00000 00000000 00000000 00000000
# EB-NEXT: 0020 03e00008 00000000
# EL:      0000 00650065 00650065 a0e80000 00650065
# EL-NEXT: 0010 a0e80000 00000000 00000000 00000000
# EL-NEXT: 0020 0800e003 00000000

  .text
  .set mips16
  nop
  .p2align 3
  jrc $ra
  .byte 0
  .p2align 4
  jrc $ra
  .set nomips16
  .p2align 5
  jr $ra
