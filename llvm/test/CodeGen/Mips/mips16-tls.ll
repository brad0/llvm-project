; RUN: llc -mtriple=mipsel-linux-gnu -mattr=+mips16 -relocation-model=static < %s \
; RUN:   | FileCheck %s --check-prefixes=ASM,STATIC
; RUN: llc -mtriple=mipsel-linux-gnu -mattr=+mips16 -relocation-model=pic < %s \
; RUN:   | FileCheck %s --check-prefixes=ASM,PIC
; RUN: llc -mtriple=mipsel-linux-gnu -mattr=+mips16 -relocation-model=pic \
; RUN:   -filetype=obj < %s -o %t.el.o
; RUN: llvm-readobj -r %t.el.o | FileCheck %s --check-prefix=RELOC
; RUN: llvm-readelf -s -g %t.el.o | FileCheck %s --check-prefix=SYM
; RUN: llvm-objdump -s -j .text.__mips16_rdhwr %t.el.o \
; RUN:   | FileCheck %s --check-prefix=EL
; RUN: llc -mtriple=mips-linux-gnu -mattr=+mips16 -relocation-model=static \
; RUN:   -filetype=obj < %s -o %t.eb.o
; RUN: llvm-readobj -r %t.eb.o | FileCheck %s --check-prefix=RELOC-STATIC
; RUN: llvm-objdump -s -j .text.__mips16_rdhwr %t.eb.o \
; RUN:   | FileCheck %s --check-prefix=EB

;; MIPS16 has no rdhwr. Like GCC, read the thread pointer by calling
;; __mips16_rdhwr, a hidden MIPS32 function in a comdat group, which
;; returns it in $3.

@gd = thread_local global i32 0
@ld = internal thread_local global i32 0
@ie = external thread_local(initialexec) global i32
@le = thread_local(localexec) global i32 0

; ASM-LABEL: get_gd:
; STATIC:      lw $2, %gottprel(gd)($2)
; STATIC-NEXT: jalx __mips16_rdhwr
; STATIC-NEXT: nop
; STATIC-NEXT: addu $2, $3, $2
; PIC:         addiu $4, %tlsgd(gd)
; PIC:         lw $3, %call16(__tls_get_addr)($2)
define i32 @get_gd() nounwind {
  %v = load i32, ptr @gd
  ret i32 %v
}

; ASM-LABEL: get_ld:
; STATIC:      addiu $2, %tprel_lo(ld)
; STATIC-NEXT: jalx __mips16_rdhwr
; STATIC-NEXT: nop
; STATIC-NEXT: addu $2, $3, $2
; PIC:         addiu $4, %tlsldm(ld)
; PIC:         lw $3, %call16(__tls_get_addr)($2)
; PIC:         li $3, %dtprel_hi(ld)
; PIC:         lw $2, %dtprel_lo(ld)($2)
define i32 @get_ld() nounwind {
  %v = load i32, ptr @ld
  ret i32 %v
}

; ASM-LABEL: get_ie:
; ASM:         save $ra, 8
; STATIC:      lw $2, %gottprel(ie)($2)
; STATIC-NEXT: jalx __mips16_rdhwr
; STATIC-NEXT: nop
; STATIC-NEXT: addu $2, $3, $2
; PIC:         lw $4, %gottprel(ie)($2)
; PIC-NEXT:    lw $3, %got(__mips16_rdhwr)($2)
; PIC-NEXT:    addiu $3, %lo(__mips16_rdhwr)
; PIC-NEXT:    jalrc $3
; PIC-NEXT:    addu $2, $3, $4
; ASM:         restore $ra, 8
define i32 @get_ie() nounwind {
  %v = load i32, ptr @ie
  ret i32 %v
}

; ASM-LABEL: get_le:
; ASM:         save $ra, 8
; STATIC:      li $2, %tprel_hi(le)
; STATIC-NEXT: sll $2, $2, 16
; STATIC-NEXT: addiu $2, %tprel_lo(le)
; STATIC-NEXT: jalx __mips16_rdhwr
; STATIC-NEXT: nop
; STATIC-NEXT: addu $2, $3, $2
; PIC:         li $3, %tprel_hi(le)
; PIC-NEXT:    sll $4, $3, 16
; PIC-NEXT:    addiu $4, %tprel_lo(le)
; PIC-NEXT:    lw $3, %got(__mips16_rdhwr)($2)
; PIC-NEXT:    addiu $3, %lo(__mips16_rdhwr)
; PIC-NEXT:    jalrc $3
; PIC-NEXT:    addu $2, $3, $4
; ASM:         restore $ra, 8
define i32 @get_le() nounwind {
  %v = load i32, ptr @le
  ret i32 %v
}

; ASM-LABEL: get_tp:
; ASM:         save $ra, 8
; STATIC-NEXT: jalx __mips16_rdhwr
; STATIC-NEXT: nop
; PIC:         lw $3, %got(__mips16_rdhwr)($2)
; PIC-NEXT:    addiu $3, %lo(__mips16_rdhwr)
; PIC-NEXT:    jalrc $3
; ASM-NEXT:    move $2, $3
; ASM-NEXT:    restore $ra, 8
define ptr @get_tp() nounwind {
  %p = call ptr @llvm.thread.pointer.p0()
  ret ptr %p
}

;; The stub is emitted once, after all functions.
; ASM:      .section .text.__mips16_rdhwr,"axG",@progbits,__mips16_rdhwr,comdat
; ASM:      .set nomips16
; ASM-NEXT: .set nomicromips
; ASM-NEXT: .globl __mips16_rdhwr
; ASM-NEXT: .hidden __mips16_rdhwr
; ASM-NEXT: .type __mips16_rdhwr,@function
; ASM-NEXT: .ent __mips16_rdhwr
; ASM-NEXT: __mips16_rdhwr:
; ASM-NEXT: .set noreorder
; ASM:      rdhwr $3, $29
; ASM:      jr $ra
; ASM-NEXT: nop
; ASM-NEXT: .set reorder
; ASM:      .end __mips16_rdhwr
; ASM-NOT:  __mips16_rdhwr:

; RELOC:      R_MIPS16_TLS_GOTTPREL ie
; RELOC-NEXT: R_MIPS16_GOT16 __mips16_rdhwr
; RELOC-NEXT: R_MIPS16_LO16 __mips16_rdhwr

; RELOC-STATIC: R_MIPS16_TLS_GOTTPREL gd
; RELOC-STATIC-NEXT: R_MIPS16_26 __mips16_rdhwr

; SYM:      FUNC GLOBAL HIDDEN {{.*}} __mips16_rdhwr
; SYM:      COMDAT group section {{.*}} [__mips16_rdhwr] contains 1 sections:
; SYM-NEXT:   [Index] Name
; SYM-NEXT:   [{{ *}}[[#]]] .text.__mips16_rdhwr

;; rdhwr $3, $29; jr $ra; nop
; EL: 0000 3be8037c 0800e003 00000000
; EB: 0000 7c03e83b 03e00008 00000000
