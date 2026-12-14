## data16 in 32-bit mode and data32 in 16-bit mode set the operand size of a
## branch, and so the size of the displacement when the branch is relaxed, as
## in GNU as.

# RUN: llvm-mc -triple i386-unknown-unknown -filetype=obj %s -o %t.32.o
# RUN: llvm-objdump -d -r %t.32.o | FileCheck %s --check-prefix=X86-32
# RUN: llvm-mc -triple i386-unknown-unknown-code16 --defsym=CODE16=1 \
# RUN:   -filetype=obj %s -o %t.16.o
# RUN: llvm-objdump -d -r --triple=i386-unknown-unknown-code16 %t.16.o | \
# RUN:   FileCheck %s --check-prefix=X86-16

# X86-32:      66 eb 03     jmp
# X86-32-NEXT: 66 74 00     je
# X86-32:      66 e9 0e 01  jmp
# X86-32-NEXT: 66 0f 84 09 01 je
# X86-32-NEXT: 66 e9 fe ff  jmp
# X86-32-NEXT: R_386_PC16 ext
# X86-32-NEXT: 66 0f 84 fe ff je
# X86-32-NEXT: R_386_PC16 ext

# X86-16:      66 eb 03     jmp
# X86-16-NEXT: 66 74 00     je
# X86-16:      66 e9 14 01 00 00 jmp
# X86-16-NEXT: 66 0f 84 0d 01 00 00 je
# X86-16-NEXT: 66 e9 fc ff ff ff jmp
# X86-16-NEXT: R_386_PC32 ext
# X86-16-NEXT: 66 0f 84 fc ff ff ff je
# X86-16-NEXT: R_386_PC32 ext

.ifdef CODE16
data32 jmp near
data32 je near
near:
data32 jmp far
data32 je far
data32 jmp ext
data32 je ext
.else
data16 jmp near
data16 je near
near:
data16 jmp far
data16 je far
data16 jmp ext
data16 je ext
.endif
.fill 256, 1, 0x90
far:
