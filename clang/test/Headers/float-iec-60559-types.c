// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -fsyntax-only -verify \
// RUN:   -ffreestanding %s
// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -fsyntax-only -verify \
// RUN:   -ffreestanding -xc++ -std=c++17 %s
// RUN: %clang_cc1 -triple aarch64-unknown-linux-gnu -fsyntax-only -verify \
// RUN:   -ffreestanding %s
// RUN: %clang_cc1 -triple aarch64-unknown-linux-gnu -fsyntax-only -verify \
// RUN:   -ffreestanding -xc++ -std=c++17 %s
// RUN: %clang_cc1 -triple powerpc64le-unknown-linux-gnu \
// RUN:   -target-feature +float128 -fsyntax-only -verify -ffreestanding %s
// RUN: %clang_cc1 -triple armv7-unknown-linux-gnueabihf -fsyntax-only -verify \
// RUN:   -ffreestanding %s
// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -fsyntax-only -verify \
// RUN:   -ffreestanding -DNO_WANT %s
// expected-no-diagnostics

#ifndef NO_WANT
#define __STDC_WANT_IEC_60559_TYPES_EXT__
#endif
#include <float.h>

#ifdef NO_WANT

#if defined(FLT32_MANT_DIG) || defined(FLT64_MANT_DIG) ||                      \
    defined(FLT128_MANT_DIG) || defined(FLT32X_MANT_DIG) ||                    \
    defined(FLT64X_MANT_DIG)
#error "_FloatN macros defined without __STDC_WANT_IEC_60559_TYPES_EXT__"
#endif

#else

#define CHECK_FORMAT(N, MANT, MAX_EXP, MIN_EXP, DIG, DECIMAL_DIG, MAX_10_EXP,  \
                     MIN_10_EXP)                                               \
  _Static_assert(FLT##N##_MANT_DIG == MANT, "");                               \
  _Static_assert(FLT##N##_MAX_EXP == MAX_EXP, "");                             \
  _Static_assert(FLT##N##_MIN_EXP == MIN_EXP, "");                             \
  _Static_assert(FLT##N##_DIG == DIG, "");                                     \
  _Static_assert(FLT##N##_DECIMAL_DIG == DECIMAL_DIG, "");                     \
  _Static_assert(FLT##N##_MAX_10_EXP == MAX_10_EXP, "");                       \
  _Static_assert(FLT##N##_MIN_10_EXP == MIN_10_EXP, "")

#define BINARY32 24, 128, -125, 6, 9, 38, -37
#define BINARY64 53, 1024, -1021, 15, 17, 308, -307
#define X87 64, 16384, -16381, 18, 21, 4932, -4931
#define BINARY128 113, 16384, -16381, 33, 36, 4932, -4931

#define CHECK(N, F) CHECK_FORMAT(N, F)

CHECK(32, BINARY32);
CHECK(64, BINARY64);
CHECK(32X, BINARY64);

#if defined(__x86_64__)
CHECK(64X, X87);
CHECK(128, BINARY128);
#elif defined(__aarch64__) || defined(__powerpc64__)
CHECK(64X, BINARY128);
CHECK(128, BINARY128);
#else
#if defined(FLT64X_MANT_DIG) || defined(FLT128_MANT_DIG)
#error "no _Float64x or _Float128 format"
#endif
#endif

#ifdef __cplusplus
static_assert(FLT32_MAX == FLT_MAX && FLT32_EPSILON == FLT_EPSILON &&
                  FLT32_MIN == FLT_MIN && FLT32_TRUE_MIN == FLT_TRUE_MIN,
              "");
static_assert(FLT64_MAX == DBL_MAX && FLT64_EPSILON == DBL_EPSILON &&
                  FLT64_MIN == DBL_MIN && FLT64_TRUE_MIN == DBL_TRUE_MIN,
              "");
static_assert(FLT64X_MAX == LDBL_MAX && FLT64X_EPSILON == LDBL_EPSILON &&
                  FLT64X_MIN == LDBL_MIN && FLT64X_TRUE_MIN == LDBL_TRUE_MIN,
              "");
#ifdef __x86_64__
// binary128 values, with x87 long double for the powers of 2.
static_assert(FLT128_EPSILON == 0x1p-112, "");
static_assert(FLT128_MIN == 0x1p-16382L, "");
static_assert(FLT128_TRUE_MIN == FLT128_MIN * FLT128_EPSILON, "");
static_assert(FLT128_MAX == (2 - FLT128_EPSILON) * (__float128)0x1p16383L, "");
#else
static_assert(FLT128_MAX == LDBL_MAX && FLT128_EPSILON == LDBL_EPSILON &&
                  FLT128_MIN == LDBL_MIN && FLT128_TRUE_MIN == LDBL_TRUE_MIN,
              "");
#endif
#endif

#endif
