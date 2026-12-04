; RUN: llc -mtriple=mips-linux-gnu -mcpu=mips32r2 -relocation-model=static \
; RUN:   -filetype=obj %s -o %t-static.o
; RUN: llvm-readobj -r %t-static.o | FileCheck %s --check-prefix=STATIC-REL
; RUN: llvm-objdump -s -j .text %t-static.o | FileCheck %s --check-prefix=STATIC
; RUN: llc -mtriple=mips-linux-gnu -mcpu=mips32r2 -relocation-model=pic \
; RUN:   -filetype=obj %s -o %t-pic.o
; RUN: llvm-readobj -r %t-pic.o | FileCheck %s --check-prefix=PIC-REL
; RUN: llvm-objdump -s -j .text %t-pic.o | FileCheck %s --check-prefix=PIC
; RUN: llc -mtriple=mips-linux-gnu -mcpu=mips32r2 -relocation-model=pic < %s \
; RUN:   | FileCheck %s --check-prefix=PIC-ASM

;; MIPS16 code uses the R_MIPS16_* relocations, which apply to the split
;; 16-bit immediate of an extended instruction, and R_MIPS16_26 for jal,
;; which is followed by a 16-bit nop.

; STATIC-REL:      Section ({{.*}}) .rel.text {
; STATIC-REL-NEXT:   0x2 R_MIPS16_26 ext
; STATIC-REL-NEXT:   0x8 R_MIPS16_HI16 g
; STATIC-REL-NEXT:   0x10 R_MIPS16_LO16 g
; STATIC-REL-NEXT: }

;; 0x02: 1800 0000  jal ext
;; 0x06: 6500       nop
;; 0x08: f000 6a00  li $2, %hi(g)
;; 0x10: f000 4a00  addiu $2, %lo(g)
; STATIC: 0000 64c31800 00006500 f0006a00

;; The global base register is set up with the MIPS16 sequence only, not
;; also with the MIPS32 lui/addiu.
; PIC-ASM-LABEL: f:
; PIC-ASM-NOT:   lui
; PIC-ASM:       li $2, %hi(_gp_disp)
; PIC-ASM-NEXT:  addiu $3, $pc, %lo(_gp_disp)

; PIC-REL:      Section ({{.*}}) .rel.text {
; PIC-REL-NEXT:   0x2 R_MIPS16_HI16 _gp_disp
; PIC-REL-NEXT:   0x6 R_MIPS16_LO16 _gp_disp
; PIC-REL-NEXT:   0x10 R_MIPS16_CALL16 ext
; PIC-REL-NEXT:   0x1A R_MIPS16_GOT16 g
; PIC-REL-NEXT: }

;; 0x10: f000 9840  lw $2, %call16(ext)($16)
;; 0x1a: f000 9840  lw $2, %got(g)($16)
; PIC: 0000 64e3f000 6a00f000 0b00f400 3240e341
; PIC: 0010 f0009840 {{.*}} {{....}}f000 9840{{.*}}

@g = global [4 x i32] zeroinitializer
declare void @ext(i32)

define i32 @f(i32 %x) "mips16" {
  call void @ext(i32 %x)
  %p = getelementptr i32, ptr @g, i32 2
  %v = load i32, ptr %p
  ret i32 %v
}
