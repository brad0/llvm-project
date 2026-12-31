; RUN: opt < %s -passes=loop-vectorize -mtriple=sparcv9 -mcpu=niagara4 -S | FileCheck %s --check-prefixes=CHECK,NIAGARA4
; RUN: opt < %s -passes=loop-vectorize -mtriple=sparcv9 -mcpu=niagara7 -S | FileCheck %s --check-prefixes=CHECK,NIAGARA7

;; With VIS, vectorize loops whose vector accesses are aligned to their size.
;; A vector access with only the element alignment is split up, which costs
;; more than the scalar loop.

; CHECK-LABEL: @add16_misaligned(
; CHECK-NOT:   <4 x i16>
; CHECK:       ret void
define void @add16_misaligned(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %pa = getelementptr inbounds i16, ptr %a, i64 %i
  %pb = getelementptr inbounds i16, ptr %b, i64 %i
  %x = load i16, ptr %pa, align 2
  %y = load i16, ptr %pb, align 2
  %s = add i16 %x, %y
  store i16 %s, ptr %pa, align 2
  %i.next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %i.next, 1024
  br i1 %done, label %exit, label %loop
exit:
  ret void
}

; CHECK-LABEL: @add16_aligned(
; CHECK:       load <4 x i16>
; CHECK:       add <4 x i16>
; CHECK:       store <4 x i16>
define void @add16_aligned(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %pa = getelementptr inbounds i16, ptr %a, i64 %i
  %pb = getelementptr inbounds i16, ptr %b, i64 %i
  %x = load i16, ptr %pa, align 8
  %y = load i16, ptr %pb, align 8
  %s = add i16 %x, %y
  store i16 %s, ptr %pa, align 8
  %i.next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %i.next, 1024
  br i1 %done, label %exit, label %loop
exit:
  ret void
}

;; fpadd8 needs VIS4.
; CHECK-LABEL: @add8_aligned(
; NIAGARA4-NOT: <8 x i8>
; NIAGARA7:     add <8 x i8>
; CHECK:        ret void
define void @add8_aligned(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %pa = getelementptr inbounds i8, ptr %a, i64 %i
  %pb = getelementptr inbounds i8, ptr %b, i64 %i
  %x = load i8, ptr %pa, align 8
  %y = load i8, ptr %pb, align 8
  %s = add i8 %x, %y
  store i8 %s, ptr %pa, align 8
  %i.next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %i.next, 1024
  br i1 %done, label %exit, label %loop
exit:
  ret void
}

;; A v2i32 multiply is scalarized.
; CHECK-LABEL: @mul32_aligned(
; CHECK-NOT:   <2 x i32>
; CHECK:       ret void
define void @mul32_aligned(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %pa = getelementptr inbounds i32, ptr %a, i64 %i
  %pb = getelementptr inbounds i32, ptr %b, i64 %i
  %x = load i32, ptr %pa, align 8
  %y = load i32, ptr %pb, align 8
  %s = mul i32 %x, %y
  store i32 %s, ptr %pa, align 8
  %i.next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %i.next, 1024
  br i1 %done, label %exit, label %loop
exit:
  ret void
}
