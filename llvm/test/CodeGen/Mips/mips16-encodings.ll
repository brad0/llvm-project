; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s
; RUN: llc -O0 -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s --check-prefix=O0

;; Encodings of MIPS16 instructions, checked against the MIPS16e
;; specification.

; CHECK-LABEL: loads:
; CHECK: lh $2, 2($4)    # encoding: [0xf0,0x00,0x8c,0x42]
; CHECK: lb $3, 0($4)    # encoding: [0xf0,0x00,0x84,0x60]
; CHECK: lhu $3, 0($5)   # encoding: [0xf0,0x00,0xad,0x60]
; CHECK: lw $3, 4($5)    # encoding: [0xf0,0x00,0x9d,0x64]
; CHECK: sw $2, 0($5)    # encoding: [0xf0,0x00,0xdd,0x40]
; CHECK: jrc $ra         # encoding: [0xe8,0xa0]
define i32 @loads(ptr %p, ptr %q) "mips16" {
  %a = load i8, ptr %p
  %b = sext i8 %a to i32
  %c = getelementptr i8, ptr %p, i32 2
  %d = load i16, ptr %c
  %e = sext i16 %d to i32
  %f = load i16, ptr %q
  %g = zext i16 %f to i32
  %h = getelementptr i8, ptr %q, i32 4
  %i = load i32, ptr %h
  %s1 = add i32 %b, %e
  %s2 = add i32 %s1, %g
  %s3 = sub i32 %s2, %i
  store i32 %s3, ptr %q
  ret i32 %s3
}

; CHECK-LABEL: neg:
; CHECK: neg $2, $4      # encoding: [0xea,0x8b]
define i32 @neg(i32 %x) "mips16" {
  %n = sub i32 0, %x
  ret i32 %n
}

; CHECK-LABEL: frame:
; CHECK: move $16, $5    # encoding: [0x67,0x05]
; CHECK: addiu $4, $sp, 16 # encoding: [0xf0,0x00,0x04,0x10]
; CHECK: move $25, $2    # encoding: [0x65,0x3a]
; CHECK: jalrc $2        # encoding: [0xea,0xc0]
; CHECK: lw $2, 16($sp)  # encoding: [0xf0,0x00,0x92,0x10]

; O0-LABEL: frame:
; O0: sw $5, 16($sp)
; O0-NEXT: # encoding: [0xf0,0x00,0xd5,0x10]
; O0: lw $5, 16($sp)
; O0-NEXT: # encoding: [0xf0,0x00,0x95,0x10]
define i32 @frame(ptr %fp, i32 %v) "mips16" {
  %x = alloca [4 x i32]
  call void %fp(ptr %x)
  %l = load i32, ptr %x
  %r = add i32 %l, %v
  ret i32 %r
}

; CHECK-LABEL: dyn:
; CHECK: move $16, $sp   # encoding: [0x67,0x1d]
; CHECK: move $sp, $4    # encoding: [0x65,0xbc]
; CHECK: addiu $sp, -16 # 16 bit inst
; CHECK-NEXT: # encoding: [0x63,0xfe]
; CHECK: addiu $sp, 16 # 16 bit inst
; CHECK-NEXT: # encoding: [0x63,0x02]
define void @dyn(i32 %sz, ptr %fp) "mips16" {
  %a = alloca i32, i32 %sz
  call void %fp(ptr %a)
  ret void
}

;; The variable shifts shift ry by rx: the value goes in bits 7-5.
; CHECK-LABEL: shifts:
; CHECK: sllv $2, $5     # encoding: [0xed,0x44]
; CHECK: srav $2, $5     # encoding: [0xed,0x47]
; CHECK: srlv $2, $5     # encoding: [0xed,0x46]
define i32 @shifts(i32 %x, i32 %n) "mips16" {
  %a = shl i32 %x, %n
  %b = ashr i32 %a, %n
  %c = lshr i32 %b, %n
  ret i32 %c
}

;; The extended I8 instructions use the I8 major opcode (01100).
; CHECK-LABEL: bigframe:
; CHECK: addiu $sp, -2984 # encoding: [0xf4,0x5e,0x63,0x18]
; CHECK: addiu $sp, 2984 # encoding: [0xf3,0xa1,0x63,0x08]
define void @bigframe(ptr %f) "mips16" {
  %a = alloca [5000 x i8]
  call void %f(ptr %a)
  ret void
}

; CHECK-LABEL: farbr:
; CHECK: btnez {{\$BB[0-9]+_1}} # encoding: [0xf0,0x00,0x61,0b000AAAAA]
define void @farbr(ptr %p, i32 %b) "mips16" {
entry:
  br label %loop
loop:
  call void asm sideeffect ".space 1000", ""()
  %v = load volatile i32, ptr %p
  %c = icmp slt i32 %v, %b
  br i1 %c, label %loop, label %exit
exit:
  ret void
}
