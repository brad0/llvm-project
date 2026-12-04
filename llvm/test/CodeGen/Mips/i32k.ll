; RUN: llc -mtriple=mipsel-linux-gnu -mattr=mips16 -relocation-model=pic -mips16-constant-islands=false -O3 < %s | FileCheck %s -check-prefix=16

@.str = private unnamed_addr constant [4 x i8] c"%i\0A\00", align 1

define i32 @main() nounwind {
entry:
  %call = tail call i32 (ptr, ...) @printf(ptr @.str, i32 1075344593) nounwind
; 16:	lw	${{[0-9]+}}, $[[C1:tmp[0-9]+]]
; 16:	b	$[[A1:tmp[0-9]+]]
; 16:	.p2align	2
; 16: $[[C1]]:
; 16-NEXT: .4byte	1075344593
; 16-NEXT: $[[A1]]:

  %call1 = tail call i32 (ptr, ...) @printf(ptr @.str, i32 -1075344593) nounwind

; 16:	lw	${{[0-9]+}}, $[[C2:tmp[0-9]+]]
; 16:	b	$[[A2:tmp[0-9]+]]
; 16:	.p2align	2
; 16: $[[C2]]:
; 16-NEXT: .4byte	-1075344593
; 16-NEXT: $[[A2]]:
  ret i32 0
}

declare i32 @printf(ptr nocapture, ...) nounwind
