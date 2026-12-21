# REQUIRES: mips
## j, jal and jalx keep the upper bits of the address of the delay slot, so the
## target must be in the same 256 MiB region (128 MiB for a microMIPS j or jal
## to microMIPS code).

# RUN: rm -rf %t && split-file %s %t && cd %t
# RUN: llvm-mc -filetype=obj -triple=mips -mcpu=mips32r2 mips.s -o mips.o
# RUN: llvm-mc -filetype=obj -triple=mipsel -mcpu=mips32r2 micro.s -o micro.o
# RUN: llvm-mc -filetype=obj -triple=mips64 -mcpu=mips64r2 mips.s -o mips64.o
# RUN: llvm-mc -filetype=obj -triple=mips -mcpu=mips32r2 weak.s -o weak.o

## The target is in the same region.
# RUN: ld.lld -Ttext=0x0ff00000 --defsym=far=0x0ffffff0 mips.o -o out
# RUN: llvm-objdump -d --no-show-raw-insn out | FileCheck %s --check-prefix=SAME
# SAME: jal 0xffffff0

## The target is in the next region.
# RUN: not ld.lld -Ttext=0x0ff00000 --defsym=far=0x10000000 mips.o -o /dev/null 2>&1 | \
# RUN:   FileCheck %s --check-prefix=NEXT
# NEXT: error: mips.o:(.text+0x0): relocation R_MIPS_26 out of range: 268435456 is not in [0, 268435455]; references 'far'

## The region is that of the delay slot, not of the jump.
# RUN: ld.lld -Ttext=0x0ffffffc --defsym=far=0x10000010 mips.o -o out
# RUN: not ld.lld -Ttext=0x0ffffffc --defsym=far=0x0ffffff0 mips.o -o /dev/null 2>&1 | \
# RUN:   FileCheck %s --check-prefix=SLOT
# SLOT: error: mips.o:(.text+0x0): relocation R_MIPS_26 out of range: 268435440 is not in [268435456, 536870911]; references 'far'

## A jalx to microMIPS code also has a 256 MiB region.
# RUN: ld.lld -Ttext=0x0ff00000 --defsym=far=0x0ffffff1 mips.o -o out
# RUN: not ld.lld -Ttext=0x0ff00000 --defsym=far=0x10000001 mips.o -o /dev/null 2>&1 | \
# RUN:   FileCheck %s --check-prefix=NEXT

## N64.
# RUN: ld.lld -Ttext=0x120000000 --defsym=far=0x12ffffff0 mips64.o -o out
# RUN: not ld.lld -Ttext=0x120000000 --defsym=far=0x130000000 mips64.o -o /dev/null 2>&1 | \
# RUN:   FileCheck %s --check-prefix=N64
# N64: error: mips64.o:(.text+0x0): relocation R_MIPS_26 out of range: 5100273664 is not in [4831838208, 5100273663]; references 'far'

## A microMIPS jal to microMIPS code has a 128 MiB region.
# RUN: ld.lld -Ttext=0x07ffff00 --defsym=far=0x07fffff1 micro.o -o out
# RUN: not ld.lld -Ttext=0x07ffff00 --defsym=far=0x08000001 micro.o -o /dev/null 2>&1 | \
# RUN:   FileCheck %s --check-prefix=MICRO
# MICRO: error: micro.o:(.text+0x0): relocation R_MICROMIPS_26_S1 out of range: 134217728 is not in [0, 134217727]; references 'far'

## A microMIPS jal to MIPS code becomes jalx, which has a 256 MiB region.
# RUN: ld.lld -Ttext=0x07ffff00 --defsym=far=0x08000000 micro.o -o out

## A jump to an undefined weak symbol is not checked.
# RUN: ld.lld -Ttext=0x80000000 weak.o -o out
# RUN: llvm-objdump -d --no-show-raw-insn out | FileCheck %s --check-prefix=WEAK
# WEAK: jal 0x0

#--- mips.s
.set noreorder
.globl __start
__start:
  jal far
  nop

#--- micro.s
.set micromips
.set noreorder
.globl __start
__start:
  jal far
  nop

#--- weak.s
.set noreorder
.weak far
.globl __start
__start:
  jal far
  nop
