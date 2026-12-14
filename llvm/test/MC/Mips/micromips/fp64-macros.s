# RUN: llvm-mc %s -triple=mips -mcpu=mips32r2 -mattr=+micromips,+fp64 \
# RUN:   -show-encoding -show-inst | FileCheck %s

## The li.d and trunc.w.d macros must use the microMIPS instructions for 64-bit
## FPRs.

li.d $f4, 1.1
# CHECK:      lui $1, %hi($tmp0) # encoding: [0x41,0xa1,A,A]
# CHECK:      ldc1 $f4, %lo($tmp0)($1) # encoding: [0xbc,0x81,A,A]
# CHECK-NEXT: # fixup A - offset: 0, value: %lo($tmp0), kind: fixup_MICROMIPS_LO16
# CHECK-NEXT: # <MCInst #{{[0-9]+}} LDC1_MM_D64

trunc.w.d $f0, $f2, $4
# CHECK:      trunc.w.d $f0, $f2 # encoding: [0x54,0x02,0x6b,0x3b]
# CHECK-NEXT: # <MCInst #{{[0-9]+}} TRUNC_W_D64_MM
