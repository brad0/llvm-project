# RUN: llvm-mc -triple=mips-linux-gnu -filetype=obj %s -o %t.o
# RUN: llvm-objdump -d --no-show-raw-insn -r %t.o | FileCheck %s
# RUN: llvm-mc -triple=mipsel-linux-gnu -filetype=obj %s -o %t.el.o
# RUN: llvm-objdump -d --no-show-raw-insn -r %t.el.o | FileCheck %s

## A branch, PC-relative lw or addiu $pc with a symbol takes the 16-bit form
## and is relaxed to the extended form when the target is out of range or
## needs a relocation, like GNU as.

# CHECK-LABEL: <f>:
## In range.
# CHECK-NEXT:   0: b 0x2a <near>
# CHECK-NEXT:   2: beqz $2, 0x2a <near>
# CHECK-NEXT:   4: bnez $3, 0x2a <near>
# CHECK-NEXT:   6: bteqz 0x2a <near>
# CHECK-NEXT:   8: btnez 0x2a <near>
# CHECK-NEXT:   a: lw $2, 0x24
# CHECK-NEXT:   c: addiu $3, $pc, 0x20
## lw can only reach forward.
# CHECK-NEXT:   e: lw $4, -0xc
## An 8-bit branch cannot reach mid, an 11-bit one can.
# CHECK-NEXT:  12: b 0x22c <mid>
# CHECK-NEXT:  14: beqz $2, 0x22c <mid>
# CHECK-NEXT:  18: bteqz 0x22c <mid>
## Nothing reaches far.
# CHECK-NEXT:  1c: b 0xa30 <far>
## A global symbol and an undefined one need a relocation.
# CHECK-NEXT:  20: b 0x20 <f+0x20>
# CHECK-NEXT:       R_MIPS16_PC16_S1 g
# CHECK-NEXT:  24: beqz $2, 0x24 <f+0x24>
# CHECK-NEXT:       R_MIPS16_PC16_S1 ext
# CHECK-NEXT:  28: nop
# CHECK-EMPTY:
# CHECK-NEXT: <near>:
# CHECK-NEXT:  2a: jrc $ra

## The largest offsets of the 16-bit forms, and one step more.
# CHECK-LABEL: <limits>:
# CHECK:          0: beqz $2, 0x100 <b8>
# CHECK:        100: beqz $2, 0x204 <b8x>
# CHECK:        204: b 0xa04 <b11>
# CHECK:        a04: b 0x1208 <b11x>
# CHECK:       120c: lw $2, 0x3fc
# CHECK:       160c: lw $2, 0x400

  .set mips16
  .text
f:
  b near
  beqz $2, near
  bnez $3, near
  bteqz near
  btnez near
  lw $2, word
  addiu $3, $pc, word
  lw $4, f
  b mid
  beqz $2, mid
  bteqz mid
  b far
  b g
  beqz $2, ext
  nop
near:
  jrc $ra
  .p2align 2
word:
  .word 1
  .space 0x1fc
mid:
  nop

  .section .text.limits,"ax",@progbits
limits:
  beqz $2, b8
  .space 0xfe
b8:
  beqz $2, b8x
  .space 0x100
b8x:
  b b11
  .space 0x7fe
b11:
  b b11x
  .space 0x800
b11x:
  nop
  .p2align 2
  lw $2, w8
  .space 0x3fa
w8:
  nop
  .p2align 2
  lw $2, w8x
  .space 0x3fc
  .p2align 2
w8x:
  nop

  .text
  .space 0x800
  .globl g
g:
  nop
far:
  nop
