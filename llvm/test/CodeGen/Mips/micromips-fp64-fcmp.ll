; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -mattr=+micromips,+fp64 \
; RUN:     -verify-machineinstrs -asm-show-inst < %s | FileCheck %s
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -mattr=+micromips,+fp64 \
; RUN:     -verify-machineinstrs -filetype=obj -o - %s \
; RUN:   | llvm-objdump --no-print-imm-hex -d - \
; RUN:   | FileCheck %s --check-prefix=OBJ

;; An f64 compare in 64-bit FPRs must use the microMIPS c.cond.d for 64-bit
;; FPRs, not the one for 32-bit FPR pairs.

define i32 @f(double %a, double %b) {
; CHECK-LABEL: f:
; CHECK:       c.olt.d $f12, $f14 # <MCInst #{{[0-9]+}} FCMP_D64_MM
; OBJ-LABEL:   <f>:
; OBJ:         cc 55 3c 05 {{.*}}c.olt.d $f12, $f14
  %c = fcmp olt double %a, %b
  br i1 %c, label %t, label %e
t:
  ret i32 1
e:
  ret i32 2
}
