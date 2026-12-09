; Only the 32-bit EABI with single-float or soft-float is supported, and
; without position-independent code, MIPS16 or microMIPS.

; RUN: not llc -mtriple=mipsel-elf -mcpu=mips2 -target-abi eabi < %s 2>&1 \
; RUN:   | FileCheck %s --check-prefix=DOUBLE
; RUN: not llc -mtriple=mipsel-elf -mcpu=mips3 -target-abi eabi \
; RUN:   -mattr=+single-float < %s 2>&1 | FileCheck %s --check-prefix=GP64
; RUN: not llc -mtriple=mips64el-elf -mcpu=mips64 -target-abi eabi \
; RUN:   -mattr=+single-float < %s 2>&1 | FileCheck %s --check-prefix=GP64
; RUN: not llc -mtriple=mipsel-elf -mcpu=mips2 -target-abi eabi \
; RUN:   -mattr=+single-float -relocation-model=pic < %s 2>&1 \
; RUN:   | FileCheck %s --check-prefix=PIC
; RUN: not llc -mtriple=mipsel-elf -mcpu=mips32r2 -target-abi eabi \
; RUN:   -mattr=+soft-float,+micromips < %s 2>&1 \
; RUN:   | FileCheck %s --check-prefix=COMPRESSED
; RUN: not llc -mtriple=mipsel-elf -mcpu=mips32r2 -target-abi eabi \
; RUN:   -mattr=+soft-float,+mips16 < %s 2>&1 \
; RUN:   | FileCheck %s --check-prefix=COMPRESSED
; RUN: not llc -mtriple=mipsel-elf -mcpu=mips32r2 -target-abi eabi \
; RUN:   -mattr=+single-float,+fpxx < %s 2>&1 | FileCheck %s --check-prefix=FPXX
; RUN: not llc -mtriple=mipsel-elf -mcpu=mips32r2 -target-abi eabi \
; RUN:   -mattr=+single-float,+nooddspreg < %s 2>&1 \
; RUN:   | FileCheck %s --check-prefix=NOODDSPREG

; DOUBLE: LLVM ERROR: the EABI is only supported with single-float or soft-float
; GP64: LLVM ERROR: the EABI is only supported for 32-bit MIPS
; PIC: LLVM ERROR: position-independent code is not supported with the EABI
; COMPRESSED: LLVM ERROR: MIPS16 and microMIPS are not supported with the EABI
; FPXX: LLVM ERROR: FPXX is not permitted for the EABI.
; NOODDSPREG: LLVM ERROR: -mattr=+nooddspreg requires the O32 ABI.

define void @f() {
  ret void
}
