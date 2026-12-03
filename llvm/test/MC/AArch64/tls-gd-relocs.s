// RUN: llvm-mc -triple=aarch64-linux-gnu -show-encoding < %s | FileCheck %s
// RUN: llvm-mc -triple=aarch64-linux-gnu -filetype=obj < %s | \
// RUN:   llvm-readobj -r --symbols - | FileCheck %s --check-prefix=LP64
// RUN: llvm-mc -triple=aarch64-linux-gnu_ilp32 -filetype=obj < %s | \
// RUN:   llvm-readobj -r - | FileCheck %s --check-prefix=ILP32
// RUN: not llvm-mc -triple=aarch64-linux-gnu --defsym=ERR=1 < %s 2>&1 | \
// RUN:   FileCheck %s --check-prefix=ERR --implicit-check-not=error:

/// Traditional general dynamic TLS sequence (GCC -mtls-dialect=trad).
        adrp x0, :tlsgd:var
        add x0, x0, :tlsgd_lo12:var
        bl __tls_get_addr
        nop

// CHECK: adrp    x0, :tlsgd:var          // encoding: [A,A,A,0x90'A']
// CHECK-NEXT:                            //   fixup A - offset: 0, value: :tlsgd:var, kind: fixup_aarch64_pcrel_adrp_imm21
// CHECK-NEXT: add     x0, x0, :tlsgd_lo12:var // encoding: [0x00,0bAAAAAA00,0b00AAAAAA,0x91]
// CHECK-NEXT:                            //   fixup A - offset: 0, value: :tlsgd_lo12:var, kind: fixup_aarch64_add_imm12
// CHECK-NEXT: bl      __tls_get_addr          // encoding: [A,A,A,0b100101AA]
// CHECK-NEXT:                            //   fixup A - offset: 0, value: __tls_get_addr, kind: fixup_aarch64_pcrel_call26
// CHECK-NEXT: nop                             // encoding: [0x1f,0x20,0x03,0xd5]

// LP64:      Relocations [
// LP64-NEXT:   Section {{.*}} .rela.text {
// LP64-NEXT:     0x0 R_AARCH64_TLSGD_ADR_PAGE21 var 0x0
// LP64-NEXT:     0x4 R_AARCH64_TLSGD_ADD_LO12_NC var 0x0
// LP64-NEXT:     0x8 R_AARCH64_CALL26 __tls_get_addr 0x0
// LP64-NEXT:   }
// LP64-NEXT: ]

// LP64:      Name: var
// LP64-NEXT: Value:
// LP64-NEXT: Size:
// LP64-NEXT: Binding: Global
// LP64-NEXT: Type: TLS

// ILP32:      Relocations [
// ILP32-NEXT:   Section {{.*}} .rela.text {
// ILP32-NEXT:     0x0 R_AARCH64_P32_TLSGD_ADR_PAGE21 var 0x0
// ILP32-NEXT:     0x4 R_AARCH64_P32_TLSGD_ADD_LO12_NC var 0x0
// ILP32-NEXT:     0x8 R_AARCH64_P32_CALL26 __tls_get_addr 0x0
// ILP32-NEXT:   }
// ILP32-NEXT: ]

.ifdef ERR
        add x0, x0, :tlsgd:var
// ERR: [[#@LINE-1]]:21: error: expected compatible register, symbol or integer in range [0, 4095]
        ldr x0, [x0, :tlsgd_lo12:var]
// ERR: [[#@LINE-1]]:22: error: offset must be a multiple of 8 in range [0, 32760].
        adrp x0, :tlsgd_lo12:var
// ERR: [[#@LINE-1]]:18: error: page or gotpage label reference expected
.endif

        .globl var
        .section .tbss,"awT",@nobits
var:
        .word 0
