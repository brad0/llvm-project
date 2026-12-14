## data16 and data32 before an instruction on the same line set the operand
## size of the instruction, as in GNU as. If the instruction does not get the
## operand size prefix from that, the prefix stays on it. The printed
## instructions assemble to the same encodings. As in GNU as, the prefix is
## dropped from jcxz, jecxz, jrcxz and loop with a warning, and it is an error
## on an instruction that already has the operand size it gives.

# RUN: llvm-mc -triple i386-unknown-unknown --show-encoding %s 2> %t.err | FileCheck %s
# RUN: FileCheck --check-prefix=WARN %s < %t.err
# RUN: llvm-mc -triple i386-unknown-unknown %s 2> /dev/null | \
# RUN:   llvm-mc -triple i386-unknown-unknown --show-encoding | FileCheck %s
# RUN: llvm-mc -triple i386-unknown-unknown -output-asm-variant=1 %s 2> /dev/null | \
# RUN:   FileCheck --check-prefix=INTEL %s
# RUN: not llvm-mc -triple i386-unknown-unknown --defsym=ERR=1 -filetype=null %s 2>&1 | \
# RUN:   FileCheck --check-prefix=ERR --implicit-check-not=error: %s

.code32

# CHECK: pushw $8 # encoding: [0x66,0x6a,0x08]
data16 push $8
# CHECK: pushw $4660 # encoding: [0x66,0x68,0x34,0x12]
data16 push $0x1234
# CHECK: pushw $ext # encoding: [0x66,0x6a,A]
data16 push $ext
# CHECK: data16 pushl $4660 # encoding: [0x66,0x68,0x34,0x12,0x00,0x00]
# INTEL: data16 pushd 4660
data16 pushl $0x1234
# CHECK: pushw (%eax) # encoding: [0x66,0xff,0x30]
data16 push (%eax)
# CHECK: pushw %es # encoding: [0x66,0x06]
data16 push %es
# CHECK: pushfw # encoding: [0x66,0x9c]
data16 pushf

# CHECK: callw ext # encoding: [0x66,0xe8,A,A]
data16 call ext
# CHECK: callw ext # encoding: [0x66,0xe8,A,A]
data16 calll ext
# CHECK: callw *(%eax) # encoding: [0x66,0xff,0x10]
data16 call *(%eax)
# CHECK: data16 calll *(%eax) # encoding: [0x66,0xff,0x10]
data16 calll *(%eax)
# CHECK: data16 calll *%eax # encoding: [0x66,0xff,0xd0]
data16 call *%eax
# CHECK: data16 jmp ext # encoding: [0x66,0xeb,A]
data16 jmp ext
# CHECK: data16 je ext # encoding: [0x66,0x74,A]
data16 je ext
# CHECK: {disp32} data16 jmp ext # encoding: [0x66,0xe9,A,A]
{disp32} data16 jmp ext
# CHECK: data16 xbegin ext # encoding: [0x66,0xc7,0xf8,A,A]
data16 xbegin ext

# CHECK: lcallw $43981, $31438 # encoding: [0x66,0x9a,0xce,0x7a,0xcd,0xab]
data16 lcall $0xabcd, $0x7ace
# CHECK: lcallw $43981, $31438 # encoding: [0x66,0x9a,0xce,0x7a,0xcd,0xab]
data16 lcalll $0xabcd, $0x7ace
# CHECK: ljmpw $43981, $31438 # encoding: [0x66,0xea,0xce,0x7a,0xcd,0xab]
data16 ljmp $0xabcd, $0x7ace
# CHECK: lretw # encoding: [0x66,0xcb]
data16 lret
# CHECK: retw $8 # encoding: [0x66,0xc2,0x08,0x00]
data16 ret $8
# CHECK: iretw # encoding: [0x66,0xcf]
data16 iret
# CHECK: lgdtw 4(%eax) # encoding: [0x66,0x0f,0x01,0x50,0x04]
data16 lgdt 4(%eax)
# CHECK: lgdtw 0 # encoding: [0x66,0x0f,0x01,0x15,0x00,0x00,0x00,0x00]
data16 lgdt 0

# CHECK: data16 nop # encoding: [0x66,0x90]
data16 nop
# CHECK: data16 movsb (%esi), %es:(%edi) # encoding: [0x66,0xa4]
data16 movsb
# CHECK: data16 enter $8, $0 # encoding: [0x66,0xc8,0x08,0x00,0x00]
data16 enter $8, $0
# CHECK: data16 movl $4660, %eax # encoding: [0x66,0xb8,0x34,0x12,0x00,0x00]
data16 mov $0x1234, %eax
# CHECK: lock data16 incl (%eax) # encoding: [0x66,0xf0,0xff,0x00]
lock data16 incl (%eax)

# CHECK: jecxz ext # encoding: [0xe3,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data16' prefix on 'jecxz'
data16 jecxz ext
# CHECK: loop ext # encoding: [0xe2,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data16' prefix on 'loop'
data16 loop ext

## Followed by another prefix, or on its own line, data16 stays a prefix on its
## own.
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: rep movsb (%esi), %es:(%edi) # encoding: [0xf3,0xa4]
data16 rep movsb
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: cs # encoding: [0x2e]
# CHECK-NEXT: nop # encoding: [0x90]
data16 cs nop
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: pushl $4660 # encoding: [0x68,0x34,0x12,0x00,0x00]
data16
push $0x1234

.code16

# CHECK: pushl $8 # encoding: [0x66,0x6a,0x08]
data32 push $8
# CHECK: pushl $4660 # encoding: [0x66,0x68,0x34,0x12,0x00,0x00]
data32 push $0x1234
# CHECK: data32 pushw $4660 # encoding: [0x66,0x68,0x34,0x12]
# INTEL: data32 pushw 4660
data32 pushw $0x1234
# CHECK: calll ext # encoding: [0x66,0xe8,A,A,A,A]
data32 call ext
# CHECK: calll ext # encoding: [0x66,0xe8,A,A,A,A]
data32 callw ext
# CHECK: data32 callw *(%si) # encoding: [0x66,0xff,0x14]
data32 callw *(%si)
# CHECK: data32 jmp ext # encoding: [0x66,0xeb,A]
data32 jmp ext
# CHECK: data32 xbegin ext # encoding: [0x66,0xc7,0xf8,A,A,A,A]
data32 xbegin ext
# CHECK: lcalll $43981, $31438 # encoding: [0x66,0x9a,0xce,0x7a,0x00,0x00,0xcd,0xab]
data32 lcall $0xabcd, $0x7ace
# CHECK: lcalll $43981, $31438 # encoding: [0x66,0x9a,0xce,0x7a,0x00,0x00,0xcd,0xab]
data32 lcallw $0xabcd, $0x7ace
# CHECK: ljmpl $43981, $31438 # encoding: [0x66,0xea,0xce,0x7a,0x00,0x00,0xcd,0xab]
data32 ljmpw $0xabcd, $0x7ace
# CHECK: lretl # encoding: [0x66,0xcb]
data32 lret
# CHECK: iretl # encoding: [0x66,0xcf]
data32 iret
# CHECK: lgdtl 4(%si) # encoding: [0x66,0x0f,0x01,0x54,0x04]
data32 lgdt 4(%si)
# CHECK: data32 nop # encoding: [0x66,0x90]
data32 nop
# CHECK: data32 movsw (%si), %es:(%di) # encoding: [0x66,0xa5]
data32 movsw
# CHECK: data32 addw $4660, %ax # encoding: [0x66,0x05,0x34,0x12]
data32 add $0x1234, %ax
# CHECK: jcxz ext # encoding: [0xe3,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data32' prefix on 'jcxz'
data32 jcxz ext
# CHECK: loopne ext # encoding: [0xe0,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data32' prefix on 'loopne'
data32 loopne ext
# CHECK:      data32 # encoding: [0x66]
# CHECK-NEXT: rep movsb (%si), %es:(%di) # encoding: [0xf3,0xa4]
data32 rep movsb
# CHECK:      data32 # encoding: [0x66]
# CHECK-NEXT: pushw $4660 # encoding: [0x68,0x34,0x12]
data32
push $0x1234

.intel_syntax noprefix
.code32

# CHECK: pushw $4660 # encoding: [0x66,0x68,0x34,0x12]
data16 push 0x1234
# CHECK: data16 jmp ext # encoding: [0x66,0xeb,A]
data16 jmp ext
# CHECK: lcallw $31438, $43981 # encoding: [0x66,0x9a,0xcd,0xab,0xce,0x7a]
data16 call 0x7ace, 0xabcd
# CHECK: callw *(%eax) # encoding: [0x66,0xff,0x10]
data16 call [eax]
# CHECK: pushw (%eax) # encoding: [0x66,0xff,0x30]
data16 push [eax]
# CHECK: data16 pushl (%eax) # encoding: [0x66,0xff,0x30]
data16 push dword ptr [eax]
# CHECK: jecxz ext # encoding: [0xe3,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data16' prefix on 'jecxz'
data16 jecxz ext
# CHECK: data16 nop # encoding: [0x66,0x90]
data16 nop

.code16

# CHECK: pushl $4660 # encoding: [0x66,0x68,0x34,0x12,0x00,0x00]
data32 push 0x1234
# CHECK: data32 jmp ext # encoding: [0x66,0xeb,A]
data32 jmp ext
# CHECK: lcalll $31438, $43981 # encoding: [0x66,0x9a,0xcd,0xab,0x00,0x00,0xce,0x7a]
data32 call 0x7ace, 0xabcd
# CHECK: data32 nop # encoding: [0x66,0x90]
data32 nop

.att_syntax
.code64

## In 64-bit mode, data16 sets the operand size of a push of an immediate
## without a size. On other instructions, it stays a prefix on its own.
# CHECK: pushw $8 # encoding: [0x66,0x6a,0x08]
data16 push $8
# CHECK: pushw $4660 # encoding: [0x66,0x68,0x34,0x12]
data16 push $0x1234
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: pushq $4660 # encoding: [0x68,0x34,0x12,0x00,0x00]
data16 pushq $0x1234
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: pushq %rax # encoding: [0x50]
data16 push %rax
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: callq ext # encoding: [0xe8,A,A,A,A]
data16 call ext
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: jmp ext # encoding: [0xeb,A]
data16 jmp ext
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: addl $4660, %eax # encoding: [0x05,0x34,0x12,0x00,0x00]
data16 add $0x1234, %eax
# CHECK: jrcxz ext # encoding: [0xe3,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data16' prefix on 'jrcxz'
data16 jrcxz ext
# CHECK: loop ext # encoding: [0xe2,A]
# WARN: :[[#@LINE+1]]:1: warning: skipping 'data16' prefix on 'loop'
data16 loop ext
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: rep movsb (%rsi), %es:(%rdi) # encoding: [0xf3,0xa4]
data16 rep movsb

.intel_syntax noprefix

# CHECK: pushw $8 # encoding: [0x66,0x6a,0x08]
data16 push 8
# CHECK:      data16 # encoding: [0x66]
# CHECK-NEXT: pushq $4660 # encoding: [0x68,0x34,0x12,0x00,0x00]
data16 pushq 0x1234

.ifdef ERR
.att_syntax
.code32
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 pushw $8
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 pushw %es
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 callw ext
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 movw %ax, %bx
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 movsw
.code16
# ERR: :[[#@LINE+1]]:1: error: redundant data32 prefix
data32 pushl $8
# ERR: :[[#@LINE+1]]:1: error: redundant data32 prefix
data32 calll ext
# ERR: :[[#@LINE+1]]:1: error: redundant data32 prefix
data32 lretl
# ERR: :[[#@LINE+1]]:1: error: redundant data32 prefix
data32 movl %eax, %ebx
.intel_syntax noprefix
.code32
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 push word ptr [eax]
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 mov ax, bx
.code16
# ERR: :[[#@LINE+1]]:1: error: redundant data32 prefix
data32 push dword ptr [si]
.code64
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 push word ptr [rax]
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 add ax, 0x1234
.att_syntax
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 pushw $8
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 push %ax
# ERR: :[[#@LINE+1]]:1: error: redundant data16 prefix
data16 retw
.endif
