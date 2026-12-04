# REQUIRES: sparc
## STT_REGISTER symbols declare the use of the application registers %g2,
## %g3, %g6 and %g7. They are not entered into the global symbol table: all
## objects must agree on the use of a register, and the output gets one
## STT_REGISTER symbol per register, with DT_SPARC_REGISTER in a dynamic
## output.

# RUN: rm -rf %t && split-file %s %t && cd %t
# RUN: llvm-mc -filetype=obj -triple=sparcv9 a.s -o a.o
# RUN: llvm-mc -filetype=obj -triple=sparcv9 b.s -o b.o
# RUN: llvm-mc -filetype=obj -triple=sparcv9 named.s -o named.o
# RUN: llvm-mc -filetype=obj -triple=sparcv9 named-def.s -o named-def.o
# RUN: llvm-mc -filetype=obj -triple=sparcv9 use.s -o use.o
# RUN: yaml2obj bad.yaml -o bad.o

# RUN: ld.lld a.o b.o -o exe
# RUN: llvm-readelf -s exe | FileCheck %s --check-prefix=SYM
# RUN: ld.lld -r a.o b.o -o r.o
# RUN: llvm-readelf -s r.o | FileCheck %s --check-prefix=SYM

# SYM:     0000000000000002 0 REGISTER GLOBAL DEFAULT UND {{$}}
# SYM-NEXT:0000000000000003 0 REGISTER GLOBAL DEFAULT UND {{$}}
# SYM-NOT: REGISTER

# RUN: ld.lld -shared a.o b.o -o a.so
# RUN: llvm-readelf -d --dyn-syms a.so | FileCheck %s --check-prefix=DYN

# DYN:      (SPARC_REGISTER) 0x[[#%x,G2:]]
# DYN-NEXT: (SPARC_REGISTER) 0x[[#%x,G3:]]
# DYN:      [[#G2]]: 0000000000000002 0 REGISTER GLOBAL DEFAULT UND {{$}}
# DYN:      [[#G3]]: 0000000000000003 0 REGISTER GLOBAL DEFAULT UND {{$}}

## A shared object's register declarations are left to the dynamic linker.
## They must not be taken as undefined references.
# RUN: ld.lld use.o a.so -o use
# RUN: llvm-readelf -s use | FileCheck %s --check-prefix=NOREG
# NOREG-NOT: REGISTER

## A named register.
# RUN: ld.lld named.o -o named
# RUN: llvm-readelf -s named | FileCheck %s --check-prefix=NAMED
# NAMED: 0000000000000002 0 REGISTER GLOBAL DEFAULT UND myreg

# RUN: not ld.lld a.o named.o -o /dev/null 2>&1 | FileCheck %s --check-prefix=CONFLICT
# CONFLICT: error: register %g2 is used incompatibly: myreg in named.o, previously #scratch in a.o

# RUN: not ld.lld named.o named-def.o -o /dev/null 2>&1 | FileCheck %s --check-prefix=TYPES
# TYPES: error: symbol 'myreg' has differing types: REGISTER in named.o, previously in named-def.o

# RUN: not ld.lld bad.o -o /dev/null 2>&1 | FileCheck %s --check-prefix=BAD
# BAD: error: bad.o: only %g2, %g3, %g6 and %g7 can be declared using STT_REGISTER, not register 1

#--- a.s
.register %g2, #scratch
.register %g3, #scratch
.globl _start
_start:
  retl
  mov 1, %g2

#--- b.s
.register %g2, #scratch
.globl f
f:
  retl
  mov 2, %g2

#--- named.s
.register %g2, myreg
.globl _start
_start:
  retl
  nop

#--- named-def.s
.data
.globl myreg
myreg:
  .word 0

#--- use.s
.globl _start
_start:
  call f
  nop

#--- bad.yaml
--- !ELF
FileHeader:
  Class:   ELFCLASS64
  Data:    ELFDATA2MSB
  Type:    ET_REL
  Machine: EM_SPARCV9
Symbols:
  - Name:    ''
    Type:    0xd
    Binding: STB_GLOBAL
    Value:   1
