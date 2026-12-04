; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -filetype=obj %s -o - | llvm-objdump -s -j .text - \
; RUN:   | FileCheck %s --check-prefix=EB
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -filetype=obj %s -o - | llvm-objdump -s -j .text - \
; RUN:   | FileCheck %s --check-prefix=EL

;; A MIPS16 extended instruction is two halfwords, the EXTEND first. On
;; little-endian targets each halfword is little-endian, but the EXTEND
;; halfword still comes first.

;; addiu $4, 1000   = f3e0 4c08
;; li $2, 1000      = f3e0 6a08

; EB: 0000 f3e04c08 f3e06a08
; EL: 0000 e0f3084c e0f3086a

define i32 @f(i32 %x) "mips16" {
  %r = add i32 %x, 1000
  %s = xor i32 %r, 1000
  ret i32 %s
}

;; The stub that calls a hard-float function from MIPS16 code is MIPS32
;; code: its instructions are words, also when MIPS16 is the default.
;;   or $18, $ra, $zero = 03e09025
;;   mtc1 $4, $f12      = 44846000

; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -mattr=+mips16 \
; RUN:   -relocation-model=static -filetype=obj %s -o - \
; RUN:   | llvm-objdump -s -j .mips16.call.fp.__fixunsdfsi - \
; RUN:   | FileCheck %s --check-prefix=STUB

; STUB: 0000 2590e003 00608444

define i32 @g(double %d) {
  %r = fptoui double %d to i32
  ret i32 %r
}
