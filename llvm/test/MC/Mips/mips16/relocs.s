# RUN: llvm-mc -triple=mips-linux-gnu -mcpu=mips32r2 -filetype=obj %s -o %t.o
# RUN: llvm-readobj -r %t.o | FileCheck %s
# RUN: llvm-objdump -s -j .text %t.o | FileCheck %s --check-prefix=TEXT

## The relocation operators in MIPS16 code give the MIPS16 relocations.

# CHECK:      Section ({{[0-9]+}}) .rel.text {
# CHECK-NEXT:   0x0 R_MIPS16_HI16 sym
# CHECK-NEXT:   0x8 R_MIPS16_LO16 sym
# CHECK-NEXT:   0xC R_MIPS16_LO16 sym
# CHECK-NEXT:   0x10 R_MIPS16_GPREL sym
# CHECK-NEXT:   0x14 R_MIPS16_GPREL sym
# CHECK-NEXT:   0x18 R_MIPS16_HI16 _gp_disp
# CHECK-NEXT:   0x1C R_MIPS16_LO16 _gp_disp
# CHECK-NEXT:   0x20 R_MIPS16_GOT16 sym
# CHECK-NEXT:   0x24 R_MIPS16_CALL16 func
# CHECK-NEXT:   0x28 R_MIPS16_26 func
# CHECK-NEXT:   0x2E R_MIPS16_26 func32
# CHECK-NEXT:   0x34 R_MIPS16_TLS_GD tsym
# CHECK-NEXT:   0x38 R_MIPS16_TLS_LDM tsym
# CHECK-NEXT:   0x3C R_MIPS16_TLS_DTPREL_HI16 tsym
# CHECK-NEXT:   0x40 R_MIPS16_TLS_DTPREL_LO16 tsym
# CHECK-NEXT:   0x44 R_MIPS16_TLS_GOTTPREL tsym
# CHECK-NEXT:   0x48 R_MIPS16_TLS_TPREL_HI16 tsym
# CHECK-NEXT:   0x4C R_MIPS16_TLS_TPREL_LO16 tsym
# CHECK-NEXT: }

## The PC-relative lw and the branch to a local label are resolved, in their
## 16-bit forms: lw $5, local is 0x50 & ~3 + 2 * 4 and b local is
## 0x54 + 2 * 2.
# TEXT: 0050 b5021002 e8a06500 00000000

  .set mips16
  .text
  .globl f
  .ent f
f:
  li $2, %hi(sym)
  sll $2, $2, 16
  addiu $2, %lo(sym)
  lw $3, %lo(sym)($2)
  lw $3, %gp_rel(sym)($2)
  addiu $3, %gp_rel(sym)
  li $2, %hi(_gp_disp)
  addiu $3, $pc, %lo(_gp_disp)
  lw $4, %got(sym)($2)
  lw $4, %call16(func)($2)
  jal func
  jalx func32
  addiu $4, %tlsgd(tsym)
  addiu $4, %tlsldm(tsym)
  li $4, %dtprel_hi(tsym)
  addiu $4, %dtprel_lo(tsym)
  lw $4, %gottprel(tsym)($2)
  li $4, %tprel_hi(tsym)
  addiu $4, %tprel_lo(tsym)
  lw $5, local
  b local
  jrc $ra
  .p2align 2
local:
  .4byte 0
  .end f
