// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -std=c23 -fsyntax-only \
// RUN:   -isystem %S/Inputs/tgmath-c23 -isystem %S/Inputs/include \
// RUN:   -Wsystem-headers -verify %s
// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -std=gnu17 -D_GNU_SOURCE \
// RUN:   -DTEST_GLIBC -DTEST_FLOATN -fsyntax-only \
// RUN:   -isystem %S/Inputs/tgmath-c23 -isystem %S/Inputs/include \
// RUN:   -Wsystem-headers -verify %s
// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -std=c23 -DTEST_FLOATN \
// RUN:   -fsyntax-only -isystem %S/Inputs/tgmath-c23 \
// RUN:   -isystem %S/Inputs/include -Wsystem-headers -verify %s
// RUN: %clang_cc1 -triple aarch64-unknown-linux-gnu -std=gnu17 -D_GNU_SOURCE \
// RUN:   -DTEST_GLIBC -DTEST_FLOATN -fsyntax-only \
// RUN:   -isystem %S/Inputs/tgmath-c23 -isystem %S/Inputs/include \
// RUN:   -Wsystem-headers -verify %s
// RUN: %clang_cc1 -triple powerpc64le-unknown-linux-gnu \
// RUN:   -target-feature +float128 -std=gnu17 -D_GNU_SOURCE -DTEST_GLIBC \
// RUN:   -DTEST_FLOATN -fsyntax-only -isystem %S/Inputs/tgmath-c23 \
// RUN:   -isystem %S/Inputs/include -Wsystem-headers -verify %s
// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -std=c17 -DTEST_C17 \
// RUN:   -fsyntax-only -isystem %S/Inputs/tgmath-c23 \
// RUN:   -isystem %S/Inputs/include -Wsystem-headers -verify %s
// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -std=gnu17 -D_GNU_SOURCE \
// RUN:   -DTEST_GLIBC -DTEST_FLOATN -isystem %S/Inputs/tgmath-c23 \
// RUN:   -isystem %S/Inputs/include -Wsystem-headers -emit-llvm \
// RUN:   -disable-llvm-passes -o - %s | FileCheck %s
// expected-no-diagnostics

#include <tgmath.h>

#ifdef TEST_C17

// Without C23, _GNU_SOURCE or __STDC_WANT_IEC_60559_*_EXT__, the C23 names
// are not reserved.
#if defined(acospi) || defined(fmaximum) || defined(roundeven) ||              \
    defined(fadd) || defined(dadd) || defined(fmaxmag)
#error "C23 macro defined"
#endif

#else

#define SAME(E, T) _Static_assert(_Generic((E), T: 1, default: 0), #E)

float f;
double d;
long double ld;
int i;
unsigned u;
long long ll;
float _Complex fc;
double _Complex dc;
long double _Complex ldc;

// Real functions added in C23 and TS 18661.

#define TEST1(fn)                                                              \
  SAME(fn(f), float);                                                          \
  SAME(fn(d), double);                                                         \
  SAME(fn(ld), long double);                                                   \
  SAME(fn(i), double)

TEST1(acospi);
TEST1(asinpi);
TEST1(atanpi);
TEST1(cospi);
TEST1(exp10);
TEST1(exp10m1);
TEST1(exp2m1);
TEST1(log10p1);
TEST1(log2p1);
TEST1(logp1);
TEST1(nextdown);
TEST1(nextup);
TEST1(roundeven);
TEST1(rsqrt);
TEST1(sinpi);
TEST1(tanpi);

#define TEST2(fn)                                                              \
  SAME(fn(f, f), float);                                                       \
  SAME(fn(f, d), double);                                                      \
  SAME(fn(d, ld), long double);                                                \
  SAME(fn(f, i), double);                                                      \
  SAME(fn(i, ld), long double)

TEST2(atan2pi);
TEST2(fmaximum);
TEST2(fmaximum_mag);
TEST2(fmaximum_mag_num);
TEST2(fmaximum_num);
TEST2(fminimum);
TEST2(fminimum_mag);
TEST2(fminimum_mag_num);
TEST2(fminimum_num);
TEST2(powr);

#define TESTN(fn)                                                              \
  SAME(fn(f, ll), float);                                                      \
  SAME(fn(d, i), double);                                                      \
  SAME(fn(ld, ll), long double);                                               \
  SAME(fn(i, ll), double)

TESTN(compoundn);
TESTN(pown);
TESTN(rootn);

#define TESTFP(fn)                                                             \
  SAME(fn(f, i, u), float);                                                    \
  SAME(fn(d, i, u), double);                                                   \
  SAME(fn(ld, i, u), long double);                                             \
  SAME(fn(i, i, u), double)

TESTFP(fromfp);
TESTFP(fromfpx);
TESTFP(ufromfp);
TESTFP(ufromfpx);

SAME(llogb(f), long);
SAME(llogb(ld), long);
SAME(llogb(i), long);

// Narrowing to float and double.

#define TESTF(fn)                                                              \
  SAME(fn(f, f), float);                                                       \
  SAME(fn(d, i), float);                                                       \
  SAME(fn(ld, d), float)
#define TESTD(fn)                                                              \
  SAME(fn(f, f), double);                                                      \
  SAME(fn(d, i), double);                                                      \
  SAME(fn(ld, d), double)

TESTF(fadd);
TESTF(fsub);
TESTF(fmul);
TESTF(fdiv);
TESTD(dadd);
TESTD(dsub);
TESTD(dmul);
TESTD(ddiv);
SAME(ffma(f, d, i), float);
SAME(dfma(f, d, ld), double);
SAME(fsqrt(ld), float);
SAME(dsqrt(i), double);

// GNU extension: complex integer types are promoted to double _Complex.

int _Complex ic;
unsigned char _Complex ucc;
long long _Complex llc;
__int128 _Complex i128c;

SAME(acos(ic), double _Complex);
SAME(exp(ucc), double _Complex);
SAME(pow(llc, fc), double _Complex);
SAME(sqrt(i128c), double _Complex);
SAME(fabs(ic), double);
SAME(creal(ic), double);
SAME(conj(i128c), double _Complex);

__int128 i128;
unsigned __int128 u128;

SAME(acos(i128), double);
SAME(pow(u128, f), double);
SAME(acospi(i128), double);

#endif

#ifdef TEST_FLOATN

_Float128 q;
__CFLOAT128 qc;

// _Float128 is a distinct type on x86_64 and on powerpc64le with IBM long
// double, and is long double on aarch64.

SAME(acospi(q), _Float128);
SAME(atan2pi(f, q), _Float128);
SAME(fmaximum(q, i), _Float128);
SAME(pown(q, ll), _Float128);
SAME(fromfp(q, i, u), _Float128);
SAME(llogb(q), long);

SAME(acos(q), _Float128);
SAME(acos(qc), __CFLOAT128);
SAME(pow(q, i), _Float128);
SAME(pow(q, fc), __CFLOAT128);
SAME(fabs(qc), _Float128);
SAME(carg(q), _Float128);
SAME(cimag(qc), _Float128);
SAME(creal(q), _Float128);
SAME(conj(q), __CFLOAT128);
SAME(cproj(qc), __CFLOAT128);
SAME(fma(q, d, f), _Float128);
SAME(frexp(q, &i), _Float128);
SAME(ilogb(q), int);
SAME(ldexp(q, i), _Float128);
SAME(llrint(q), long long);
SAME(lround(q), long);
SAME(remquo(q, f, &i), _Float128);
SAME(scalbln(q, 1L), _Float128);
#if __LDBL_MANT_DIG__ != 106
SAME(pow(ld, q), _Float128);
#endif

// C23 Annex X narrowing macros.

SAME(f32add(d, d), _Float32);
#ifndef __LONG_DOUBLE_IBM128__
SAME(f32sub(ld, f), _Float32);
SAME(f32xsub(ld, ld), _Float32x);
SAME(f64sub(ld, i), _Float64);
SAME(f64xsub(ld, f), _Float64x);
#endif
SAME(f32mul(q, q), _Float32);
SAME(f32fma(f, d, q), _Float32);
SAME(f32sqrt(i), _Float32);
SAME(f32xdiv(d, d), _Float32x);
SAME(f32xsqrt(q), _Float32x);
SAME(f64add(f, d), _Float64);
SAME(f64fma(q, q, q), _Float64);
SAME(f64xadd(d, d), _Float64x);
SAME(f64xsqrt(q), _Float64x);

#endif

#ifdef TEST_GLIBC
// GNU extensions, and fmax and fmin for _Float128, which C23 does not have.

SAME(log10(dc), double _Complex);
SAME(scalb(f, f), float);
SAME(scalb(i, ld), long double);
SAME(fmaxmag(f, d), double);
#ifdef TEST_FLOATN
SAME(log10(qc), __CFLOAT128);
SAME(fmaxmag(f, q), _Float128);
SAME(fmax(q, d), _Float128);
SAME(fmin(i, q), _Float128);
#endif
#endif

#if defined(TEST_FLOATN) && defined(__x86_64__)
// The function chosen for each argument type, with _Float128 being
// __float128 on x86_64.

// CHECK-LABEL: define {{.*}} @test_acospi(
// CHECK: call float @acospif(
// CHECK: call double @acospi(
// CHECK: call x86_fp80 @acospil(
// CHECK: call fp128 @acospif128(
// CHECK: call double @acospi(
void test_acospi(void) {
  f = acospi(f);
  d = acospi(d);
  ld = acospi(ld);
  q = acospi(q);
  d = acospi(i);
}

// CHECK-LABEL: define {{.*}} @test_fadd(
// CHECK: call float @fadd(
// CHECK: call float @fadd(
// CHECK: call float @faddl(
// CHECK: call double @daddl(
void test_fadd(void) {
  f = fadd(f, f);
  f = fadd(d, i);
  f = fadd(ld, d);
  d = dadd(d, d);
}

// CHECK-LABEL: define {{.*}} @test_f32add(
// CHECK: call float @f32addf64(
// CHECK: call float @f32addf64(
// CHECK: call float @f32addf128(
// CHECK: call float @f32addf128(
void test_f32add(void) {
  f = f32add(f, f);
  f = f32add(d, i);
  f = f32add(ld, ld);
  f = f32add(q, d);
}

// CHECK-LABEL: define {{.*}} @test_f32xadd(
// CHECK: call double @f32xaddf64x(
// CHECK: call double @f32xaddf64x(
// CHECK: call double @f32xaddf128(
void test_f32xadd(void) {
  d = f32xadd(d, d);
  d = f32xadd(ld, f);
  d = f32xadd(q, q);
}

// CHECK-LABEL: define {{.*}} @test_f64add(
// CHECK: call double @f64addf128(
// CHECK: call double @f64addf128(
// CHECK: call x86_fp80 @f64xaddf128(
void test_f64add(void) {
  d = f64add(d, d);
  d = f64add(ld, q);
  ld = f64xadd(ld, ld);
}

#endif

#if defined(TEST_FLOATN) && defined(TEST_GLIBC) && defined(__x86_64__)
// CHECK-LABEL: define {{.*}} @test_gnu(
// CHECK: call float @scalbf(
// CHECK: call x86_fp80 @scalbl(
// CHECK: call fp128 @fmaxmagf128(
void test_gnu(void) {
  f = scalb(f, f);
  ld = scalb(d, ld);
  q = fmaxmag(q, d);
}
#endif
