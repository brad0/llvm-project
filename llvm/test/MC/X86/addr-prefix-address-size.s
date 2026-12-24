// addr32 in 16-bit mode and addr16 in 32-bit mode set the address size of the
// instruction that follows.

// RUN: llvm-mc -triple=i386-unknown-unknown -show-encoding %s | FileCheck %s
// RUN: llvm-mc -triple=i386-unknown-unknown %s | \
// RUN:   llvm-mc -triple=i386-unknown-unknown -show-encoding | FileCheck %s
// RUN: llvm-mc -triple=i386-unknown-unknown -filetype=obj %s -o %t
// RUN: llvm-readobj -r %t | FileCheck %s --check-prefix=RELOC

// The displacement gets a relocation of the size from the prefix.
// RELOC:      Section {{.*}} .rel.text {
// RELOC-NEXT:   0x3 R_386_32 foo
// RELOC-NEXT:   0xA R_386_32 foo
// RELOC-NEXT:   0x12 R_386_32 foo

.code16
// CHECK: addr32 movl %eax, foo
// CHECK-SAME: encoding: [0x67,0x66,0xa3,A,A,A,A]
addr32 movl %eax, foo
// CHECK: addr32 movl foo, %eax
// CHECK-SAME: encoding: [0x67,0x66,0xa1,A,A,A,A]
addr32 movl foo, %eax
// CHECK: addr32 movl %ebx, foo
// CHECK-SAME: encoding: [0x67,0x66,0x89,0x1d,A,A,A,A]
addr32 movl %ebx, foo
// CHECK: addr32 movb $1, 4660
// CHECK-SAME: encoding: [0x67,0xc6,0x05,0x34,0x12,0x00,0x00,0x01]
addr32 movb $1, 0x1234
// CHECK: addr32 lgdtl foo
// CHECK-SAME: encoding: [0x67,0x66,0x0f,0x01,0x15,A,A,A,A]
addr32 lgdtl foo

// With data32, in either order.
// CHECK: addr32 lgdtl foo
// CHECK-SAME: encoding: [0x67,0x66,0x0f,0x01,0x15,A,A,A,A]
data32 addr32 lgdt foo
// CHECK: addr32 lidtl foo
// CHECK-SAME: encoding: [0x67,0x66,0x0f,0x01,0x1d,A,A,A,A]
addr32 data32 lidt foo

// Registers already give the address size.
// CHECK: movl $1, (%ebx)
// CHECK-SAME: encoding: [0x67,0x66,0xc7,0x03,0x01,0x00,0x00,0x00]
addr32 movl $1, (%ebx)

// String instructions.
// CHECK: movsb (%esi), %es:(%edi)
// CHECK-SAME: encoding: [0x67,0xa4]
addr32 movsb
// CHECK: stosl %eax, %es:(%edi)
// CHECK-SAME: encoding: [0x67,0x66,0xab]
addr32 stosl
// CHECK: rep movsb (%esi), %es:(%edi)
// CHECK-SAME: encoding: [0xf3,0x67,0xa4]
rep addr32 movsb
// CHECK: rep movsb (%esi), %es:(%edi)
// CHECK-SAME: encoding: [0xf3,0x67,0xa4]
addr32 rep movsb

// It applies to the instruction after a segment prefix.
// CHECK:      gs # encoding: [0x65]
// CHECK-NEXT: addr32 movl foo, %ebx
// CHECK-SAME: encoding: [0x67,0x66,0x8b,0x1d,A,A,A,A]
addr32 gs movl foo, %ebx

// It is only a prefix byte on other instructions.
// CHECK: addr32 nop
// CHECK-SAME: encoding: [0x67,0x90]
addr32 nop
// CHECK: addr32 jcxz bar
// CHECK-SAME: encoding: [0x67,0xe3,A]
addr32 jcxz bar

// On a line of its own.
// CHECK:      addr32 # encoding: [0x67]
// CHECK-NEXT: movl %eax, foo
// CHECK-SAME: encoding: [0x66,0xa3,A,A]
addr32
movl %eax, foo

.code32
// CHECK: .code32
// CHECK: addr16 movl %eax, foo
// CHECK-SAME: encoding: [0x67,0xa3,A,A]
addr16 movl %eax, foo
// CHECK: addr16 movl foo, %eax
// CHECK-SAME: encoding: [0x67,0xa1,A,A]
addr16 movl foo, %eax
// CHECK: addr16 movl %ebx, foo
// CHECK-SAME: encoding: [0x67,0x89,0x1e,A,A]
addr16 movl %ebx, foo
// CHECK: addr16 lgdtw foo
// CHECK-SAME: encoding: [0x67,0x66,0x0f,0x01,0x16,A,A]
data16 addr16 lgdt foo
// CHECK: addr16 lgdtw foo
// CHECK-SAME: encoding: [0x67,0x66,0x0f,0x01,0x16,A,A]
addr16 data16 lgdt foo
// CHECK: movl $1, (%bx)
// CHECK-SAME: encoding: [0x67,0xc7,0x07,0x01,0x00,0x00,0x00]
addr16 movl $1, (%bx)
// CHECK: insl %dx, %es:(%di)
// CHECK-SAME: encoding: [0x67,0x6d]
addr16 insl
// CHECK: addr16 nop
// CHECK-SAME: encoding: [0x67,0x90]
addr16 nop
// CHECK:      addr16 # encoding: [0x67]
// CHECK-NEXT: movl %eax, foo
// CHECK-SAME: encoding: [0xa3,A,A,A,A]
addr16
movl %eax, foo
