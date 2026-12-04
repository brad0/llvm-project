## MIPS16 and MIPS32 functions can be in the same object. Like GNU objdump,
## pick the instruction set for each symbol from STO_MIPS16.

# RUN: llvm-mc -triple=mips-linux-gnu -filetype=obj %s -o %t.eb.o
# RUN: llvm-objdump -d --no-show-raw-insn %t.eb.o | FileCheck %s
# RUN: llvm-mc -triple=mipsel-linux-gnu -filetype=obj %s -o %t.el.o
# RUN: llvm-objdump -d --no-show-raw-insn %t.el.o | FileCheck %s

# CHECK:      <m32>:
# CHECK-NEXT:   0: jr $ra
# CHECK-NEXT:   4: addiu $2, $zero, 0x1
# CHECK-EMPTY:
# CHECK-NEXT: <m16>:
# CHECK-NEXT:   8: li $2, 0x1
# CHECK-NEXT:   a: jrc $ra
# CHECK-EMPTY:
# CHECK-NEXT: <local16>:
# CHECK-NEXT:   c: li $3, 0x2
# CHECK-NEXT:   e: jrc $ra
# CHECK-EMPTY:
# CHECK-NEXT: <m32b>:
# CHECK-NEXT:  10: jr $ra
# CHECK-NEXT:  14: addiu $2, $zero, 0x3

## --mattr=+mips16 or --mattr=-mips16 picks one instruction set for all code.
# RUN: llvm-objdump -d --no-show-raw-insn --mattr=-mips16 %t.eb.o \
# RUN:   | FileCheck %s --check-prefix=NO16
# RUN: llvm-objdump -d --no-show-raw-insn --mattr=+mips16 %t.eb.o \
# RUN:   | FileCheck %s --check-prefix=ALL16

# NO16:      <m16>:
# NO16-NEXT:   8: <unknown>
# ALL16:     <m32>:
# ALL16-NEXT:  0: addiu $3, $sp, 0x380

	.set	noreorder
	.text
	.globl	m32
	.type	m32,@function
m32:
	jr	$ra
	addiu	$2, $zero, 1

	.set	mips16
	.globl	m16
	.type	m16,@function
m16:
	li	$2, 1
	jrc	$ra
local16:
	li	$3, 2
	jrc	$ra

	.set	nomips16
	.globl	m32b
	.type	m32b,@function
m32b:
	jr	$ra
	addiu	$2, $zero, 3
