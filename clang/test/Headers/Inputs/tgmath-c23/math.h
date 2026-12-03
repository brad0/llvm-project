#pragma once

// What a C library with the C23 functions declares, and with the _FloatN and
// _FloatNx functions when TEST_FLOATN is defined.

#include_next <math.h>

#ifdef TEST_GLIBC
#define __GLIBC__ 2
#define __USE_GNU 1
#define __USE_MISC 1
double _Complex clog10(double _Complex);
float _Complex clog10f(float _Complex);
long double _Complex clog10l(long double _Complex);
#endif

#define DECL1(T, S, f) T f##S(T);
#define DECL2(T, S, f) T f##S(T, T);
#define DECLN(T, S, f) T f##S(T, long long);
#define DECLFP(T, S, f) T f##S(T, int, unsigned int);
#define DECLLOGB(T, S, f) long f##S(T);

#define DECL_ALL(T, S)                                                         \
  DECL1(T, S, acospi)                                                          \
  DECL1(T, S, asinpi)                                                          \
  DECL1(T, S, atanpi)                                                          \
  DECL1(T, S, cospi)                                                           \
  DECL1(T, S, exp10)                                                           \
  DECL1(T, S, exp10m1)                                                         \
  DECL1(T, S, exp2m1)                                                          \
  DECL1(T, S, log10p1)                                                         \
  DECL1(T, S, log2p1)                                                          \
  DECL1(T, S, logp1)                                                           \
  DECL1(T, S, nextdown)                                                        \
  DECL1(T, S, nextup)                                                          \
  DECL1(T, S, roundeven)                                                       \
  DECL1(T, S, rsqrt)                                                           \
  DECL1(T, S, sinpi)                                                           \
  DECL1(T, S, tanpi)                                                           \
  DECL2(T, S, atan2pi)                                                         \
  DECL2(T, S, fmaximum)                                                        \
  DECL2(T, S, fmaximum_mag)                                                    \
  DECL2(T, S, fmaximum_mag_num)                                                \
  DECL2(T, S, fmaximum_num)                                                    \
  DECL2(T, S, fminimum)                                                        \
  DECL2(T, S, fminimum_mag)                                                    \
  DECL2(T, S, fminimum_mag_num)                                                \
  DECL2(T, S, fminimum_num)                                                    \
  DECL2(T, S, fmaxmag)                                                         \
  DECL2(T, S, fminmag)                                                         \
  DECL2(T, S, powr)                                                            \
  DECLN(T, S, compoundn)                                                       \
  DECLN(T, S, pown)                                                            \
  DECLN(T, S, rootn)                                                           \
  DECLFP(T, S, fromfp)                                                         \
  DECLFP(T, S, fromfpx)                                                        \
  DECLFP(T, S, ufromfp)                                                        \
  DECLFP(T, S, ufromfpx)                                                       \
  DECLLOGB(T, S, llogb)

DECL_ALL(float, f)
DECL_ALL(double, )
DECL_ALL(long double, l)

float scalbf(float, float);
double scalb(double, double);
long double scalbl(long double, long double);

float fadd(double, double);
float fsub(double, double);
float fmul(double, double);
float fdiv(double, double);
float ffma(double, double, double);
float fsqrt(double);
float faddl(long double, long double);
float fsubl(long double, long double);
float fmull(long double, long double);
float fdivl(long double, long double);
float ffmal(long double, long double, long double);
float fsqrtl(long double);
double daddl(long double, long double);
double dsubl(long double, long double);
double dmull(long double, long double);
double ddivl(long double, long double);
double dfmal(long double, long double, long double);
double dsqrtl(long double);

#ifdef TEST_FLOATN
#if __LDBL_MANT_DIG__ == 113
typedef long double _Float128;
#define __CFLOAT128 long double _Complex
#else
typedef __float128 _Float128;
#define __CFLOAT128 __float128 _Complex
#endif
typedef float _Float32;
typedef double _Float64;
typedef double _Float32x;
#if __LDBL_MANT_DIG__ >= 64 && __LDBL_MAX_EXP__ >= 16384
typedef long double _Float64x;
#else
typedef _Float128 _Float64x;
#endif

#define HUGE_VAL_F32 (__builtin_huge_valf())
#define HUGE_VAL_F64 (__builtin_huge_val())
#define HUGE_VAL_F32X (__builtin_huge_val())
#define HUGE_VAL_F64X ((_Float64x)__builtin_huge_vall())
#define HUGE_VAL_F128 ((_Float128)__builtin_huge_vall())

_Float128 acosf128(_Float128);
_Float128 acoshf128(_Float128);
_Float128 asinf128(_Float128);
_Float128 asinhf128(_Float128);
_Float128 atan2f128(_Float128, _Float128);
_Float128 atanf128(_Float128);
_Float128 atanhf128(_Float128);
_Float128 cbrtf128(_Float128);
_Float128 ceilf128(_Float128);
_Float128 copysignf128(_Float128, _Float128);
_Float128 cosf128(_Float128);
_Float128 coshf128(_Float128);
_Float128 erfcf128(_Float128);
_Float128 erff128(_Float128);
_Float128 exp2f128(_Float128);
_Float128 expf128(_Float128);
_Float128 expm1f128(_Float128);
_Float128 fabsf128(_Float128);
_Float128 fdimf128(_Float128, _Float128);
_Float128 floorf128(_Float128);
_Float128 fmaf128(_Float128, _Float128, _Float128);
_Float128 fmaxf128(_Float128, _Float128);
_Float128 fminf128(_Float128, _Float128);
_Float128 fmodf128(_Float128, _Float128);
_Float128 frexpf128(_Float128, int *);
_Float128 hypotf128(_Float128, _Float128);
_Float128 ldexpf128(_Float128, int);
_Float128 lgammaf128(_Float128);
_Float128 log10f128(_Float128);
_Float128 log1pf128(_Float128);
_Float128 log2f128(_Float128);
_Float128 logbf128(_Float128);
_Float128 logf128(_Float128);
_Float128 nearbyintf128(_Float128);
_Float128 nextafterf128(_Float128, _Float128);
_Float128 powf128(_Float128, _Float128);
_Float128 remainderf128(_Float128, _Float128);
_Float128 remquof128(_Float128, _Float128, int *);
_Float128 rintf128(_Float128);
_Float128 roundf128(_Float128);
_Float128 scalblnf128(_Float128, long);
_Float128 scalbnf128(_Float128, int);
_Float128 sinf128(_Float128);
_Float128 sinhf128(_Float128);
_Float128 sqrtf128(_Float128);
_Float128 tanf128(_Float128);
_Float128 tanhf128(_Float128);
_Float128 tgammaf128(_Float128);
_Float128 truncf128(_Float128);
int ilogbf128(_Float128);
long long llrintf128(_Float128);
long long llroundf128(_Float128);
long lrintf128(_Float128);
long lroundf128(_Float128);

_Float128 cabsf128(__CFLOAT128);
_Float128 cargf128(__CFLOAT128);
_Float128 cimagf128(__CFLOAT128);
_Float128 crealf128(__CFLOAT128);
__CFLOAT128 cacosf128(__CFLOAT128);
__CFLOAT128 cacoshf128(__CFLOAT128);
__CFLOAT128 casinf128(__CFLOAT128);
__CFLOAT128 casinhf128(__CFLOAT128);
__CFLOAT128 catanf128(__CFLOAT128);
__CFLOAT128 catanhf128(__CFLOAT128);
__CFLOAT128 ccosf128(__CFLOAT128);
__CFLOAT128 ccoshf128(__CFLOAT128);
__CFLOAT128 cexpf128(__CFLOAT128);
__CFLOAT128 clog10f128(__CFLOAT128);
__CFLOAT128 clogf128(__CFLOAT128);
__CFLOAT128 conjf128(__CFLOAT128);
__CFLOAT128 cpowf128(__CFLOAT128, __CFLOAT128);
__CFLOAT128 cprojf128(__CFLOAT128);
__CFLOAT128 csinf128(__CFLOAT128);
__CFLOAT128 csinhf128(__CFLOAT128);
__CFLOAT128 csqrtf128(__CFLOAT128);
__CFLOAT128 ctanf128(__CFLOAT128);
__CFLOAT128 ctanhf128(__CFLOAT128);

DECL_ALL(_Float128, f128)

#define DECL_NARROW(R, f, A, S)                                                \
  R f##add##S(A, A);                                                           \
  R f##sub##S(A, A);                                                           \
  R f##mul##S(A, A);                                                           \
  R f##div##S(A, A);                                                           \
  R f##fma##S(A, A, A);                                                        \
  R f##sqrt##S(A);

DECL_NARROW(_Float32, f32, _Float32x, f32x)
DECL_NARROW(_Float32, f32, _Float64, f64)
DECL_NARROW(_Float32, f32, _Float64x, f64x)
DECL_NARROW(_Float32, f32, _Float128, f128)
DECL_NARROW(_Float32x, f32x, _Float64, f64)
DECL_NARROW(_Float32x, f32x, _Float64x, f64x)
DECL_NARROW(_Float32x, f32x, _Float128, f128)
DECL_NARROW(_Float64, f64, _Float64x, f64x)
DECL_NARROW(_Float64, f64, _Float128, f128)
DECL_NARROW(_Float64x, f64x, _Float128, f128)

#undef DECL_NARROW
#endif

#undef DECL1
#undef DECL2
#undef DECLN
#undef DECLFP
#undef DECLLOGB
#undef DECL_ALL
