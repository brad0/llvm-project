/*===---- visintrin.h - SPARC VIS intrinsics -------------------------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __VISINTRIN_H
#define __VISINTRIN_H

#ifdef __VIS__

typedef int __v2si __attribute__((__vector_size__(8)));
typedef int __v1si __attribute__((__vector_size__(4)));
typedef short __v4hi __attribute__((__vector_size__(8)));
typedef short __v2hi __attribute__((__vector_size__(4)));
typedef unsigned char __v8qi __attribute__((__vector_size__(8)));
typedef unsigned char __v4qi __attribute__((__vector_size__(4)));
typedef long long __i64;

#define __DEFAULT_FN_ATTRS __attribute__((__always_inline__, __nodebug__))

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_faligndatadi(__i64 __a,
                                                              __i64 __b) {
  return __builtin_vis_faligndatadi(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_faligndatav2si(__v2si __a,
                                                                 __v2si __b) {
  return __builtin_vis_faligndatav2si(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_faligndatav4hi(__v4hi __a,
                                                                 __v4hi __b) {
  return __builtin_vis_faligndatav4hi(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_faligndatav8qi(__v8qi __a,
                                                                 __v8qi __b) {
  return __builtin_vis_faligndatav8qi(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fexpand(__v4qi __a) {
  return __builtin_vis_fexpand(__a);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fmul8x16(__v4qi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fmul8x16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fmul8x16au(__v4qi __a,
                                                             __v2hi __b) {
  return __builtin_vis_fmul8x16au(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fmul8x16al(__v4qi __a,
                                                             __v2hi __b) {
  return __builtin_vis_fmul8x16al(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fmul8sux16(__v8qi __a,
                                                             __v4hi __b) {
  return __builtin_vis_fmul8sux16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fmul8ulx16(__v8qi __a,
                                                             __v4hi __b) {
  return __builtin_vis_fmul8ulx16(__a, __b);
}

static __inline__ __v4qi __DEFAULT_FN_ATTRS __vis_fpack16(__v4hi __a) {
  return __builtin_vis_fpack16(__a);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpmerge(__v4qi __a,
                                                          __v4qi __b) {
  return __builtin_vis_fpmerge(__a, __b);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_pdist(__v8qi __a, __v8qi __b,
                                                       __i64 __c) {
  return __builtin_vis_pdist(__a, __b, __c);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpadd16(__v4hi __a,
                                                          __v4hi __b) {
  return __builtin_vis_fpadd16(__a, __b);
}

static __inline__ __v2hi __DEFAULT_FN_ATTRS __vis_fpadd16s(__v2hi __a,
                                                           __v2hi __b) {
  return __builtin_vis_fpadd16s(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpadd32(__v2si __a,
                                                          __v2si __b) {
  return __builtin_vis_fpadd32(__a, __b);
}

static __inline__ __v1si __DEFAULT_FN_ATTRS __vis_fpadd32s(__v1si __a,
                                                           __v1si __b) {
  return __builtin_vis_fpadd32s(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpsub16(__v4hi __a,
                                                          __v4hi __b) {
  return __builtin_vis_fpsub16(__a, __b);
}

static __inline__ __v2hi __DEFAULT_FN_ATTRS __vis_fpsub16s(__v2hi __a,
                                                           __v2hi __b) {
  return __builtin_vis_fpsub16s(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpsub32(__v2si __a,
                                                          __v2si __b) {
  return __builtin_vis_fpsub32(__a, __b);
}

static __inline__ __v1si __DEFAULT_FN_ATTRS __vis_fpsub32s(__v1si __a,
                                                           __v1si __b) {
  return __builtin_vis_fpsub32s(__a, __b);
}

/* These need 64-bit SPARC. */
#ifdef __arch64__

static __inline__ void *__DEFAULT_FN_ATTRS __vis_alignaddr(void *__a,
                                                           long __b) {
  return __builtin_vis_alignaddr(__a, __b);
}

static __inline__ void *__DEFAULT_FN_ATTRS __vis_alignaddrl(void *__a,
                                                            long __b) {
  return __builtin_vis_alignaddrl(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fmuld8sux16(__v4qi __a,
                                                              __v2hi __b) {
  return __builtin_vis_fmuld8sux16(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fmuld8ulx16(__v4qi __a,
                                                              __v2hi __b) {
  return __builtin_vis_fmuld8ulx16(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpack32(__v2si __a,
                                                          __v8qi __b) {
  return __builtin_vis_fpack32(__a, __b);
}

static __inline__ __v2hi __DEFAULT_FN_ATTRS __vis_fpackfix(__v2si __a) {
  return __builtin_vis_fpackfix(__a);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge8(void *__a, void *__b) {
  return __builtin_vis_edge8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge8l(void *__a, void *__b) {
  return __builtin_vis_edge8l(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge16(void *__a, void *__b) {
  return __builtin_vis_edge16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge16l(void *__a, void *__b) {
  return __builtin_vis_edge16l(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge32(void *__a, void *__b) {
  return __builtin_vis_edge32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge32l(void *__a, void *__b) {
  return __builtin_vis_edge32l(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmple16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fcmple16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmple32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fcmple32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmpne16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fcmpne16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmpne32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fcmpne32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmpgt16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fcmpgt16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmpgt32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fcmpgt32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmpeq16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fcmpeq16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fcmpeq32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fcmpeq32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_array8(long __a, long __b) {
  return __builtin_vis_array8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_array16(long __a, long __b) {
  return __builtin_vis_array16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_array32(long __a, long __b) {
  return __builtin_vis_array32(__a, __b);
}

#endif /* __arch64__ */

#if __VIS__ >= 0x200

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_bshuffledi(__i64 __a,
                                                            __i64 __b) {
  return __builtin_vis_bshuffledi(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_bshufflev2si(__v2si __a,
                                                               __v2si __b) {
  return __builtin_vis_bshufflev2si(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_bshufflev4hi(__v4hi __a,
                                                               __v4hi __b) {
  return __builtin_vis_bshufflev4hi(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_bshufflev8qi(__v8qi __a,
                                                               __v8qi __b) {
  return __builtin_vis_bshufflev8qi(__a, __b);
}

/* These need 64-bit SPARC. */
#ifdef __arch64__

static __inline__ void __DEFAULT_FN_ATTRS __vis_write_gsr(__i64 __a) {
  __builtin_vis_write_gsr(__a);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_read_gsr(void) {
  return __builtin_vis_read_gsr();
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_bmask(long __a, long __b) {
  return __builtin_vis_bmask(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge8n(void *__a, void *__b) {
  return __builtin_vis_edge8n(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge8ln(void *__a, void *__b) {
  return __builtin_vis_edge8ln(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge16n(void *__a, void *__b) {
  return __builtin_vis_edge16n(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge16ln(void *__a, void *__b) {
  return __builtin_vis_edge16ln(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge32n(void *__a, void *__b) {
  return __builtin_vis_edge32n(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_edge32ln(void *__a, void *__b) {
  return __builtin_vis_edge32ln(__a, __b);
}

#endif /* __arch64__ */

#endif /* __VIS__ >= 0x200 */

#if __VIS__ >= 0x300

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fchksm16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fchksm16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fsll16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fsll16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fslas16(__v4hi __a,
                                                          __v4hi __b) {
  return __builtin_vis_fslas16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fsrl16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fsrl16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fsra16(__v4hi __a,
                                                         __v4hi __b) {
  return __builtin_vis_fsra16(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fmean16(__v4hi __a,
                                                          __v4hi __b) {
  return __builtin_vis_fmean16(__a, __b);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_fpadd64(__i64 __a, __i64 __b) {
  return __builtin_vis_fpadd64(__a, __b);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_fpsub64(__i64 __a, __i64 __b) {
  return __builtin_vis_fpsub64(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpadds16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fpadds16(__a, __b);
}

static __inline__ __v2hi __DEFAULT_FN_ATTRS __vis_fpadds16s(__v2hi __a,
                                                            __v2hi __b) {
  return __builtin_vis_fpadds16s(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpsubs16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fpsubs16(__a, __b);
}

static __inline__ __v2hi __DEFAULT_FN_ATTRS __vis_fpsubs16s(__v2hi __a,
                                                            __v2hi __b) {
  return __builtin_vis_fpsubs16s(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpadds32(__v2si __a,
                                                           __v2si __b) {
  return __builtin_vis_fpadds32(__a, __b);
}

static __inline__ __v1si __DEFAULT_FN_ATTRS __vis_fpadds32s(__v1si __a,
                                                            __v1si __b) {
  return __builtin_vis_fpadds32s(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpsubs32(__v2si __a,
                                                           __v2si __b) {
  return __builtin_vis_fpsubs32(__a, __b);
}

static __inline__ __v1si __DEFAULT_FN_ATTRS __vis_fpsubs32s(__v1si __a,
                                                            __v1si __b) {
  return __builtin_vis_fpsubs32s(__a, __b);
}

static __inline__ float __DEFAULT_FN_ATTRS __vis_fhadds(float __a, float __b) {
  return __builtin_vis_fhadds(__a, __b);
}

static __inline__ double __DEFAULT_FN_ATTRS __vis_fhaddd(double __a,
                                                         double __b) {
  return __builtin_vis_fhaddd(__a, __b);
}

static __inline__ float __DEFAULT_FN_ATTRS __vis_fhsubs(float __a, float __b) {
  return __builtin_vis_fhsubs(__a, __b);
}

static __inline__ double __DEFAULT_FN_ATTRS __vis_fhsubd(double __a,
                                                         double __b) {
  return __builtin_vis_fhsubd(__a, __b);
}

static __inline__ float __DEFAULT_FN_ATTRS __vis_fnhadds(float __a, float __b) {
  return __builtin_vis_fnhadds(__a, __b);
}

static __inline__ double __DEFAULT_FN_ATTRS __vis_fnhaddd(double __a,
                                                          double __b) {
  return __builtin_vis_fnhaddd(__a, __b);
}

/* These need 64-bit SPARC. */
#ifdef __arch64__

static __inline__ void __DEFAULT_FN_ATTRS __vis_cmask8(long __a) {
  __builtin_vis_cmask8(__a);
}

static __inline__ void __DEFAULT_FN_ATTRS __vis_cmask16(long __a) {
  __builtin_vis_cmask16(__a);
}

static __inline__ void __DEFAULT_FN_ATTRS __vis_cmask32(long __a) {
  __builtin_vis_cmask32(__a);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fsll32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fsll32(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fslas32(__v2si __a,
                                                          __v2si __b) {
  return __builtin_vis_fslas32(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fsrl32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fsrl32(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fsra32(__v2si __a,
                                                         __v2si __b) {
  return __builtin_vis_fsra32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_pdistn(__v8qi __a, __v8qi __b) {
  return __builtin_vis_pdistn(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fucmple8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fucmple8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fucmpne8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fucmpne8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fucmpgt8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fucmpgt8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fucmpeq8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fucmpeq8(__a, __b);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_umulxhi(__i64 __a, __i64 __b) {
  return __builtin_vis_umulxhi(__a, __b);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_xmulx(__i64 __a, __i64 __b) {
  return __builtin_vis_xmulx(__a, __b);
}

static __inline__ __i64 __DEFAULT_FN_ATTRS __vis_xmulxhi(__i64 __a, __i64 __b) {
  return __builtin_vis_xmulxhi(__a, __b);
}

#endif /* __arch64__ */

#endif /* __VIS__ >= 0x300 */

#if __VIS__ >= 0x400

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpadd8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fpadd8(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpadds8(__v8qi __a,
                                                          __v8qi __b) {
  return __builtin_vis_fpadds8(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpaddus8(__v8qi __a,
                                                           __v8qi __b) {
  return __builtin_vis_fpaddus8(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpaddus16(__v4hi __a,
                                                            __v4hi __b) {
  return __builtin_vis_fpaddus16(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpmax8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fpmax8(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpmax16(__v4hi __a,
                                                          __v4hi __b) {
  return __builtin_vis_fpmax16(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpmax32(__v2si __a,
                                                          __v2si __b) {
  return __builtin_vis_fpmax32(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpmaxu8(__v8qi __a,
                                                          __v8qi __b) {
  return __builtin_vis_fpmaxu8(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpmaxu16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fpmaxu16(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpmaxu32(__v2si __a,
                                                           __v2si __b) {
  return __builtin_vis_fpmaxu32(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpmin8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fpmin8(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpmin16(__v4hi __a,
                                                          __v4hi __b) {
  return __builtin_vis_fpmin16(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpmin32(__v2si __a,
                                                          __v2si __b) {
  return __builtin_vis_fpmin32(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpminu8(__v8qi __a,
                                                          __v8qi __b) {
  return __builtin_vis_fpminu8(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpminu16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fpminu16(__a, __b);
}

static __inline__ __v2si __DEFAULT_FN_ATTRS __vis_fpminu32(__v2si __a,
                                                           __v2si __b) {
  return __builtin_vis_fpminu32(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpsub8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fpsub8(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpsubs8(__v8qi __a,
                                                          __v8qi __b) {
  return __builtin_vis_fpsubs8(__a, __b);
}

static __inline__ __v8qi __DEFAULT_FN_ATTRS __vis_fpsubus8(__v8qi __a,
                                                           __v8qi __b) {
  return __builtin_vis_fpsubus8(__a, __b);
}

static __inline__ __v4hi __DEFAULT_FN_ATTRS __vis_fpsubus16(__v4hi __a,
                                                            __v4hi __b) {
  return __builtin_vis_fpsubus16(__a, __b);
}

/* These need 64-bit SPARC. */
#ifdef __arch64__

static __inline__ long __DEFAULT_FN_ATTRS __vis_fpcmple8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fpcmple8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fpcmpgt8(__v8qi __a,
                                                         __v8qi __b) {
  return __builtin_vis_fpcmpgt8(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fpcmpule16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fpcmpule16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fpcmpugt16(__v4hi __a,
                                                           __v4hi __b) {
  return __builtin_vis_fpcmpugt16(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fpcmpule32(__v2si __a,
                                                           __v2si __b) {
  return __builtin_vis_fpcmpule32(__a, __b);
}

static __inline__ long __DEFAULT_FN_ATTRS __vis_fpcmpugt32(__v2si __a,
                                                           __v2si __b) {
  return __builtin_vis_fpcmpugt32(__a, __b);
}

#endif /* __arch64__ */

#endif /* __VIS__ >= 0x400 */

#undef __DEFAULT_FN_ATTRS

#endif /* __VIS__ */

#endif /* __VISINTRIN_H */
