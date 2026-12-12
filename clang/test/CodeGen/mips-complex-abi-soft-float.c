// RUN: %clang_cc1 -triple mips64-none-linux-gnu -target-abi n32 \
// RUN:   -target-feature +soft-float -mfloat-abi soft -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=GPR64
// RUN: %clang_cc1 -triple mips64-none-linux-gnu -target-abi n64 \
// RUN:   -target-feature +soft-float -mfloat-abi soft -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=GPR64
// RUN: %clang_cc1 -triple mips64el-none-linux-gnu -target-abi n64 \
// RUN:   -target-feature +soft-float -mfloat-abi soft -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=GPR64
// RUN: %clang_cc1 -triple mips-none-linux-gnu \
// RUN:   -target-feature +soft-float -mfloat-abi soft -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=GPR32

// RUN: %clang_cc1 -triple mips64-none-linux-gnu -target-abi n64 \
// RUN:   -target-feature +soft-float -mfloat-abi soft -fclang-abi-compat=23 \
// RUN:   -emit-llvm -o - %s | FileCheck %s --check-prefixes=COMPAT23

// With soft-float there are no FPRs, and GCC passes and returns a
// `_Complex float` on N32 and N64 like an integer of the same size, packed
// into one GPR. Clang 23 and before used two GPRs.

// GPR64-LABEL:    define{{.*}} i64 @ret_complex_float(
// GPR32-LABEL:    define{{.*}} { float, float } @ret_complex_float(
// COMPAT23-LABEL: define{{.*}} { float, float } @ret_complex_float(
_Complex float ret_complex_float(void) { return 0; }

// GPR64-LABEL:    define{{.*}} { double, double } @ret_complex_double(
// GPR32-LABEL:    define{{.*}} { double, double } @ret_complex_double(
// COMPAT23-LABEL: define{{.*}} { double, double } @ret_complex_double(
_Complex double ret_complex_double(void) { return 0; }

// GPR64-LABEL:    define{{.*}} void @arg_complex_float(i64 inreg noundef %c.coerce)
// GPR32-LABEL:    define{{.*}} void @arg_complex_float(i32 inreg noundef %c.coerce0, i32 inreg noundef %c.coerce1)
// COMPAT23-LABEL: define{{.*}} void @arg_complex_float(float inreg noundef %c.coerce0, float inreg noundef %c.coerce1)
void arg_complex_float(_Complex float c) {}

// GPR64-LABEL:    define{{.*}} void @arg_complex_double(i64 inreg noundef %c.coerce0, i64 inreg noundef %c.coerce1)
// COMPAT23-LABEL: define{{.*}} void @arg_complex_double(double inreg noundef %c.coerce0, double inreg noundef %c.coerce1)
void arg_complex_double(_Complex double c) {}

// Each `_Complex float` takes one argument slot, so the fourth one is still
// in a GPR.

// GPR64-LABEL:    define{{.*}} void @arg_complex_float_after_3(i64 inreg noundef %p0.coerce, i64 inreg noundef %p1.coerce, i64 inreg noundef %p2.coerce, i64 inreg noundef %c.coerce)
void arg_complex_float_after_3(_Complex float p0, _Complex float p1, _Complex float p2, _Complex float c) {}
