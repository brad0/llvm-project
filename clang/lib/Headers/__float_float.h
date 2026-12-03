/*===---- __float_float.h --------------------------------------------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __CLANG_FLOAT_FLOAT_H
#define __CLANG_FLOAT_FLOAT_H

#if (defined(__MINGW32__) || defined(_MSC_VER) || defined(_AIX)) &&            \
    __STDC_HOSTED__

/* Undefine anything that we'll be redefining below. */
#  undef FLT_EVAL_METHOD
#  undef FLT_ROUNDS
#  undef FLT_RADIX
#  undef FLT_MANT_DIG
#  undef DBL_MANT_DIG
#  undef LDBL_MANT_DIG
#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 199901L) ||              \
    !defined(__STRICT_ANSI__) ||                                               \
    (defined(__cplusplus) && __cplusplus >= 201103L) ||                        \
    (__STDC_HOSTED__ && defined(_AIX) && defined(_ALL_SOURCE))
#    undef DECIMAL_DIG
#  endif
#  undef FLT_DIG
#  undef DBL_DIG
#  undef LDBL_DIG
#  undef FLT_MIN_EXP
#  undef DBL_MIN_EXP
#  undef LDBL_MIN_EXP
#  undef FLT_MIN_10_EXP
#  undef DBL_MIN_10_EXP
#  undef LDBL_MIN_10_EXP
#  undef FLT_MAX_EXP
#  undef DBL_MAX_EXP
#  undef LDBL_MAX_EXP
#  undef FLT_MAX_10_EXP
#  undef DBL_MAX_10_EXP
#  undef LDBL_MAX_10_EXP
#  undef FLT_MAX
#  undef DBL_MAX
#  undef LDBL_MAX
#  undef FLT_EPSILON
#  undef DBL_EPSILON
#  undef LDBL_EPSILON
#  undef FLT_MIN
#  undef DBL_MIN
#  undef LDBL_MIN
#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L) ||              \
    !defined(__STRICT_ANSI__) ||                                               \
    (defined(__cplusplus) && __cplusplus >= 201703L) ||                        \
    (__STDC_HOSTED__ && defined(_AIX) && defined(_ALL_SOURCE))
#    undef FLT_TRUE_MIN
#    undef DBL_TRUE_MIN
#    undef LDBL_TRUE_MIN
#    undef FLT_DECIMAL_DIG
#    undef DBL_DECIMAL_DIG
#    undef LDBL_DECIMAL_DIG
#    undef FLT_HAS_SUBNORM
#    undef DBL_HAS_SUBNORM
#    undef LDBL_HAS_SUBNORM
#  endif
#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L) ||              \
    !defined(__STRICT_ANSI__)
#    undef FLT_NORM_MAX
#    undef DBL_NORM_MAX
#    undef LDBL_NORM_MAX
#endif
#endif

#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L) ||              \
    !defined(__STRICT_ANSI__)
#  undef FLT_SNAN
#  undef DBL_SNAN
#  undef LDBL_SNAN
#endif

/* Characteristics of floating point types, C99 5.2.4.2.2 */

#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 199901L) ||              \
    (defined(__cplusplus) && __cplusplus >= 201103L)
#define FLT_EVAL_METHOD __FLT_EVAL_METHOD__
#endif
#define FLT_ROUNDS (__builtin_flt_rounds())
#define FLT_RADIX __FLT_RADIX__

#define FLT_MANT_DIG __FLT_MANT_DIG__
#define DBL_MANT_DIG __DBL_MANT_DIG__
#define LDBL_MANT_DIG __LDBL_MANT_DIG__

#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 199901L) ||              \
    !defined(__STRICT_ANSI__) ||                                               \
    (defined(__cplusplus) && __cplusplus >= 201103L) ||                        \
    (__STDC_HOSTED__ && defined(_AIX) && defined(_ALL_SOURCE))
#  define DECIMAL_DIG __DECIMAL_DIG__
#endif

#define FLT_DIG __FLT_DIG__
#define DBL_DIG __DBL_DIG__
#define LDBL_DIG __LDBL_DIG__

#define FLT_MIN_EXP __FLT_MIN_EXP__
#define DBL_MIN_EXP __DBL_MIN_EXP__
#define LDBL_MIN_EXP __LDBL_MIN_EXP__

#define FLT_MIN_10_EXP __FLT_MIN_10_EXP__
#define DBL_MIN_10_EXP __DBL_MIN_10_EXP__
#define LDBL_MIN_10_EXP __LDBL_MIN_10_EXP__

#define FLT_MAX_EXP __FLT_MAX_EXP__
#define DBL_MAX_EXP __DBL_MAX_EXP__
#define LDBL_MAX_EXP __LDBL_MAX_EXP__

#define FLT_MAX_10_EXP __FLT_MAX_10_EXP__
#define DBL_MAX_10_EXP __DBL_MAX_10_EXP__
#define LDBL_MAX_10_EXP __LDBL_MAX_10_EXP__

#define FLT_MAX __FLT_MAX__
#define DBL_MAX __DBL_MAX__
#define LDBL_MAX __LDBL_MAX__

#define FLT_EPSILON __FLT_EPSILON__
#define DBL_EPSILON __DBL_EPSILON__
#define LDBL_EPSILON __LDBL_EPSILON__

#define FLT_MIN __FLT_MIN__
#define DBL_MIN __DBL_MIN__
#define LDBL_MIN __LDBL_MIN__

#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L) ||              \
    !defined(__STRICT_ANSI__) ||                                               \
    (defined(__cplusplus) && __cplusplus >= 201703L) ||                        \
    (__STDC_HOSTED__ && defined(_AIX) && defined(_ALL_SOURCE))
#  define FLT_TRUE_MIN __FLT_DENORM_MIN__
#  define DBL_TRUE_MIN __DBL_DENORM_MIN__
#  define LDBL_TRUE_MIN __LDBL_DENORM_MIN__
#  define FLT_DECIMAL_DIG __FLT_DECIMAL_DIG__
#  define DBL_DECIMAL_DIG __DBL_DECIMAL_DIG__
#  define LDBL_DECIMAL_DIG __LDBL_DECIMAL_DIG__
#  define FLT_HAS_SUBNORM __FLT_HAS_DENORM__
#  define DBL_HAS_SUBNORM __DBL_HAS_DENORM__
#  define LDBL_HAS_SUBNORM __LDBL_HAS_DENORM__
#endif

#if (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L) ||              \
    !defined(__STRICT_ANSI__)
   /* C23 5.2.5.3.2p28 */
#  define FLT_SNAN (__builtin_nansf(""))
#  define DBL_SNAN (__builtin_nans(""))
#  define LDBL_SNAN (__builtin_nansl(""))

   /* C23 5.2.5.3.3p32 */
#  define FLT_NORM_MAX __FLT_NORM_MAX__
#  define DBL_NORM_MAX __DBL_NORM_MAX__
#  define LDBL_NORM_MAX __LDBL_NORM_MAX__
#endif

#ifdef __STDC_WANT_IEC_60559_TYPES_EXT__
#  define FLT16_MANT_DIG    __FLT16_MANT_DIG__
#  define FLT16_DECIMAL_DIG __FLT16_DECIMAL_DIG__
#  define FLT16_DIG         __FLT16_DIG__
#  define FLT16_MIN_EXP     __FLT16_MIN_EXP__
#  define FLT16_MIN_10_EXP  __FLT16_MIN_10_EXP__
#  define FLT16_MAX_EXP     __FLT16_MAX_EXP__
#  define FLT16_MAX_10_EXP  __FLT16_MAX_10_EXP__
#  define FLT16_MAX         __FLT16_MAX__
#  define FLT16_EPSILON     __FLT16_EPSILON__
#  define FLT16_MIN         __FLT16_MIN__
#  define FLT16_TRUE_MIN    __FLT16_TRUE_MIN__

/* C23 Annex H: _Float32, _Float64, _Float128, _Float32x and _Float64x.
 * Clang does not have these types, but the C library can make them typedefs
 * of float, double, long double or __float128, which have these formats. */
#  if __FLT_MANT_DIG__ == 24 && __FLT_MAX_EXP__ == 128
#    define FLT32_MANT_DIG     __FLT_MANT_DIG__
#    define FLT32_DECIMAL_DIG  __FLT_DECIMAL_DIG__
#    define FLT32_DIG          __FLT_DIG__
#    define FLT32_MIN_EXP      __FLT_MIN_EXP__
#    define FLT32_MIN_10_EXP   __FLT_MIN_10_EXP__
#    define FLT32_MAX_EXP      __FLT_MAX_EXP__
#    define FLT32_MAX_10_EXP   __FLT_MAX_10_EXP__
#    define FLT32_MAX          __FLT_MAX__
#    define FLT32_EPSILON      __FLT_EPSILON__
#    define FLT32_MIN          __FLT_MIN__
#    define FLT32_TRUE_MIN     __FLT_DENORM_MIN__
#  endif

#  if __DBL_MANT_DIG__ == 53 && __DBL_MAX_EXP__ == 1024
#    define FLT64_MANT_DIG     __DBL_MANT_DIG__
#    define FLT64_DECIMAL_DIG  __DBL_DECIMAL_DIG__
#    define FLT64_DIG          __DBL_DIG__
#    define FLT64_MIN_EXP      __DBL_MIN_EXP__
#    define FLT64_MIN_10_EXP   __DBL_MIN_10_EXP__
#    define FLT64_MAX_EXP      __DBL_MAX_EXP__
#    define FLT64_MAX_10_EXP   __DBL_MAX_10_EXP__
#    define FLT64_MAX          __DBL_MAX__
#    define FLT64_EPSILON      __DBL_EPSILON__
#    define FLT64_MIN          __DBL_MIN__
#    define FLT64_TRUE_MIN     __DBL_DENORM_MIN__
#    define FLT32X_MANT_DIG    __DBL_MANT_DIG__
#    define FLT32X_DECIMAL_DIG __DBL_DECIMAL_DIG__
#    define FLT32X_DIG         __DBL_DIG__
#    define FLT32X_MIN_EXP     __DBL_MIN_EXP__
#    define FLT32X_MIN_10_EXP  __DBL_MIN_10_EXP__
#    define FLT32X_MAX_EXP     __DBL_MAX_EXP__
#    define FLT32X_MAX_10_EXP  __DBL_MAX_10_EXP__
#    define FLT32X_MAX         __DBL_MAX__
#    define FLT32X_EPSILON     __DBL_EPSILON__
#    define FLT32X_MIN         __DBL_MIN__
#    define FLT32X_TRUE_MIN    __DBL_DENORM_MIN__
#  elif __LDBL_MANT_DIG__ == 53 && __LDBL_MAX_EXP__ == 1024
#    define FLT64_MANT_DIG     __LDBL_MANT_DIG__
#    define FLT64_DECIMAL_DIG  __LDBL_DECIMAL_DIG__
#    define FLT64_DIG          __LDBL_DIG__
#    define FLT64_MIN_EXP      __LDBL_MIN_EXP__
#    define FLT64_MIN_10_EXP   __LDBL_MIN_10_EXP__
#    define FLT64_MAX_EXP      __LDBL_MAX_EXP__
#    define FLT64_MAX_10_EXP   __LDBL_MAX_10_EXP__
#    define FLT64_MAX          __LDBL_MAX__
#    define FLT64_EPSILON      __LDBL_EPSILON__
#    define FLT64_MIN          __LDBL_MIN__
#    define FLT64_TRUE_MIN     __LDBL_DENORM_MIN__
#  endif

#  if __LDBL_MANT_DIG__ == 113 && __LDBL_MAX_EXP__ == 16384
#    define FLT128_MANT_DIG    __LDBL_MANT_DIG__
#    define FLT128_DECIMAL_DIG __LDBL_DECIMAL_DIG__
#    define FLT128_DIG         __LDBL_DIG__
#    define FLT128_MIN_EXP     __LDBL_MIN_EXP__
#    define FLT128_MIN_10_EXP  __LDBL_MIN_10_EXP__
#    define FLT128_MAX_EXP     __LDBL_MAX_EXP__
#    define FLT128_MAX_10_EXP  __LDBL_MAX_10_EXP__
#    define FLT128_MAX         __LDBL_MAX__
#    define FLT128_EPSILON     __LDBL_EPSILON__
#    define FLT128_MIN         __LDBL_MIN__
#    define FLT128_TRUE_MIN    __LDBL_DENORM_MIN__
#  elif defined(__FLOAT128__)
#    define FLT128_MANT_DIG    113
#    define FLT128_DECIMAL_DIG 36
#    define FLT128_DIG         33
#    define FLT128_MIN_EXP     (-16381)
#    define FLT128_MIN_10_EXP  (-4931)
#    define FLT128_MAX_EXP     16384
#    define FLT128_MAX_10_EXP  4932
#    define FLT128_MAX         1.18973149535723176508575932662800702e+4932Q
#    define FLT128_EPSILON     1.92592994438723585305597794258492732e-34Q
#    define FLT128_MIN         3.36210314311209350626267781732175260e-4932Q
#    define FLT128_TRUE_MIN    6.47517511943802511092443895822764655e-4966Q
#  endif

#  if __LDBL_MANT_DIG__ >= 64 && __LDBL_MAX_EXP__ >= 16384
#    define FLT64X_MANT_DIG    __LDBL_MANT_DIG__
#    define FLT64X_DECIMAL_DIG __LDBL_DECIMAL_DIG__
#    define FLT64X_DIG         __LDBL_DIG__
#    define FLT64X_MIN_EXP     __LDBL_MIN_EXP__
#    define FLT64X_MIN_10_EXP  __LDBL_MIN_10_EXP__
#    define FLT64X_MAX_EXP     __LDBL_MAX_EXP__
#    define FLT64X_MAX_10_EXP  __LDBL_MAX_10_EXP__
#    define FLT64X_MAX         __LDBL_MAX__
#    define FLT64X_EPSILON     __LDBL_EPSILON__
#    define FLT64X_MIN         __LDBL_MIN__
#    define FLT64X_TRUE_MIN    __LDBL_DENORM_MIN__
#  elif defined(FLT128_MANT_DIG)
#    define FLT64X_MANT_DIG    FLT128_MANT_DIG
#    define FLT64X_DECIMAL_DIG FLT128_DECIMAL_DIG
#    define FLT64X_DIG         FLT128_DIG
#    define FLT64X_MIN_EXP     FLT128_MIN_EXP
#    define FLT64X_MIN_10_EXP  FLT128_MIN_10_EXP
#    define FLT64X_MAX_EXP     FLT128_MAX_EXP
#    define FLT64X_MAX_10_EXP  FLT128_MAX_10_EXP
#    define FLT64X_MAX         FLT128_MAX
#    define FLT64X_EPSILON     FLT128_EPSILON
#    define FLT64X_MIN         FLT128_MIN
#    define FLT64X_TRUE_MIN    FLT128_TRUE_MIN
#  endif
#endif /* __STDC_WANT_IEC_60559_TYPES_EXT__ */

#endif /* __CLANG_FLOAT_FLOAT_H */
