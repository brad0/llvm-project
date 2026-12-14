; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -mattr=+micromips,+fp64 \
; RUN:     -verify-machineinstrs -asm-show-inst < %s | FileCheck %s
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -mattr=+micromips,+fp64 \
; RUN:     -verify-machineinstrs -filetype=obj -o - %s \
; RUN:   | llvm-objdump --no-print-imm-hex --mattr=+fp64 -d - \
; RUN:   | FileCheck %s --check-prefix=OBJ

;; A select of an f64 in 64-bit FPRs on an integer condition must use the
;; microMIPS movz.d and movn.d for 64-bit FPRs.

define double @sel_eq(i32 %x, double %c, double %d) {
; CHECK-LABEL: sel_eq:
; CHECK:       movz.d $f0, $f1, $4 # <MCInst #{{[0-9]+}} MOVZ_I_D64_MM
; OBJ-LABEL:   <sel_eq>:
; OBJ:         81 54 78 01 {{.*}}movz.d $f0, $f1, $4
  %c1 = icmp eq i32 %x, 0
  %s = select i1 %c1, double %c, double %d
  ret double %s
}

define double @sel_ne(i32 %x, double %c, double %d) {
; CHECK-LABEL: sel_ne:
; CHECK:       movn.d $f0, $f1, $4 # <MCInst #{{[0-9]+}} MOVN_I_D64_MM
; OBJ-LABEL:   <sel_ne>:
; OBJ:         81 54 38 01 {{.*}}movn.d $f0, $f1, $4
  %c1 = icmp ne i32 %x, 0
  %s = select i1 %c1, double %c, double %d
  ret double %s
}
