# RUN: llvm-mc -triple=mips -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=EB
# RUN: llvm-mc -triple=mipsel -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=EL

## The MIPS16e instructions. Each one is assembled to its 16-bit form when
## the operands fit and to its extended form otherwise. Operands with a
## relocation operator always take the extended form. A plain symbol in a
## branch or a PC-relative lw takes the 16-bit form, which the assembler
## relaxes if needed (see relax.s).

## Arithmetic.
addiu $2, $3, 4
# EB:      addiu $2, $3, 4 # encoding: [0x43,0x44]
# EL:      addiu $2, $3, 4 # encoding: [0x44,0x43]
addiu $2, $3, -8
# EB:      addiu $2, $3, -8 # encoding: [0x43,0x48]
# EL:      addiu $2, $3, -8 # encoding: [0x48,0x43]
addiu $2, $3, 7
# EB:      addiu $2, $3, 7 # encoding: [0x43,0x47]
# EL:      addiu $2, $3, 7 # encoding: [0x47,0x43]
addiu $2, $3, 8
# EB:      addiu $2, $3, 8 # encoding: [0xf0,0x00,0x43,0x48]
# EL:      addiu $2, $3, 8 # encoding: [0x00,0xf0,0x48,0x43]
addiu $2, $3, 16383
# EB:      addiu $2, $3, 16383 # encoding: [0xf7,0xf7,0x43,0x4f]
# EL:      addiu $2, $3, 16383 # encoding: [0xf7,0xf7,0x4f,0x43]
addiu $2, 127
# EB:      addiu $2, 127 # encoding: [0x4a,0x7f]
# EL:      addiu $2, 127 # encoding: [0x7f,0x4a]
addiu $2, -128
# EB:      addiu $2, -128 # encoding: [0x4a,0x80]
# EL:      addiu $2, -128 # encoding: [0x80,0x4a]
addiu $2, 128
# EB:      addiu $2, 128 # encoding: [0xf0,0x80,0x4a,0x00]
# EL:      addiu $2, 128 # encoding: [0x80,0xf0,0x00,0x4a]
addiu $2, -32768
# EB:      addiu $2, -32768 # encoding: [0xf0,0x10,0x4a,0x00]
# EL:      addiu $2, -32768 # encoding: [0x10,0xf0,0x00,0x4a]
addiu $2, 32767
# EB:      addiu $2, 32767 # encoding: [0xf7,0xef,0x4a,0x1f]
# EL:      addiu $2, 32767 # encoding: [0xef,0xf7,0x1f,0x4a]
addiu $2, %lo(sym)
# EB:      addiu $2, %lo(sym) # encoding: [0xf0,0x00,0x4a,0b000AAAAA]
# EB-NEXT: # fixup A - offset: 0, value: %lo(sym), kind: fixup_MIPS16_LO16
# EL:      addiu $2, %lo(sym) # encoding: [0x00,0xf0,0b000AAAAA,0x4a]
# EL-NEXT: # fixup A - offset: 0, value: %lo(sym), kind: fixup_MIPS16_LO16
addiu $sp, 1016
# EB:      addiu $sp, 1016 # encoding: [0x63,0x7f]
# EL:      addiu $sp, 1016 # encoding: [0x7f,0x63]
addiu $sp, -1024
# EB:      addiu $sp, -1024 # encoding: [0x63,0x80]
# EL:      addiu $sp, -1024 # encoding: [0x80,0x63]
addiu $sp, 1020
# EB:      addiu $sp, 1020 # encoding: [0xf3,0xe0,0x63,0x1c]
# EL:      addiu $sp, 1020 # encoding: [0xe0,0xf3,0x1c,0x63]
addiu $sp, -32768
# EB:      addiu $sp, -32768 # encoding: [0xf0,0x10,0x63,0x00]
# EL:      addiu $sp, -32768 # encoding: [0x10,0xf0,0x00,0x63]
addiu $sp, $sp, 8
# EB:      addiu $sp, 8 # encoding: [0x63,0x01]
# EL:      addiu $sp, 8 # encoding: [0x01,0x63]
addiu $2, $sp, 1020
# EB:      addiu $2, $sp, 1020 # encoding: [0x02,0xff]
# EL:      addiu $2, $sp, 1020 # encoding: [0xff,0x02]
addiu $2, $sp, 1024
# EB:      addiu $2, $sp, 1024 # encoding: [0xf4,0x00,0x02,0x00]
# EL:      addiu $2, $sp, 1024 # encoding: [0x00,0xf4,0x00,0x02]
addiu $2, $sp, -4
# EB:      addiu $2, $sp, -4 # encoding: [0xf7,0xff,0x02,0x1c]
# EL:      addiu $2, $sp, -4 # encoding: [0xff,0xf7,0x1c,0x02]
addiu $2, $pc, 1020
# EB:      addiu $2, $pc, 1020 # encoding: [0x0a,0xff]
# EL:      addiu $2, $pc, 1020 # encoding: [0xff,0x0a]
addiu $2, $pc, 1024
# EB:      addiu $2, $pc, 1024 # encoding: [0xf4,0x00,0x0a,0x00]
# EL:      addiu $2, $pc, 1024 # encoding: [0x00,0xf4,0x00,0x0a]
addiu $2, $pc, -4
# EB:      addiu $2, $pc, -4 # encoding: [0xf7,0xff,0x0a,0x1c]
# EL:      addiu $2, $pc, -4 # encoding: [0xff,0xf7,0x1c,0x0a]
addu $2, $3, $4
# EB:      addu $2, $3, $4 # encoding: [0xe3,0x89]
# EL:      addu $2, $3, $4 # encoding: [0x89,0xe3]
addu $17, $16, $7
# EB:      addu $17, $16, $7 # encoding: [0xe0,0xe5]
# EL:      addu $17, $16, $7 # encoding: [0xe5,0xe0]
subu $2, $3, $4
# EB:      subu $2, $3, $4 # encoding: [0xe3,0x8b]
# EL:      subu $2, $3, $4 # encoding: [0x8b,0xe3]

## Logical and comparisons.
and $2, $3
# EB:      and $2, $3 # encoding: [0xea,0x6c]
# EL:      and $2, $3 # encoding: [0x6c,0xea]
or $16, $17
# EB:      or $16, $17 # encoding: [0xe8,0x2d]
# EL:      or $16, $17 # encoding: [0x2d,0xe8]
xor $7, $5
# EB:      xor $7, $5 # encoding: [0xef,0xae]
# EL:      xor $7, $5 # encoding: [0xae,0xef]
not $2, $3
# EB:      not $2, $3 # encoding: [0xea,0x6f]
# EL:      not $2, $3 # encoding: [0x6f,0xea]
neg $2, $3
# EB:      neg $2, $3 # encoding: [0xea,0x6b]
# EL:      neg $2, $3 # encoding: [0x6b,0xea]
cmp $2, $3
# EB:      cmp $2, $3 # encoding: [0xea,0x6a]
# EL:      cmp $2, $3 # encoding: [0x6a,0xea]
slt $2, $3
# EB:      slt $2, $3 # encoding: [0xea,0x62]
# EL:      slt $2, $3 # encoding: [0x62,0xea]
sltu $2, $3
# EB:      sltu $2, $3 # encoding: [0xea,0x63]
# EL:      sltu $2, $3 # encoding: [0x63,0xea]
cmpi $2, 255
# EB:      cmpi $2, 255 # encoding: [0x72,0xff]
# EL:      cmpi $2, 255 # encoding: [0xff,0x72]
cmpi $2, 256
# EB:      cmpi $2, 256 # encoding: [0xf1,0x00,0x72,0x00]
# EL:      cmpi $2, 256 # encoding: [0x00,0xf1,0x00,0x72]
cmpi $2, 65535
# EB:      cmpi $2, 65535 # encoding: [0xf7,0xff,0x72,0x1f]
# EL:      cmpi $2, 65535 # encoding: [0xff,0xf7,0x1f,0x72]
slti $2, 255
# EB:      slti $2, 255 # encoding: [0x52,0xff]
# EL:      slti $2, 255 # encoding: [0xff,0x52]
slti $2, -1
# EB:      slti $2, -1 # encoding: [0xf7,0xff,0x52,0x1f]
# EL:      slti $2, -1 # encoding: [0xff,0xf7,0x1f,0x52]
sltiu $2, 255
# EB:      sltiu $2, 255 # encoding: [0x5a,0xff]
# EL:      sltiu $2, 255 # encoding: [0xff,0x5a]
sltiu $2, 32767
# EB:      sltiu $2, 32767 # encoding: [0xf7,0xef,0x5a,0x1f]
# EL:      sltiu $2, 32767 # encoding: [0xef,0xf7,0x1f,0x5a]
li $2, 255
# EB:      li $2, 255 # encoding: [0x6a,0xff]
# EL:      li $2, 255 # encoding: [0xff,0x6a]
li $2, 256
# EB:      li $2, 256 # encoding: [0xf1,0x00,0x6a,0x00]
# EL:      li $2, 256 # encoding: [0x00,0xf1,0x00,0x6a]
li $2, 65535
# EB:      li $2, 65535 # encoding: [0xf7,0xff,0x6a,0x1f]
# EL:      li $2, 65535 # encoding: [0xff,0xf7,0x1f,0x6a]
li $2, %hi(sym)
# EB:      li $2, %hi(sym) # encoding: [0xf0,0x00,0x6a,0b000AAAAA]
# EB-NEXT: # fixup A - offset: 0, value: %hi(sym), kind: fixup_MIPS16_HI16
# EL:      li $2, %hi(sym) # encoding: [0x00,0xf0,0b000AAAAA,0x6a]
# EL-NEXT: # fixup A - offset: 0, value: %hi(sym), kind: fixup_MIPS16_HI16

## Shifts.
sll $2, $3, 1
# EB:      sll $2, $3, 1 # encoding: [0x32,0x64]
# EL:      sll $2, $3, 1 # encoding: [0x64,0x32]
sll $2, $3, 8
# EB:      sll $2, $3, 8 # encoding: [0x32,0x60]
# EL:      sll $2, $3, 8 # encoding: [0x60,0x32]
sll $2, $3, 0
# EB:      sll $2, $3, 0 # encoding: [0xf0,0x00,0x32,0x60]
# EL:      sll $2, $3, 0 # encoding: [0x00,0xf0,0x60,0x32]
sll $2, $3, 31
# EB:      sll $2, $3, 31 # encoding: [0xf7,0xc0,0x32,0x60]
# EL:      sll $2, $3, 31 # encoding: [0xc0,0xf7,0x60,0x32]
srl $4, $5, 3
# EB:      srl $4, $5, 3 # encoding: [0x34,0xae]
# EL:      srl $4, $5, 3 # encoding: [0xae,0x34]
srl $4, $5, 9
# EB:      srl $4, $5, 9 # encoding: [0xf2,0x40,0x34,0xa2]
# EL:      srl $4, $5, 9 # encoding: [0x40,0xf2,0xa2,0x34]
sra $6, $7, 8
# EB:      sra $6, $7, 8 # encoding: [0x36,0xe3]
# EL:      sra $6, $7, 8 # encoding: [0xe3,0x36]
sra $6, $7, 20
# EB:      sra $6, $7, 20 # encoding: [0xf5,0x00,0x36,0xe3]
# EL:      sra $6, $7, 20 # encoding: [0x00,0xf5,0xe3,0x36]
sllv $2, $3
# EB:      sllv $2, $3 # encoding: [0xeb,0x44]
# EL:      sllv $2, $3 # encoding: [0x44,0xeb]
srlv $4, $5
# EB:      srlv $4, $5 # encoding: [0xed,0x86]
# EL:      srlv $4, $5 # encoding: [0x86,0xed]
srav $6, $7
# EB:      srav $6, $7 # encoding: [0xef,0xc7]
# EL:      srav $6, $7 # encoding: [0xc7,0xef]

## Multiply and divide.
mult $2, $3
# EB:      mult $2, $3 # encoding: [0xea,0x78]
# EL:      mult $2, $3 # encoding: [0x78,0xea]
multu $4, $5
# EB:      multu $4, $5 # encoding: [0xec,0xb9]
# EL:      multu $4, $5 # encoding: [0xb9,0xec]
div $zero, $2, $3
# EB:      div $zero, $2, $3 # encoding: [0xea,0x7a]
# EL:      div $zero, $2, $3 # encoding: [0x7a,0xea]
divu $zero, $16, $17
# EB:      divu $zero, $16, $17 # encoding: [0xe8,0x3b]
# EL:      divu $zero, $16, $17 # encoding: [0x3b,0xe8]
mfhi $2
# EB:      mfhi $2 # encoding: [0xea,0x10]
# EL:      mfhi $2 # encoding: [0x10,0xea]
mflo $3
# EB:      mflo $3 # encoding: [0xeb,0x12]
# EL:      mflo $3 # encoding: [0x12,0xeb]

## Moves and extensions.
move $2, $3
# EB:      move $2, $3 # encoding: [0x67,0x43]
# EL:      move $2, $3 # encoding: [0x43,0x67]
move $2, $25
# EB:      move $2, $25 # encoding: [0x67,0x59]
# EL:      move $2, $25 # encoding: [0x59,0x67]
move $25, $2
# EB:      move $25, $2 # encoding: [0x65,0x3a]
# EL:      move $25, $2 # encoding: [0x3a,0x65]
move $gp, $16
# EB:      move $gp, $16 # encoding: [0x65,0x98]
# EL:      move $gp, $16 # encoding: [0x98,0x65]
move $16, $sp
# EB:      move $16, $sp # encoding: [0x67,0x1d]
# EL:      move $16, $sp # encoding: [0x1d,0x67]
move $sp, $16
# EB:      move $sp, $16 # encoding: [0x65,0xb8]
# EL:      move $sp, $16 # encoding: [0xb8,0x65]
seb $2
# EB:      seb $2 # encoding: [0xea,0x91]
# EL:      seb $2 # encoding: [0x91,0xea]
seh $3
# EB:      seh $3 # encoding: [0xeb,0xb1]
# EL:      seh $3 # encoding: [0xb1,0xeb]
zeb $4
# EB:      zeb $4 # encoding: [0xec,0x11]
# EL:      zeb $4 # encoding: [0x11,0xec]
zeh $5
# EB:      zeh $5 # encoding: [0xed,0x31]
# EL:      zeh $5 # encoding: [0x31,0xed]

## Loads and stores.
lb $2, 0($3)
# EB:      lb $2, 0($3) # encoding: [0x83,0x40]
# EL:      lb $2, 0($3) # encoding: [0x40,0x83]
lb $2, 31($3)
# EB:      lb $2, 31($3) # encoding: [0x83,0x5f]
# EL:      lb $2, 31($3) # encoding: [0x5f,0x83]
lb $2, 32($3)
# EB:      lb $2, 32($3) # encoding: [0xf0,0x20,0x83,0x40]
# EL:      lb $2, 32($3) # encoding: [0x20,0xf0,0x40,0x83]
lb $2, -1($3)
# EB:      lb $2, -1($3) # encoding: [0xf7,0xff,0x83,0x5f]
# EL:      lb $2, -1($3) # encoding: [0xff,0xf7,0x5f,0x83]
lbu $2, 31($3)
# EB:      lbu $2, 31($3) # encoding: [0xa3,0x5f]
# EL:      lbu $2, 31($3) # encoding: [0x5f,0xa3]
lbu $2, %lo(sym)($3)
# EB:      lbu $2, %lo(sym)($3) # encoding: [0xf0,0x00,0xa3,0b010AAAAA]
# EB-NEXT: # fixup A - offset: 0, value: %lo(sym), kind: fixup_MIPS16_LO16
# EL:      lbu $2, %lo(sym)($3) # encoding: [0x00,0xf0,0b010AAAAA,0xa3]
# EL-NEXT: # fixup A - offset: 0, value: %lo(sym), kind: fixup_MIPS16_LO16
lh $2, 62($3)
# EB:      lh $2, 62($3) # encoding: [0x8b,0x5f]
# EL:      lh $2, 62($3) # encoding: [0x5f,0x8b]
lh $2, 63($3)
# EB:      lh $2, 63($3) # encoding: [0xf0,0x20,0x8b,0x5f]
# EL:      lh $2, 63($3) # encoding: [0x20,0xf0,0x5f,0x8b]
lh $2, 64($3)
# EB:      lh $2, 64($3) # encoding: [0xf0,0x40,0x8b,0x40]
# EL:      lh $2, 64($3) # encoding: [0x40,0xf0,0x40,0x8b]
lhu $2, 62($3)
# EB:      lhu $2, 62($3) # encoding: [0xab,0x5f]
# EL:      lhu $2, 62($3) # encoding: [0x5f,0xab]
lw $2, 124($3)
# EB:      lw $2, 124($3) # encoding: [0x9b,0x5f]
# EL:      lw $2, 124($3) # encoding: [0x5f,0x9b]
lw $2, 128($3)
# EB:      lw $2, 128($3) # encoding: [0xf0,0x80,0x9b,0x40]
# EL:      lw $2, 128($3) # encoding: [0x80,0xf0,0x40,0x9b]
lw $2, 126($3)
# EB:      lw $2, 126($3) # encoding: [0xf0,0x60,0x9b,0x5e]
# EL:      lw $2, 126($3) # encoding: [0x60,0xf0,0x5e,0x9b]
lw $2, %gp_rel(sym)($3)
# EB:      lw $2, %gp_rel(sym)($3) # encoding: [0xf0,0x00,0x9b,0b010AAAAA]
# EB-NEXT: # fixup A - offset: 0, value: %gp_rel(sym), kind: fixup_MIPS16_GPREL
# EL:      lw $2, %gp_rel(sym)($3) # encoding: [0x00,0xf0,0b010AAAAA,0x9b]
# EL-NEXT: # fixup A - offset: 0, value: %gp_rel(sym), kind: fixup_MIPS16_GPREL
lw $2, 1020($sp)
# EB:      lw $2, 1020($sp) # encoding: [0x92,0xff]
# EL:      lw $2, 1020($sp) # encoding: [0xff,0x92]
lw $2, 1024($sp)
# EB:      lw $2, 1024($sp) # encoding: [0xf4,0x00,0x92,0x00]
# EL:      lw $2, 1024($sp) # encoding: [0x00,0xf4,0x00,0x92]
lw $2, -4($sp)
# EB:      lw $2, -4($sp) # encoding: [0xf7,0xff,0x92,0x1c]
# EL:      lw $2, -4($sp) # encoding: [0xff,0xf7,0x1c,0x92]
lw $2, 1020($pc)
# EB:      lw $2, 1020 # encoding: [0xb2,0xff]
# EL:      lw $2, 1020 # encoding: [0xff,0xb2]
lw $2, 1024($pc)
# EB:      lw $2, 1024 # encoding: [0xf4,0x00,0xb2,0x00]
# EL:      lw $2, 1024 # encoding: [0x00,0xf4,0x00,0xb2]
lw $2, -4($pc)
# EB:      lw $2, -4 # encoding: [0xf7,0xff,0xb2,0x1c]
# EL:      lw $2, -4 # encoding: [0xff,0xf7,0x1c,0xb2]
lw $2, sym
# EB:      lw $2, sym # encoding: [0xb2,A]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC8_S2
# EL:      lw $2, sym # encoding: [A,0xb2]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC8_S2
sb $2, 31($3)
# EB:      sb $2, 31($3) # encoding: [0xc3,0x5f]
# EL:      sb $2, 31($3) # encoding: [0x5f,0xc3]
sb $2, 32($3)
# EB:      sb $2, 32($3) # encoding: [0xf0,0x20,0xc3,0x40]
# EL:      sb $2, 32($3) # encoding: [0x20,0xf0,0x40,0xc3]
sh $2, 62($3)
# EB:      sh $2, 62($3) # encoding: [0xcb,0x5f]
# EL:      sh $2, 62($3) # encoding: [0x5f,0xcb]
sh $2, -2($3)
# EB:      sh $2, -2($3) # encoding: [0xf7,0xff,0xcb,0x5e]
# EL:      sh $2, -2($3) # encoding: [0xff,0xf7,0x5e,0xcb]
sw $2, 124($3)
# EB:      sw $2, 124($3) # encoding: [0xdb,0x5f]
# EL:      sw $2, 124($3) # encoding: [0x5f,0xdb]
sw $2, 128($3)
# EB:      sw $2, 128($3) # encoding: [0xf0,0x80,0xdb,0x40]
# EL:      sw $2, 128($3) # encoding: [0x80,0xf0,0x40,0xdb]
sw $2, 1020($sp)
# EB:      sw $2, 1020($sp) # encoding: [0xd2,0xff]
# EL:      sw $2, 1020($sp) # encoding: [0xff,0xd2]
sw $2, 1024($sp)
# EB:      sw $2, 1024($sp) # encoding: [0xf4,0x00,0xd2,0x00]
# EL:      sw $2, 1024($sp) # encoding: [0x00,0xf4,0x00,0xd2]
sw $ra, 1020($sp)
# EB:      sw $ra, 1020($sp) # encoding: [0x62,0xff]
# EL:      sw $ra, 1020($sp) # encoding: [0xff,0x62]
sw $ra, 1024($sp)
# EB:      sw $ra, 1024($sp) # encoding: [0xf4,0x00,0x62,0x00]
# EL:      sw $ra, 1024($sp) # encoding: [0x00,0xf4,0x00,0x62]

## Branches. A constant target is a byte offset from the next instruction.
b 2046
# EB:      b 2046 # encoding: [0x13,0xff]
# EL:      b 2046 # encoding: [0xff,0x13]
b -2048
# EB:      b -2048 # encoding: [0x14,0x00]
# EL:      b -2048 # encoding: [0x00,0x14]
b 2048
# EB:      b 2048 # encoding: [0xf4,0x00,0x10,0x00]
# EL:      b 2048 # encoding: [0x00,0xf4,0x00,0x10]
b -65536
# EB:      b -65536 # encoding: [0xf0,0x10,0x10,0x00]
# EL:      b -65536 # encoding: [0x10,0xf0,0x00,0x10]
beqz $2, 254
# EB:      beqz $2, 254 # encoding: [0x22,0x7f]
# EL:      beqz $2, 254 # encoding: [0x7f,0x22]
beqz $2, -256
# EB:      beqz $2, -256 # encoding: [0x22,0x80]
# EL:      beqz $2, -256 # encoding: [0x80,0x22]
beqz $2, 256
# EB:      beqz $2, 256 # encoding: [0xf0,0x80,0x22,0x00]
# EL:      beqz $2, 256 # encoding: [0x80,0xf0,0x00,0x22]
bnez $3, 2
# EB:      bnez $3, 2 # encoding: [0x2b,0x01]
# EL:      bnez $3, 2 # encoding: [0x01,0x2b]
bnez $3, 65534
# EB:      bnez $3, 65534 # encoding: [0xf7,0xef,0x2b,0x1f]
# EL:      bnez $3, 65534 # encoding: [0xef,0xf7,0x1f,0x2b]
bteqz 254
# EB:      bteqz 254 # encoding: [0x60,0x7f]
# EL:      bteqz 254 # encoding: [0x7f,0x60]
bteqz 256
# EB:      bteqz 256 # encoding: [0xf0,0x80,0x60,0x00]
# EL:      bteqz 256 # encoding: [0x80,0xf0,0x00,0x60]
btnez -256
# EB:      btnez -256 # encoding: [0x61,0x80]
# EL:      btnez -256 # encoding: [0x80,0x61]
btnez -258
# EB:      btnez -258 # encoding: [0xf7,0x7f,0x61,0x1f]
# EL:      btnez -258 # encoding: [0x7f,0xf7,0x1f,0x61]
b sym
# EB:      b sym # encoding: [0b00010AAA,A]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC11_S1
# EL:      b sym # encoding: [A,0b00010AAA]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC11_S1
beqz $2, sym
# EB:      beqz $2, sym # encoding: [0x22,A]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC8_S1
# EL:      beqz $2, sym # encoding: [A,0x22]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC8_S1
bteqz sym
# EB:      bteqz sym # encoding: [0x60,A]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC8_S1
# EL:      bteqz sym # encoding: [A,0x60]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC8_S1

## Jumps.
.set noreorder
jr $ra
# EB:      jr $ra # encoding: [0xe8,0x20]
# EL:      jr $ra # encoding: [0x20,0xe8]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jr $2
# EB:      jr $2 # encoding: [0xea,0x00]
# EL:      jr $2 # encoding: [0x00,0xea]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jalr $2
# EB:      jalr $2 # encoding: [0xea,0x40]
# EL:      jalr $2 # encoding: [0x40,0xea]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jalr $ra, $3
# EB:      jalr $3 # encoding: [0xeb,0x40]
# EL:      jalr $3 # encoding: [0x40,0xeb]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jal sym
# EB:      jal sym # encoding: [0x18,0x00,A,A]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_26
# EL:      jal sym # encoding: [0x00,0x18,A,A]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_26
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jalx sym
# EB:      jalx sym # encoding: [0x1c,0x00,A,A]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_26
# EL:      jalx sym # encoding: [0x00,0x1c,A,A]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_26
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
.set reorder
jrc $ra
# EB:      jrc $ra # encoding: [0xe8,0xa0]
# EL:      jrc $ra # encoding: [0xa0,0xe8]
jrc $2
# EB:      jrc $2 # encoding: [0xea,0x80]
# EL:      jrc $2 # encoding: [0x80,0xea]
jalrc $2
# EB:      jalrc $2 # encoding: [0xea,0xc0]
# EL:      jalrc $2 # encoding: [0xc0,0xea]
jalrc $ra, $3
# EB:      jalrc $3 # encoding: [0xeb,0xc0]
# EL:      jalrc $3 # encoding: [0xc0,0xeb]

## Traps.
break
# EB:      break 0 # encoding: [0xe8,0x05]
# EL:      break 0 # encoding: [0x05,0xe8]
break 63
# EB:      break 63 # encoding: [0xef,0xe5]
# EL:      break 63 # encoding: [0xe5,0xef]
sdbbp
# EB:      sdbbp 0 # encoding: [0xe8,0x01]
# EL:      sdbbp 0 # encoding: [0x01,0xe8]
sdbbp 1
# EB:      sdbbp 1 # encoding: [0xe8,0x21]
# EL:      sdbbp 1 # encoding: [0x21,0xe8]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
