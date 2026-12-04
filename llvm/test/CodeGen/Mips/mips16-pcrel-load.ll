; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -function-sections -filetype=obj %s -o %t-eb.o
; RUN: llvm-objdump -s -j .text.f %t-eb.o | FileCheck %s --check-prefix=EB
; RUN: llvm-objdump -s -j .text.far %t-eb.o | FileCheck %s --check-prefix=EB-FAR
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -function-sections -filetype=obj %s -o %t-el.o
; RUN: llvm-objdump -s -j .text.f %t-el.o | FileCheck %s --check-prefix=EL
; RUN: llvm-objdump -s -j .text.far %t-el.o | FileCheck %s --check-prefix=EL-FAR
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s --check-prefix=ENC

;; The stack adjustment of a frame too big for save/restore is loaded from
;; the constant pool with lw rx, $CPI. The offset is in words from the
;; address of the lw with the low two bits cleared.

;; 0x04: b20a  lw $2, $CPI0_0  (0x04 + 10 * 4 = 0x2c)
;; 0x1e: b405  lw $4, $CPI0_1  ((0x1e & ~3) + 5 * 4 = 0x30)

; EB:      0000 {{.*}} b20a{{....}} {{.*}}
; EB-NEXT: 0010 {{.*}} {{....}}b405
; EB-NEXT: 0020 {{.*}} fffef688
; EB-NEXT: 0030 00010978

; EL:      0000 {{.*}} 0ab2{{....}} {{.*}}
; EL-NEXT: 0010 {{.*}} {{....}}05b4
; EL-NEXT: 0020 {{.*}} 88f6feff
; EL-NEXT: 0030 78090100

define i32 @f(i32 %x) "mips16" {
  %b = alloca [70000 x i8]
  store volatile i8 33, ptr %b
  %v = load volatile i8, ptr %b
  %z = zext i8 %v to i32
  %r = add i32 %z, %x
  ret i32 %r
}

;; The first constant is too far for the 16-bit lw, so the extended one,
;; with a 16-bit byte offset, is used:
;; 0x000: f640 b210  lw $2, $CPI1_0  (0x000 + 1616 = 0x650)
;; 0x648: b203       lw $2, $CPI1_1  (0x648 + 3 * 4 = 0x654)

; EB-FAR:      0000 f640b210
; EB-FAR:      0640 {{.*}} b203{{....}} {{.*}}
; EB-FAR-NEXT: 0650 401874d1 401874d2

; EL-FAR:      0000 40f610b2
; EL-FAR:      0640 {{.*}} 03b2{{....}} {{.*}}
; EL-FAR-NEXT: 0650 d1741840 d2741840

;; Only imm[4:0] of the extended form is shown as fixed up.
; ENC-LABEL: far:
; ENC:       lw $2, $CPI1_0 # encoding: [0x00,0xf0,0b000AAAAA,0xb2]
; ENC:       lw $2, $CPI1_1 # 16 bit inst
; ENC-NEXT:  # encoding: [A,0xb2]

define void @far(ptr %p, i32 %x) "mips16" {
  store volatile i32 1075344593, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 %x, ptr %p
  store volatile i32 1075344594, ptr %p
  ret void
}
