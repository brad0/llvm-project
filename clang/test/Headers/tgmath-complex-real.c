// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -isystem %S/Inputs/include \
// RUN:   -Wsystem-headers -fno-builtin -emit-llvm -disable-llvm-passes \
// RUN:   -o - %s | FileCheck %s

#include <tgmath.h>

// C11 7.25p5: carg(), cimag() and creal() of a real argument call the
// complex function.

float test_carg_float(float x) { return carg(x); }
double test_carg_double(double x) { return carg(x); }
long double test_carg_long_double(long double x) { return carg(x); }

float test_cimag_float(float x) { return cimag(x); }
double test_cimag_double(double x) { return cimag(x); }
long double test_cimag_long_double(long double x) { return cimag(x); }

float test_creal_float(float x) { return creal(x); }
double test_creal_double(double x) { return creal(x); }
long double test_creal_long_double(long double x) { return creal(x); }

// CHECK-LABEL: define internal float @_ZL9__tg_cargf(
// CHECK:         call float @cargf(

// CHECK-LABEL: define internal double @_ZL9__tg_cargd(
// CHECK:         call double @carg(

// CHECK-LABEL: define internal x86_fp80 @_ZL9__tg_carge(
// CHECK:         call x86_fp80 @cargl(

// CHECK-LABEL: define internal float @_ZL10__tg_cimagf(
// CHECK:         call float @cimagf(

// CHECK-LABEL: define internal double @_ZL10__tg_cimagd(
// CHECK:         call double @cimag(

// CHECK-LABEL: define internal x86_fp80 @_ZL10__tg_cimage(
// CHECK:         call x86_fp80 @cimagl(

// CHECK-LABEL: define internal float @_ZL10__tg_crealf(
// CHECK:         call float @crealf(

// CHECK-LABEL: define internal double @_ZL10__tg_creald(
// CHECK:         call double @creal(

// CHECK-LABEL: define internal x86_fp80 @_ZL10__tg_creale(
// CHECK:         call x86_fp80 @creall(
