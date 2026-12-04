# RUN: not llvm-mc -triple=mips -mcpu=mips32r2 -mattr=+mips16 -filetype=obj \
# RUN:   -o /dev/null < %s 2> %t
# RUN: FileCheck %s < %t

# Instructions which are invalid.

$label:
  nop 4                   # CHECK: :[[@LINE]]:7: error: invalid operand for instruction
  nop $4                  # CHECK: :[[@LINE]]:7: error: invalid operand for instruction
  nop $label              # CHECK: :[[@LINE]]:7: error: invalid operand for instruction

## Out of range immediates.
  li $2, 65536            # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  li $2, -1               # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  cmpi $2, 65536          # CHECK: :[[@LINE]]:12: error: expected 16-bit unsigned immediate
  slti $2, 32768          # CHECK: :[[@LINE]]:12: error: expected 16-bit signed immediate
  sll $2, $3, 32          # CHECK: :[[@LINE]]:15: error: expected 5-bit unsigned immediate
  srl $2, $3, -1          # CHECK: :[[@LINE]]:15: error: expected 5-bit unsigned immediate
  sw $2, 32768($sp)       # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  bteqz 65536             # CHECK: :[[@LINE]]:9: error: branch target out of range
  break 64                # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  sdbbp -1                # CHECK: :[[@LINE]]:9: error: expected 6-bit unsigned immediate

## The MIPS16 registers are $2-$7, $16 and $17.
  addiu $8, $3, 4         # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  lw $2, 0($8)            # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  beqz $8, 8              # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  move $8, $9             # CHECK: :[[@LINE]]:3: error: invalid operand for instruction
  jr $8                   # CHECK: :[[@LINE]]:3: error: invalid operand for instruction

## A symbol needs a relocation operator.
  lw $2, sym($3)          # CHECK: :[[@LINE]]:10: error: expected an immediate

## save and restore.
  save 4                  # CHECK: :[[@LINE]]:8: error: frame size must be a multiple of 8 in range 0 .. 2040
  save 2048               # CHECK: :[[@LINE]]:8: error: frame size must be a multiple of 8 in range 0 .. 2040
  save $8, 32             # CHECK: :[[@LINE]]:8: error: invalid register for save
  save $5, 32             # CHECK: :[[@LINE]]:3: error: invalid argument or static register list
  save $4, 32, $4         # CHECK: :[[@LINE]]:3: error: register saved as both argument and static
  save $16, $19, 32       # CHECK: :[[@LINE]]:3: error: invalid static register list
  restore $4, 32          # CHECK: :[[@LINE]]:3: error: restore does not restore arguments
  save 32, 32             # CHECK: :[[@LINE]]:12: error: frame size specified twice
  save $ra 32             # CHECK: :[[@LINE]]:12: error: unexpected token in argument list
