; RUN: llc -mtriple=mipsel-linux-gnu -mcpu=mips32r2 -mattr=+noabicalls \
; RUN:   -mgpopt -relocation-model=static -verify-machineinstrs < %s \
; RUN:   | FileCheck %s
; RUN: llc -mtriple=mipsel-linux-gnu -mcpu=mips32r2 -mattr=+noabicalls \
; RUN:   -mgpopt -relocation-model=static -filetype=obj < %s \
; RUN:   | llvm-readobj -r - | FileCheck %s --check-prefix=REL

;; $gp is not a MIPS16 register, so small data is addressed by copying $gp
;; into one first, as GCC does.

; CHECK-LABEL: load:
; CHECK:       move $2, $gp
; CHECK-NEXT:  lw $2, %gp_rel(g)($2)
define i32 @load() "mips16" {
  %v = load i32, ptr @g
  ret i32 %v
}

; CHECK-LABEL: store:
; CHECK:       move $2, $gp
; CHECK-NEXT:  sw $4, %gp_rel(g)($2)
define void @store(i32 %v) "mips16" {
  store i32 %v, ptr @g
  ret void
}

; CHECK-LABEL: loadh:
; CHECK:       move $2, $gp
; CHECK-NEXT:  lh $2, %gp_rel(h)($2)
define i32 @loadh() "mips16" {
  %v = load i16, ptr @h
  %z = sext i16 %v to i32
  ret i32 %z
}

; CHECK-LABEL: addr:
; CHECK:       move $2, $gp
; CHECK-NEXT:  addiu $2, %gp_rel(g)
define ptr @addr() "mips16" {
  ret ptr @g
}

; REL:      Section ({{.*}}) .rel.text {
; REL-NEXT:   0x2 R_MIPS16_GPREL g
; REL-NEXT:   0xA R_MIPS16_GPREL g
; REL-NEXT:   0x12 R_MIPS16_GPREL h
; REL-NEXT:   0x1A R_MIPS16_GPREL g
; REL-NEXT: }

@g = global i32 0
@h = global i16 0
