// RUN: %clang_cc1 -triple mipsel-unknown-elf -target-abi eabi \
// RUN:   -mrelocation-model static -target-feature +single-float \
// RUN:   -emit-llvm -o - %s | FileCheck %s
// RUN: not %clang_cc1 -triple mipsel-unknown-elf -target-abi eabi \
// RUN:   -mrelocation-model static -target-feature +single-float \
// RUN:   -fsyntax-only -DNEW_NAMES %s 2>&1 | FileCheck %s --check-prefix=ERR

// Like GNU as, the EABI uses the O32 register names: t0-t7 are $8-$15, and
// there are no a4-a7.

// CHECK-LABEL: define{{.*}} void @clobbers()
// CHECK:         call void asm sideeffect "", "~{$4},~{$7},~{$8},~{$12},~{$15},~{$24},~{$25}{{.*}}"()
void clobbers(void) {
  __asm__ volatile("" ::: "a0", "a3", "t0", "t4", "t7", "t8", "t9");
}

#ifdef NEW_NAMES
// ERR: error: unknown register name 'a4' in asm
void new_names(void) { __asm__ volatile("" ::: "a4"); }
#endif
