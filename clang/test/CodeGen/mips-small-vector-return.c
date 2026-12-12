// RUN: %clang_cc1 -triple mips64-unknown-linux -target-abi n32 -emit-llvm -o - %s \
// RUN:   | FileCheck %s
// RUN: %clang_cc1 -triple mips64-unknown-linux -target-abi n64 -emit-llvm -o - %s \
// RUN:   | FileCheck %s
// RUN: %clang_cc1 -triple mips64el-unknown-linux -target-abi n64 -emit-llvm -o - %s \
// RUN:   | FileCheck %s
// RUN: %clang_cc1 -triple mips64-unknown-linux -target-abi n64 -fclang-abi-compat=23 \
// RUN:   -emit-llvm -o - %s | FileCheck %s --check-prefix=COMPAT23

// GCC returns a small aggregate in the upper bits of $2 on big-endian N32 and
// N64, but a vector that is smaller than a GPR in the low bits. Clang 23 and
// before also returned such vectors in the upper bits.

typedef char v2i8 __attribute__((vector_size(2)));
typedef short v2i16 __attribute__((vector_size(4)));
typedef float v1f32 __attribute__((vector_size(4)));
typedef int v2i32 __attribute__((vector_size(8)));

// CHECK:    define {{(dso_local )?}}{ i16 } @ret_v2i8(
// COMPAT23: define {{(dso_local )?}}inreg { i16 } @ret_v2i8(
v2i8 ret_v2i8(v2i8 *p) { return *p; }

// CHECK:    define {{(dso_local )?}}{ i32 } @ret_v2i16(
// COMPAT23: define {{(dso_local )?}}inreg { i32 } @ret_v2i16(
v2i16 ret_v2i16(v2i16 *p) { return *p; }

// CHECK:    define {{(dso_local )?}}{ i32 } @ret_v1f32(
// COMPAT23: define {{(dso_local )?}}inreg { i32 } @ret_v1f32(
v1f32 ret_v1f32(v1f32 *p) { return *p; }

// A vector that fills a GPR is not affected.

// CHECK:    define {{(dso_local )?}}inreg { i64 } @ret_v2i32(
// COMPAT23: define {{(dso_local )?}}inreg { i64 } @ret_v2i32(
v2i32 ret_v2i32(v2i32 *p) { return *p; }
