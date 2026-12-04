; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s

;; MIPS16 save and restore: <|01100|100|s|ra|s0|s1|framesize/8|>, where a
;; framesize of 0 means 128 bytes. The extended form adds xsregs ($18 and
;; up), framesize[7:4] and aregs in the EXTEND halfword.

; CHECK-LABEL: ra_only:
; CHECK:      save $ra, 24 # 16 bit inst
; CHECK-NEXT: # encoding: [0x64,0xc3]
; CHECK:      restore $ra, 24 # 16 bit inst
; CHECK-NEXT: # encoding: [0x64,0x43]
define void @ra_only(ptr %fp) "mips16" {
  call void %fp(ptr null)
  ret void
}

; CHECK-LABEL: s0_s1:
; CHECK:      save $16, $17, $ra, 32 # 16 bit inst
; CHECK-NEXT: # encoding: [0x64,0xf4]
; CHECK:      restore $16, $17, $ra, 32 # 16 bit inst
; CHECK-NEXT: # encoding: [0x64,0x74]
define void @s0_s1(ptr %fp, i32 %a, i32 %b) "mips16" {
  call void %fp(ptr null)
  %x = inttoptr i32 %a to ptr
  call void %fp(ptr %x)
  %y = inttoptr i32 %b to ptr
  call void %fp(ptr %y)
  ret void
}

;; Frames over 128 bytes need the extended form.
; CHECK-LABEL: big:
; CHECK:      save $ra, 280
; CHECK-NEXT: # encoding: [0xf0,0x20,0x64,0xc3]
; CHECK:      restore $ra, 280
; CHECK-NEXT: # encoding: [0xf0,0x20,0x64,0x43]
define void @big(ptr %fp) "mips16" {
  %x = alloca [64 x i32]
  call void %fp(ptr %x)
  ret void
}

;; Saving $18 needs the extended form (xsregs = 1).
; CHECK-LABEL: s2:
; CHECK:      save $ra, $18, 24
; CHECK-NEXT: # encoding: [0xf1,0x00,0x64,0xc3]
; CHECK:      restore $ra, $18, 24
; CHECK-NEXT: # encoding: [0xf1,0x00,0x64,0x43]
define void @s2(ptr %fp) "mips16" "saveS2" {
  call void %fp(ptr null)
  ret void
}
