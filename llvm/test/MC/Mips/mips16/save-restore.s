# RUN: llvm-mc -triple=mips -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=EB
# RUN: llvm-mc -triple=mipsel -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=EL

## MIPS16e save and restore. The registers and the frame size can be in any
## order; they are printed in the order of the encoding.

## The 16-bit form saves and restores $ra, $16 and $17 with a frame of 8 to
## 128 bytes.
save 8
# EB:      save 8 # encoding: [0x64,0x81]
# EL:      save 8 # encoding: [0x81,0x64]
save $ra, 32
# EB:      save $ra, 32 # encoding: [0x64,0xc4]
# EL:      save $ra, 32 # encoding: [0xc4,0x64]
save $ra, $16, $17, 128
# EB:      save $ra, $16, $17, 128 # encoding: [0x64,0xf0]
# EL:      save $ra, $16, $17, 128 # encoding: [0xf0,0x64]
save $16, $17, $ra, 128
# EB:      save $ra, $16, $17, 128 # encoding: [0x64,0xf0]
# EL:      save $ra, $16, $17, 128 # encoding: [0xf0,0x64]
restore $ra, $s0-$s1, 128
# EB:      restore $ra, $16, $17, 128 # encoding: [0x64,0x70]
# EL:      restore $ra, $16, $17, 128 # encoding: [0x70,0x64]

## The others are extended.
save 0
# EB:      save 0 # encoding: [0xf0,0x00,0x64,0x80]
# EL:      save 0 # encoding: [0x00,0xf0,0x80,0x64]
save 136
# EB:      save 136 # encoding: [0xf0,0x10,0x64,0x81]
# EL:      save 136 # encoding: [0x10,0xf0,0x81,0x64]
save $ra, 2040
# EB:      save $ra, 2040 # encoding: [0xf0,0xf0,0x64,0xcf]
# EL:      save $ra, 2040 # encoding: [0xf0,0xf0,0xcf,0x64]
save $ra, $16-$18, 32
# EB:      save $ra, $16, $17, $18, 32 # encoding: [0xf1,0x00,0x64,0xf4]
# EL:      save $ra, $16, $17, $18, 32 # encoding: [0x00,0xf1,0xf4,0x64]
save $ra, $16-$23, $30, 32
# EB:      save $ra, $16, $17, $18, $19, $20, $21, $22, $23, $fp, 32 # encoding: [0xf7,0x00,0x64,0xf4]
# EL:      save $ra, $16, $17, $18, $19, $20, $21, $22, $23, $fp, 32 # encoding: [0x00,0xf7,0xf4,0x64]
save $16-$30, 32
# EB:      save $16, $17, $18, $19, $20, $21, $22, $23, $fp, 32 # encoding: [0xf7,0x00,0x64,0xb4]
# EL:      save $16, $17, $18, $19, $20, $21, $22, $23, $fp, 32 # encoding: [0x00,0xf7,0xb4,0x64]

## $4-$7 before the frame size are arguments, after it they are statics.
save $4, 32
# EB:      save $4, 32 # encoding: [0xf0,0x04,0x64,0x84]
# EL:      save $4, 32 # encoding: [0x04,0xf0,0x84,0x64]
save $4-$7, 32
# EB:      save $4, $5, $6, $7, 32 # encoding: [0xf0,0x0e,0x64,0x84]
# EL:      save $4, $5, $6, $7, 32 # encoding: [0x0e,0xf0,0x84,0x64]
save $a0, $a1, 32, $a3
# EB:      save $4, $5, 32, $7 # encoding: [0xf0,0x09,0x64,0x84]
# EL:      save $4, $5, 32, $7 # encoding: [0x09,0xf0,0x84,0x64]
save 32, $4-$7
# EB:      save 32, $4, $5, $6, $7 # encoding: [0xf0,0x0b,0x64,0x84]
# EL:      save 32, $4, $5, $6, $7 # encoding: [0x0b,0xf0,0x84,0x64]
save $4-$6, 32, $7
# EB:      save $4, $5, $6, 32, $7 # encoding: [0xf0,0x0d,0x64,0x84]
# EL:      save $4, $5, $6, 32, $7 # encoding: [0x0d,0xf0,0x84,0x64]
restore 32, $5-$7
# EB:      restore 32, $5, $6, $7 # encoding: [0xf0,0x03,0x64,0x04]
# EL:      restore 32, $5, $6, $7 # encoding: [0x03,0xf0,0x04,0x64]
restore $ra, $16-$23, $30, 2040, $5-$7
# EB:      restore $ra, $16, $17, $18, $19, $20, $21, $22, $23, $fp, 2040, $5, $6, $7 # encoding: [0xf7,0xf3,0x64,0x7f]
# EL:      restore $ra, $16, $17, $18, $19, $20, $21, $22, $23, $fp, 2040, $5, $6, $7 # encoding: [0xf3,0xf7,0x7f,0x64]
