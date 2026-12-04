# RUN: llvm-mc -triple=mips -mcpu=mips32r2 -mattr=+mips16 -show-encoding < %s \
# RUN:   | FileCheck %s

## With .set reorder, the MIPS16 jumps with a delay slot get a MIPS16 nop
## (move $0, $16) after them. The compact jumps and the branches have no
## delay slot.

# CHECK:      .set noreorder
# CHECK-NEXT: jal foo
# CHECK-NEXT: # fixup A
# CHECK-NEXT: nop # encoding: [0x65,0x00]
# CHECK-NEXT: .set reorder
# CHECK-NEXT: .set noreorder
# CHECK-NEXT: jalx foo
# CHECK-NEXT: # fixup A
# CHECK-NEXT: nop # encoding: [0x65,0x00]
# CHECK-NEXT: .set reorder
# CHECK-NEXT: .set noreorder
# CHECK-NEXT: jalr $2 # encoding: [0xea,0x40]
# CHECK-NEXT: nop # encoding: [0x65,0x00]
# CHECK-NEXT: .set reorder
# CHECK-NEXT: .set noreorder
# CHECK-NEXT: jr $2 # encoding: [0xea,0x00]
# CHECK-NEXT: nop # encoding: [0x65,0x00]
# CHECK-NEXT: .set reorder
# CHECK-NEXT: .set noreorder
# CHECK-NEXT: jr $ra # encoding: [0xe8,0x20]
# CHECK-NEXT: nop # encoding: [0x65,0x00]
# CHECK-NEXT: .set reorder
# CHECK-NEXT: jalrc $2 # encoding: [0xea,0xc0]
# CHECK-NEXT: jrc $ra # encoding: [0xe8,0xa0]
# CHECK-NEXT: b 8 # encoding: [0x10,0x04]
# CHECK-NEXT: nop # encoding: [0x65,0x00]

  jal foo
  jalx foo
  jalr $2
  jr $2
  jr $ra
  jalrc $2
  jrc $ra
  b 8
  nop
