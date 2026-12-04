# RUN: llvm-mc -triple=mips -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=EB
# RUN: llvm-mc -triple=mipsel -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=EL

## Other names that GNU as accepts for MIPS16e instructions.

addu $2, $3, 4
# EB:      addiu $2, $3, 4 # encoding: [0x43,0x44]
# EL:      addiu $2, $3, 4 # encoding: [0x44,0x43]
addu $2, $3, 1000
# EB:      addiu $2, $3, 1000 # encoding: [0xf3,0xe0,0x43,0x48]
# EL:      addiu $2, $3, 1000 # encoding: [0xe0,0xf3,0x48,0x43]
addu $2, 8
# EB:      addiu $2, 8 # encoding: [0x4a,0x08]
# EL:      addiu $2, 8 # encoding: [0x08,0x4a]
addu $2, 1000
# EB:      addiu $2, 1000 # encoding: [0xf3,0xe0,0x4a,0x08]
# EL:      addiu $2, 1000 # encoding: [0xe0,0xf3,0x08,0x4a]
addu $sp, 8
# EB:      addiu $sp, 8 # encoding: [0x63,0x01]
# EL:      addiu $sp, 8 # encoding: [0x01,0x63]
addu $sp, 1000
# EB:      addiu $sp, 1000 # encoding: [0x63,0x7d]
# EL:      addiu $sp, 1000 # encoding: [0x7d,0x63]
addu $2, $sp, 8
# EB:      addiu $2, $sp, 8 # encoding: [0x02,0x02]
# EL:      addiu $2, $sp, 8 # encoding: [0x02,0x02]
addu $2, $sp, 2
# EB:      addiu $2, $sp, 2 # encoding: [0xf0,0x00,0x02,0x02]
# EL:      addiu $2, $sp, 2 # encoding: [0x00,0xf0,0x02,0x02]
addu $2, $pc, 8
# EB:      addiu $2, $pc, 8 # encoding: [0x0a,0x02]
# EL:      addiu $2, $pc, 8 # encoding: [0x02,0x0a]
la $2, 8
# EB:      addiu $2, $pc, 8 # encoding: [0x0a,0x02]
# EL:      addiu $2, $pc, 8 # encoding: [0x02,0x0a]
la $2, sym
# EB:      addiu $2, $pc, sym # encoding: [0xf0,0x00,0x0a,0b000AAAAA]
# EB-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC16
# EL:      addiu $2, $pc, sym # encoding: [0x00,0xf0,0b000AAAAA,0x0a]
# EL-NEXT: # fixup A - offset: 0, value: sym, kind: fixup_MIPS16_PC16
sll $2, $3
# EB:      sllv $2, $3 # encoding: [0xeb,0x44]
# EL:      sllv $2, $3 # encoding: [0x44,0xeb]
sra $2, $3
# EB:      srav $2, $3 # encoding: [0xeb,0x47]
# EL:      srav $2, $3 # encoding: [0x47,0xeb]
srl $2, $3
# EB:      srlv $2, $3 # encoding: [0xeb,0x46]
# EL:      srlv $2, $3 # encoding: [0x46,0xeb]
cmp $2, 8
# EB:      cmpi $2, 8 # encoding: [0x72,0x08]
# EL:      cmpi $2, 8 # encoding: [0x08,0x72]
cmp $2, 1000
# EB:      cmpi $2, 1000 # encoding: [0xf3,0xe0,0x72,0x08]
# EL:      cmpi $2, 1000 # encoding: [0xe0,0xf3,0x08,0x72]
slt $2, 8
# EB:      slti $2, 8 # encoding: [0x52,0x08]
# EL:      slti $2, 8 # encoding: [0x08,0x52]
slt $2, 1000
# EB:      slti $2, 1000 # encoding: [0xf3,0xe0,0x52,0x08]
# EL:      slti $2, 1000 # encoding: [0xe0,0xf3,0x08,0x52]
sltu $2, 8
# EB:      sltiu $2, 8 # encoding: [0x5a,0x08]
# EL:      sltiu $2, 8 # encoding: [0x08,0x5a]
sltu $2, 1000
# EB:      sltiu $2, 1000 # encoding: [0xf3,0xe0,0x5a,0x08]
# EL:      sltiu $2, 1000 # encoding: [0xe0,0xf3,0x08,0x5a]
rem $zero, $2, $3
# EB:      div $zero, $2, $3 # encoding: [0xea,0x7a]
# EL:      div $zero, $2, $3 # encoding: [0x7a,0xea]
remu $zero, $2, $3
# EB:      divu $zero, $2, $3 # encoding: [0xea,0x7b]
# EL:      divu $zero, $2, $3 # encoding: [0x7b,0xea]
.set noreorder
j $2
# EB:      jr $2 # encoding: [0xea,0x00]
# EL:      jr $2 # encoding: [0x00,0xea]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
j $ra
# EB:      jr $ra # encoding: [0xe8,0x20]
# EL:      jr $ra # encoding: [0x20,0xe8]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jal $2
# EB:      jalr $2 # encoding: [0xea,0x40]
# EL:      jalr $2 # encoding: [0x40,0xea]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
jal $ra, $2
# EB:      jalr $2 # encoding: [0xea,0x40]
# EL:      jalr $2 # encoding: [0x40,0xea]
nop
# EB:      nop # encoding: [0x65,0x00]
# EL:      nop # encoding: [0x00,0x65]
.set reorder
