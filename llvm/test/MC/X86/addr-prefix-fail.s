// RUN: not llvm-mc -triple=i386-unknown-unknown-code16 -show-encoding %s \
// RUN:   2> %t16.err | FileCheck %s --check-prefix=ENC16
// RUN: FileCheck %s --check-prefix=CODE16 < %t16.err
// RUN: not llvm-mc -triple=i386-unknown-unknown -show-encoding %s \
// RUN:   2> %t32.err | FileCheck %s --check-prefix=ENC32
// RUN: FileCheck %s --check-prefix=CODE32 < %t32.err

// CODE16: [[#@LINE+1]]:1: error: redundant addr16 prefix
addr16 movl %eax, foo
// CODE32: [[#@LINE+1]]:1: error: redundant addr32 prefix
addr32 movl %eax, foo

// CODE16: [[#@LINE+2]]:19: error: 16-bit address with addr32 prefix
// CODE32: [[#@LINE+1]]:1: error: redundant addr32 prefix
addr32 movl %eax, 4(%bx)
// CODE16: [[#@LINE+2]]:1: error: redundant addr16 prefix
// CODE32: [[#@LINE+1]]:19: error: 32-bit address with addr16 prefix
addr16 movl %eax, 4(%ebx)

// CODE16: [[#@LINE+1]]:1: error: same type of prefix used twice
addr32 addr32 movl %eax, foo
// CODE32: [[#@LINE+1]]:1: error: same type of prefix used twice
addr16 addr16 movl %eax, foo
// CODE16: [[#@LINE+1]]:1: error: same type of prefix used twice
addr32 jecxz foo
// CODE32: [[#@LINE+1]]:1: error: same type of prefix used twice
addr16 jcxz foo

// The prefix is dropped from a direct branch.
// CODE16: [[#@LINE+1]]:1: warning: skipping 'addr32' prefix on 'jmp'
addr32 jmp foo
// ENC16: jmp foo # encoding: [0xeb,A]
// CODE32: [[#@LINE+1]]:1: warning: skipping 'addr16' prefix on 'call'
addr16 call foo
// ENC32: calll foo # encoding: [0xe8,A,A,A,A]
// CODE16: [[#@LINE+1]]:1: warning: skipping 'addr32' prefix on 'ljmpl'
addr32 ljmpl $8, $foo
// ENC16: ljmpl $8, $foo # encoding: [0x66,0xea,A,A,A,A,0x08,0x00]
