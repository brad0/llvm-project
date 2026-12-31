// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu ultrasparc -ffreestanding -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu ultrasparc3 -ffreestanding -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu niagara4 -ffreestanding -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu m8 -ffreestanding -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple sparc-unknown-linux-gnu -target-cpu m8 -ffreestanding -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple sparc-unknown-linux-gnu -ffreestanding -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu m8 -ffreestanding -emit-llvm -o - %s | FileCheck %s

// expected-no-diagnostics

#include <visintrin.h>

#if defined(__VIS__) && __VIS__ >= 0x400
// CHECK-LABEL: @add(
// CHECK: add <4 x i16>
__v4hi add(__v4hi a, __v4hi b) { return __vis_fpadd16(a, b); }

// CHECK-LABEL: @merge(
// CHECK: shufflevector <4 x i8> %{{.*}}, <4 x i8> %{{.*}}, <8 x i32> <i32 0, i32 4, i32 1, i32 5, i32 2, i32 6, i32 3, i32 7>
__v8qi merge(__v4qi a, __v4qi b) { return __vis_fpmerge(a, b); }

#ifdef __arch64__
// CHECK-LABEL: @cmp(
// CHECK: call i64 @llvm.sparc.vis.fpcmpule16(
long cmp(__v4hi a, __v4hi b) { return __vis_fpcmpule16(a, b); }
#endif
#endif
