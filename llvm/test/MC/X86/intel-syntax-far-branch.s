// RUN: llvm-mc -triple x86_64-unknown-unknown -x86-asm-syntax=intel -output-asm-variant=1 --show-encoding %s | FileCheck %s
// RUN: llvm-mc -triple x86_64-unknown-unknown -x86-asm-syntax=intel -output-asm-variant=1 %s \
// RUN:   | llvm-mc -triple x86_64-unknown-unknown -x86-asm-syntax=intel -output-asm-variant=1 --show-encoding \
// RUN:   | FileCheck %s
// RUN: not llvm-mc -triple x86_64-unknown-unknown -x86-asm-syntax=intel --defsym=ERR=1 -filetype=null %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=ERR

// The size of the memory operand of an indirect call or jmp tells a near
// branch from a far one, as in GNU as. A dword operand is a near pointer in
// 32-bit mode and a far pointer in 16-bit and 64-bit mode. Near or far can be
// given as in "call far ptr [bx]", and the target of a direct far branch as a
// segment and an offset. The output gives far branches, and near branches
// through a 32-bit pointer in 16-bit mode, so that they assemble back to the
// same instruction.

.code16
// CHECK: call word ptr [bx] # encoding: [0xff,0x17]
call word ptr [bx]
// CHECK: call dword ptr [bx] # encoding: [0xff,0x1f]
call dword ptr [bx]
// CHECK: call fword ptr [bx] # encoding: [0x66,0xff,0x1f]
call fword ptr [bx]
// CHECK: call word ptr [bx] # encoding: [0xff,0x17]
call [bx]
// CHECK: call word ptr [bx] # encoding: [0xff,0x17]
call near ptr [bx]
// CHECK: call dword ptr [bx] # encoding: [0xff,0x1f]
call far ptr [bx]
// CHECK: data32 call [bx] # encoding: [0x66,0xff,0x17]
data32 call [bx]
// CHECK: call dword ptr [bx] # encoding: [0xff,0x1f]
lcall [bx]
// CHECK: call dword ptr [bx] # encoding: [0xff,0x1f]
lcall dword ptr [bx]
// CHECK: call fword ptr [bx] # encoding: [0x66,0xff,0x1f]
lcall fword ptr [bx]
// CHECK: jmp word ptr [bx] # encoding: [0xff,0x27]
jmp word ptr [bx]
// CHECK: jmp dword ptr [bx] # encoding: [0xff,0x2f]
jmp dword ptr [bx]
// CHECK: data32 jmp [bx] # encoding: [0x66,0xff,0x27]
data32 jmp [bx]
// CHECK: jmp dword ptr es:[bx + 8] # encoding: [0x26,0xff,0x6f,0x08]
jmp far ptr es:[bx+8]
// CHECK: jmp fword ptr [bx] # encoding: [0x66,0xff,0x2f]
ljmp fword ptr [bx]
// CHECK: lcall 4660, 22136 # encoding: [0x9a,0x78,0x56,0x34,0x12]
call 0x1234:0x5678
// CHECK: lcall 4660, 22136 # encoding: [0x9a,0x78,0x56,0x34,0x12]
call 0x1234, 0x5678
// CHECK: calld 4660, 22136 # encoding: [0x66,0x9a,0x78,0x56,0x00,0x00,0x34,0x12]
calld 0x1234:0x5678
// CHECK: calld 4660, 22136 # encoding: [0x66,0x9a,0x78,0x56,0x00,0x00,0x34,0x12]
calld 0x1234, 0x5678
// CHECK: ljmp 4660, 22136 # encoding: [0xea,0x78,0x56,0x34,0x12]
jmp far ptr 0x1234:0x5678
// CHECK: jmpd 4660, 22136 # encoding: [0x66,0xea,0x78,0x56,0x00,0x00,0x34,0x12]
jmpd 0x1234, 0x5678
// CHECK: jmp ext # encoding: [0xeb,A]
jmp near ptr ext
// CHECK: je ext # encoding: [0x74,A]
jz near ptr ext

.code32
// CHECK: call word ptr [eax] # encoding: [0x66,0xff,0x10]
call word ptr [eax]
// CHECK: call dword ptr [eax] # encoding: [0xff,0x10]
call dword ptr [eax]
// CHECK: call fword ptr [eax] # encoding: [0xff,0x18]
call fword ptr [eax]
// CHECK: call fword ptr [eax] # encoding: [0xff,0x18]
call far ptr [eax]
// CHECK: call dword ptr fs:[eax] # encoding: [0x64,0xff,0x10]
call near ptr fs:[eax]
// CHECK: call fword ptr [eax] # encoding: [0xff,0x18]
lcall [eax]
// CHECK: lcall dword ptr [eax] # encoding: [0x66,0xff,0x18]
lcall dword ptr [eax]
// CHECK: jmp word ptr [eax] # encoding: [0x66,0xff,0x20]
jmp word ptr [eax]
// CHECK: jmp dword ptr [eax] # encoding: [0xff,0x20]
jmp dword ptr [eax]
// CHECK: jmp fword ptr [eax] # encoding: [0xff,0x28]
jmp fword ptr [eax]
// CHECK: ljmp dword ptr [eax] # encoding: [0x66,0xff,0x28]
ljmp dword ptr [eax]
// CHECK: callw 4660, 22136 # encoding: [0x66,0x9a,0x78,0x56,0x34,0x12]
callw 0x1234:0x5678
// CHECK: callw 4660, 22136 # encoding: [0x66,0x9a,0x78,0x56,0x34,0x12]
callw 0x1234, 0x5678
// CHECK: lcall 4660, 22136 # encoding: [0x9a,0x78,0x56,0x00,0x00,0x34,0x12]
call 0x1234:0x5678
// CHECK: ljmp 4660, 22136 # encoding: [0xea,0x78,0x56,0x00,0x00,0x34,0x12]
jmp 0x1234:0x5678
// CHECK: jmpw 4660, 22136 # encoding: [0x66,0xea,0x78,0x56,0x34,0x12]
jmpw 0x1234, 0x5678
// CHECK: call 4660 # encoding: [0xe8,A,A,A,A]
call 0x1234
// CHECK: jmp 4660 # encoding: [0xeb,A]
jmp 0x1234
// CHECK: je 4660 # encoding: [0x74,A]
jz 0x1234

.code64
// CHECK: call qword ptr [rax] # encoding: [0xff,0x10]
call qword ptr [rax]
// CHECK: call dword ptr [rax] # encoding: [0x66,0xff,0x18]
call dword ptr [rax]
// CHECK: call fword ptr [rax] # encoding: [0xff,0x18]
call fword ptr [rax]
// CHECK: call tbyte ptr [rax] # encoding: [0x48,0xff,0x18]
call tbyte ptr [rax]
// CHECK: call qword ptr [rax] # encoding: [0xff,0x10]
call [rax]
// CHECK: call qword ptr [rax] # encoding: [0xff,0x10]
call near ptr [rax]
// CHECK: call fword ptr [rax] # encoding: [0xff,0x18]
call far ptr [rax]
// CHECK: call fword ptr [rax] # encoding: [0xff,0x18]
lcall [rax]
// CHECK: call tbyte ptr [rax] # encoding: [0x48,0xff,0x18]
lcall tbyte ptr [rax]
// CHECK: jmp qword ptr [rax] # encoding: [0xff,0x20]
jmp qword ptr [rax]
// CHECK: jmp dword ptr [rax] # encoding: [0x66,0xff,0x28]
jmp dword ptr [rax]
// CHECK: jmp fword ptr [rax] # encoding: [0xff,0x28]
jmp fword ptr [rax]
// CHECK: jmp tbyte ptr [rax] # encoding: [0x48,0xff,0x28]
jmp tbyte ptr [rax]
// CHECK: jmp fword ptr [rax] # encoding: [0xff,0x28]
ljmp [rax]
// CHECK: call 4660 # encoding: [0xe8,A,A,A,A]
call 0x1234
// CHECK: jmp 4660 # encoding: [0xeb,A]
jmp 0x1234

.ifdef ERR
.code16
// ERR: :[[#@LINE+1]]:16: error: invalid operand size for 'call'
call qword ptr [bx]
// ERR: :[[#@LINE+1]]:16: error: invalid operand size for 'lcall'
lcall word ptr [bx]
.code32
// ERR: :[[#@LINE+1]]:15: error: invalid operand size for 'call'
call byte ptr [eax]
// ERR: :[[#@LINE+1]]:16: error: invalid operand size for 'call'
call qword ptr [eax]
// ERR: :[[#@LINE+1]]:15: error: invalid operand size for 'jmp'
jmp tbyte ptr [eax]
// ERR: :[[#@LINE+1]]:14: error: cannot infer the segment of a far branch target
call far ptr ext
.code64
// ERR: :[[#@LINE+1]]:15: error: invalid operand size for 'call'
call word ptr [rax]
// ERR: :[[#@LINE+1]]:17: error: invalid operand size for 'jmp'
jmp xmmword ptr [rax]
.endif
