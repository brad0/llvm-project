; Check the module-level output for the 32-bit EABI: no abicalls, the
; .mdebug.eabi32 and .gcc_compiled_long32 sections that GCC emits, and the
; EF_MIPS_ABI_EABI32 ELF header flag.

; RUN: llc -mtriple=mipsel-elf -mcpu=mips2 -target-abi eabi -mattr=+single-float \
; RUN:   < %s | FileCheck %s --check-prefixes=ASM,ASM-SINGLE
; RUN: llc -mtriple=mipsel-elf -mcpu=mips2 -target-abi eabi -mattr=+soft-float \
; RUN:   < %s | FileCheck %s --check-prefixes=ASM,ASM-SOFT
; RUN: llc -mtriple=mipsel-elf -mcpu=mips2 -target-abi eabi -mattr=+single-float \
; RUN:   -filetype=obj < %s | llvm-readelf -h -S -A - \
; RUN:   | FileCheck %s --check-prefixes=OBJ,OBJ-SINGLE
; RUN: llc -mtriple=mips-elf -mcpu=mips32r2 -target-abi eabi -mattr=+soft-float \
; RUN:   -filetype=obj < %s | llvm-readelf -h -S -A - \
; RUN:   | FileCheck %s --check-prefixes=OBJ,OBJ-SOFT

; ASM-NOT:        .abicalls
; ASM-NOT:        .option pic0
; ASM:            .section .mdebug.eabi32,"",@progbits
; ASM-NEXT:       .section .gcc_compiled_long32,"",@progbits
; ASM-SINGLE-NOT: .module
; ASM-SOFT:       .module softfloat
; ASM-NOT:        .abicalls
; ASM:            .ent f
; ASM:            jal g

; OBJ-SINGLE:     Flags: 0x10003001, noreorder, eabi32, mips2
; OBJ-SOFT:       Flags: 0x70003001, noreorder, eabi32, mips32r2
; OBJ:            .mdebug.eabi32
; OBJ-NEXT:       .gcc_compiled_long32
; OBJ-SINGLE:     FP ABI: Hard float (single precision)
; OBJ-SOFT:       FP ABI: Soft float

declare void @g()

define void @f() {
  call void @g()
  ret void
}
