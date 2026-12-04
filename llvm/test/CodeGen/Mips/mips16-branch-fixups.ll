; RUN: llc -O0 -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -function-sections -filetype=obj %s -o %t-eb0.o
; RUN: llvm-objdump -s -j .text.diamond %t-eb0.o | FileCheck %s --check-prefix=EB-DIAMOND
; RUN: llc -mtriple=mips -mcpu=mips32r2 -relocation-model=static \
; RUN:   -function-sections -filetype=obj %s -o %t-eb.o
; RUN: llvm-objdump -s -j .text.far %t-eb.o | FileCheck %s --check-prefix=EB-FAR
; RUN: llc -O0 -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -function-sections -filetype=obj %s -o %t-el0.o
; RUN: llvm-objdump -s -j .text.diamond %t-el0.o | FileCheck %s --check-prefix=EL-DIAMOND
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -function-sections -filetype=obj %s -o %t-el.o
; RUN: llvm-objdump -s -j .text.far %t-el.o | FileCheck %s --check-prefix=EL-FAR
; RUN: llc -O0 -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s --check-prefix=ENC0
; RUN: llc -mtriple=mipsel -mcpu=mips32r2 -relocation-model=static \
; RUN:   -show-mc-encoding < %s | FileCheck %s --check-prefix=ENC

;; Only the offset bits are shown as fixed up; for the extended branches,
;; only imm[4:0].
; ENC0-LABEL: diamond:
; ENC0: bteqz $BB0_2 # 16 bit inst
; ENC0-NEXT: # encoding: [A,0x60]
; ENC0: b $BB0_1 # 16 bit inst
; ENC0-NEXT: # encoding: [A,0b00010AAA]
; ENC-LABEL: far:
; ENC: beqz $5, $BB1_3 # encoding: [0x00,0xf0,0b000AAAAA,0x25]
; ENC: btnez $BB1_2 # encoding: [0x00,0xf0,0b000AAAAA,0x61]

;; MIPS16 branch offsets are in halfwords from the next instruction.

;; 0x0c: 6007  bteqz $BB0_2  (0x0e + 7 * 2 = 0x1c)
;; 0x0e: 1000  b $BB0_1      (0x10 + 0 = 0x10)
;; 0x1a: 1008  b $BB0_3      (0x1c + 8 * 2 = 0x2c)
;; 0x2a: 1000  b $BB0_3      (0x2c + 0 = 0x2c)

; EB-DIAMOND:      0000 {{.*}} 60071000
; EB-DIAMOND-NEXT: 0010 {{.*}} {{....}}1008
; EB-DIAMOND-NEXT: 0020 {{.*}} {{....}}1000

; EL-DIAMOND:      0000 {{.*}} 07600010
; EL-DIAMOND-NEXT: 0010 {{.*}} {{....}}0810
; EL-DIAMOND-NEXT: 0020 {{.*}} {{....}}0010

define i32 @diamond(i32 %a, i32 %b) "mips16" {
entry:
  %c = icmp slt i32 %a, %b
  br i1 %c, label %t, label %e
t:
  %x = add i32 %a, 3
  br label %j
e:
  %y = sub i32 %b, %a
  br label %j
j:
  %r = phi i32 [ %x, %t ], [ %y, %e ]
  ret i32 %r
}

;; At -O2 the loop is too long for the 16-bit branches, so they are extended.
;; 0x000: f180 2516  beqz $5, $BB1_3  (0x004 + 406 * 2 = 0x330)
;; 0x32c: f67f 610c  btnez $BB1_2     (0x330 - 404 * 2 = 0x008)

; EB-FAR:     0000 f1802516
; EB-FAR:     0320 {{.*}} f67f610c
; EB-FAR-NEXT: 0330 {{....}}

; EL-FAR:     0000 80f11625
; EL-FAR:     0320 {{.*}} 7ff60c61
; EL-FAR-NEXT: 0330 {{....}}

define void @far(ptr %p, i32 %n) "mips16" {
entry:
  %c = icmp eq i32 %n, 0
  br i1 %c, label %done, label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i2, %loop ]
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  store volatile i32 %i, ptr %p
  %i2 = add i32 %i, 1
  %c2 = icmp slt i32 %i2, %n
  br i1 %c2, label %loop, label %done
done:
  ret void
}
