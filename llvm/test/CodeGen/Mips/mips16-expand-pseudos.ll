; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s
; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -mips16-constant-islands=false < %s | FileCheck %s --check-prefix=NOCI
; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -mips16-constant-islands=false -function-sections -filetype=obj %s \
; RUN:   -o - | llvm-objdump -s -j .text.k - | FileCheck %s --check-prefix=OBJ

;; MIPS16 pseudos that stand for more than one instruction are expanded
;; before they are emitted, so that each one is encoded.

; CHECK-LABEL: mul:
; CHECK:      mult $4, $5 # encoding: [0xec,0xb8]
; CHECK-NEXT: mflo $2     # encoding: [0xea,0x12]
define i32 @mul(i32 %a, i32 %b) "mips16" {
  %r = mul i32 %a, %b
  ret i32 %r
}

; CHECK-LABEL: mulhu:
; CHECK:      multu $4, $5 # encoding: [0xec,0xb9]
; CHECK-NEXT: mfhi $2      # encoding: [0xea,0x10]
define i32 @mulhu(i32 %a, i32 %b) "mips16" {
  %x = zext i32 %a to i64
  %y = zext i32 %b to i64
  %m = mul i64 %x, %y
  %h = lshr i64 %m, 32
  %r = trunc i64 %h to i32
  ret i32 %r
}

; CHECK-LABEL: ult:
; CHECK:      sltu $4, $5  # encoding: [0xec,0xa3]
; CHECK-NEXT: move $2, $24 # encoding: [0x67,0x58]
define i32 @ult(i32 %a, i32 %b) "mips16" {
  %c = icmp ult i32 %a, %b
  %r = zext i1 %c to i32
  ret i32 %r
}

;; Without the constant islands pass, a 32-bit constant is loaded from right
;; after the lw, and a b skips it:
;; 0x0: b201      lw $2, $tmp0  (0x0 + 1 * 4 = 0x4)
;; 0x2: 1002      b $tmp1       (0x4 + 2 * 2 = 0x8)
;; 0x4: 401874d1  .4byte 1075344593
; NOCI-LABEL: k:
; NOCI:      lw $2, $[[C:tmp[0-9]+]] # 16 bit inst
; NOCI-NEXT: b $[[A:tmp[0-9]+]] # 16 bit inst
; NOCI:      $[[C]]:
; NOCI-NEXT: .4byte 1075344593
; NOCI-NEXT: $[[A]]:
; OBJ: 0000 b2011002 401874d1
define i32 @k() "mips16" {
  ret i32 1075344593
}
