; RUN: llc -mtriple=mipsel-linux-gnu -mattr=mips16 -relocation-model=static \
; RUN:     < %s | FileCheck %s --implicit-check-not=__fn_stub_vf \
; RUN:     --implicit-check-not=__call_stub_fp_vext

; O32 passes all the arguments of a variadic function in GPRs, the named
; floating-point ones too. A MIPS16 function stub that moved such an
; argument from $f12 and $f13 into $4 and $5 overwrote the value that a
; MIPS32 caller had put there, so variadic functions get no stub, and calls
; to them need no call stub either.

@x = global double 0.0

define void @nvf(double %d) {
  store double %d, ptr @x
  ret void
}

define void @vf(double %d, ...) {
  store double %d, ptr @x
  ret void
}

declare void @nvext(double)
declare void @vext(double, ...)

define void @caller() {
  call void @nvext(double 1.0)
  call void (double, ...) @vext(double 1.0, i32 2)
  ret void
}

; CHECK-LABEL: nvf:
; CHECK-LABEL: vf:
; CHECK-LABEL: caller:
; CHECK:         jal nvext
; CHECK:         jal vext
; CHECK-LABEL: __fn_stub_nvf:
; CHECK:         mfc1 $4, $f12
; CHECK:         mfc1 $5, $f13
; CHECK-LABEL: __call_stub_fp_nvext:
; CHECK:         mtc1 $4, $f12
; CHECK:         mtc1 $5, $f13
