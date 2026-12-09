// REQUIRES: mips-registered-target
// RUN: %clang_cc1 -triple mips-linux-gnu -emit-obj -o - %s | \
// RUN:   llvm-readobj -h - | FileCheck %s --check-prefix=O32
// RUN: %clang_cc1 -triple mipsel-unknown-elf -target-abi eabi \
// RUN:   -mrelocation-model static -target-feature +single-float \
// RUN:   -target-feature +noabicalls -emit-obj -o - %s \
// RUN:   | llvm-readobj -h - | FileCheck %s --check-prefix=EABI

// O32: EF_MIPS_ABI_O32
// EABI: EF_MIPS_ABI_EABI32

__asm__(
"bar:\n"
"  nop\n"
);

void foo() {}
