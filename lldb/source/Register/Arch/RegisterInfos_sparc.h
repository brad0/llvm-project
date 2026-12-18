//===-- RegisterInfos_sparc.h -----------------------------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

// This file is meant to be textually included. Do not #include modular
// headers here.

#ifdef DECLARE_REGISTER_INFOS_SPARC_STRUCT

// The includer defines the GPR, FPR and UserArea structures that describe the
// register buffer of a 32-bit SPARC process, in the order and with the padding
// of the OS:
//   GPR:      uint32_t g[8], o[8], l[8], i[8], psr, pc, npc, y;
//   FPR:      uint32_t f[32], fsr;
//   UserArea: GPR gpr; FPR fpr;

#define GPR_OFFSET(regname)                                                    \
  (LLVM_EXTENSION offsetof(UserArea, gpr) +                                    \
   LLVM_EXTENSION offsetof(GPR, regname))

#define GPR_WINDOW_OFFSET(set, num) (GPR_OFFSET(set) + 4 * (num))

#define FPR_OFFSET(regname)                                                    \
  (LLVM_EXTENSION offsetof(UserArea, fpr) +                                    \
   LLVM_EXTENSION offsetof(FPR, regname))

// The offset of the floating-point register %f<num>.
#define FPR_WORD_OFFSET(num) (FPR_OFFSET(f) + 4 * (num))

// RegisterKind: EHFrame, DWARF, Generic, Process Plugin, LLDB

// clang-format off
#define DEFINE_GPR(name, set, num, alt, generic)                               \
  {                                                                            \
    #name, alt, 4, GPR_WINDOW_OFFSET(set, num), eEncodingUint, eFormatHex,     \
        {sparc_dwarf::dwarf_##name, sparc_dwarf::dwarf_##name, generic,        \
         LLDB_INVALID_REGNUM, lldb_##name##_sparc},                            \
        nullptr, nullptr, nullptr,                                             \
  }

#define DEFINE_CTL(name, offset, generic)                                      \
  {                                                                            \
    #name, nullptr, 4, offset, eEncodingUint, eFormatHex,                      \
        {LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM, generic,                    \
         LLDB_INVALID_REGNUM, lldb_##name##_sparc},                            \
        nullptr, nullptr, nullptr,                                             \
  }

#define DEFINE_FPR(name, num)                                                  \
  {                                                                            \
    #name, nullptr, 4, FPR_WORD_OFFSET(num), eEncodingIEEE754, eFormatFloat,   \
        {sparc_dwarf::dwarf_##name, sparc_dwarf::dwarf_##name,                 \
         LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM, lldb_##name##_sparc},       \
        nullptr, g_##name##_invalidates, nullptr,                              \
  }

#define DEFINE_FPR_COMPOSITE(name, num)                                        \
  {                                                                            \
    #name, nullptr, 8, FPR_WORD_OFFSET(num), eEncodingIEEE754, eFormatFloat,   \
        {LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM,        \
         LLDB_INVALID_REGNUM, lldb_##name##_sparc},                            \
        g_##name##_contains, g_##name##_contains, nullptr,                     \
  }

// The double-precision registers %d0 to %d30 are each made of two of the
// single-precision registers %f0 to %f31.
static uint32_t g_d0_contains[] = {lldb_f0_sparc, lldb_f1_sparc,
                                   LLDB_INVALID_REGNUM};
static uint32_t g_d2_contains[] = {lldb_f2_sparc, lldb_f3_sparc,
                                   LLDB_INVALID_REGNUM};
static uint32_t g_d4_contains[] = {lldb_f4_sparc, lldb_f5_sparc,
                                   LLDB_INVALID_REGNUM};
static uint32_t g_d6_contains[] = {lldb_f6_sparc, lldb_f7_sparc,
                                   LLDB_INVALID_REGNUM};
static uint32_t g_d8_contains[] = {lldb_f8_sparc, lldb_f9_sparc,
                                   LLDB_INVALID_REGNUM};
static uint32_t g_d10_contains[] = {lldb_f10_sparc, lldb_f11_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d12_contains[] = {lldb_f12_sparc, lldb_f13_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d14_contains[] = {lldb_f14_sparc, lldb_f15_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d16_contains[] = {lldb_f16_sparc, lldb_f17_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d18_contains[] = {lldb_f18_sparc, lldb_f19_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d20_contains[] = {lldb_f20_sparc, lldb_f21_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d22_contains[] = {lldb_f22_sparc, lldb_f23_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d24_contains[] = {lldb_f24_sparc, lldb_f25_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d26_contains[] = {lldb_f26_sparc, lldb_f27_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d28_contains[] = {lldb_f28_sparc, lldb_f29_sparc,
                                    LLDB_INVALID_REGNUM};
static uint32_t g_d30_contains[] = {lldb_f30_sparc, lldb_f31_sparc,
                                    LLDB_INVALID_REGNUM};

static uint32_t g_f0_invalidates[] = {lldb_d0_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f1_invalidates[] = {lldb_d0_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f2_invalidates[] = {lldb_d2_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f3_invalidates[] = {lldb_d2_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f4_invalidates[] = {lldb_d4_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f5_invalidates[] = {lldb_d4_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f6_invalidates[] = {lldb_d6_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f7_invalidates[] = {lldb_d6_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f8_invalidates[] = {lldb_d8_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f9_invalidates[] = {lldb_d8_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f10_invalidates[] = {lldb_d10_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f11_invalidates[] = {lldb_d10_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f12_invalidates[] = {lldb_d12_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f13_invalidates[] = {lldb_d12_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f14_invalidates[] = {lldb_d14_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f15_invalidates[] = {lldb_d14_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f16_invalidates[] = {lldb_d16_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f17_invalidates[] = {lldb_d16_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f18_invalidates[] = {lldb_d18_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f19_invalidates[] = {lldb_d18_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f20_invalidates[] = {lldb_d20_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f21_invalidates[] = {lldb_d20_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f22_invalidates[] = {lldb_d22_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f23_invalidates[] = {lldb_d22_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f24_invalidates[] = {lldb_d24_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f25_invalidates[] = {lldb_d24_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f26_invalidates[] = {lldb_d26_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f27_invalidates[] = {lldb_d26_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f28_invalidates[] = {lldb_d28_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f29_invalidates[] = {lldb_d28_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f30_invalidates[] = {lldb_d30_sparc, LLDB_INVALID_REGNUM};
static uint32_t g_f31_invalidates[] = {lldb_d30_sparc, LLDB_INVALID_REGNUM};

static RegisterInfo g_register_infos_sparc[] = {
    // General purpose registers.
    DEFINE_GPR(g0, g, 0, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g1, g, 1, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g2, g, 2, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g3, g, 3, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g4, g, 4, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g5, g, 5, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g6, g, 6, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g7, g, 7, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(o0, o, 0, nullptr, LLDB_REGNUM_GENERIC_ARG1),
    DEFINE_GPR(o1, o, 1, nullptr, LLDB_REGNUM_GENERIC_ARG2),
    DEFINE_GPR(o2, o, 2, nullptr, LLDB_REGNUM_GENERIC_ARG3),
    DEFINE_GPR(o3, o, 3, nullptr, LLDB_REGNUM_GENERIC_ARG4),
    DEFINE_GPR(o4, o, 4, nullptr, LLDB_REGNUM_GENERIC_ARG5),
    DEFINE_GPR(o5, o, 5, nullptr, LLDB_REGNUM_GENERIC_ARG6),
    DEFINE_GPR(o6, o, 6, "sp", LLDB_REGNUM_GENERIC_SP),
    DEFINE_GPR(o7, o, 7, nullptr, LLDB_REGNUM_GENERIC_RA),
    DEFINE_GPR(l0, l, 0, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l1, l, 1, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l2, l, 2, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l3, l, 3, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l4, l, 4, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l5, l, 5, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l6, l, 6, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l7, l, 7, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i0, i, 0, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i1, i, 1, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i2, i, 2, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i3, i, 3, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i4, i, 4, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i5, i, 5, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i6, i, 6, "fp", LLDB_REGNUM_GENERIC_FP),
    DEFINE_GPR(i7, i, 7, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_CTL(pc, GPR_OFFSET(pc), LLDB_REGNUM_GENERIC_PC),
    DEFINE_CTL(npc, GPR_OFFSET(npc), LLDB_INVALID_REGNUM),
    DEFINE_CTL(psr, GPR_OFFSET(psr), LLDB_REGNUM_GENERIC_FLAGS),
    DEFINE_CTL(y, GPR_OFFSET(y), LLDB_INVALID_REGNUM),

    // Floating point registers.
    DEFINE_FPR(f0, 0),
    DEFINE_FPR(f1, 1),
    DEFINE_FPR(f2, 2),
    DEFINE_FPR(f3, 3),
    DEFINE_FPR(f4, 4),
    DEFINE_FPR(f5, 5),
    DEFINE_FPR(f6, 6),
    DEFINE_FPR(f7, 7),
    DEFINE_FPR(f8, 8),
    DEFINE_FPR(f9, 9),
    DEFINE_FPR(f10, 10),
    DEFINE_FPR(f11, 11),
    DEFINE_FPR(f12, 12),
    DEFINE_FPR(f13, 13),
    DEFINE_FPR(f14, 14),
    DEFINE_FPR(f15, 15),
    DEFINE_FPR(f16, 16),
    DEFINE_FPR(f17, 17),
    DEFINE_FPR(f18, 18),
    DEFINE_FPR(f19, 19),
    DEFINE_FPR(f20, 20),
    DEFINE_FPR(f21, 21),
    DEFINE_FPR(f22, 22),
    DEFINE_FPR(f23, 23),
    DEFINE_FPR(f24, 24),
    DEFINE_FPR(f25, 25),
    DEFINE_FPR(f26, 26),
    DEFINE_FPR(f27, 27),
    DEFINE_FPR(f28, 28),
    DEFINE_FPR(f29, 29),
    DEFINE_FPR(f30, 30),
    DEFINE_FPR(f31, 31),
    DEFINE_CTL(fsr, FPR_OFFSET(fsr), LLDB_INVALID_REGNUM),
    DEFINE_FPR_COMPOSITE(d0, 0),
    DEFINE_FPR_COMPOSITE(d2, 2),
    DEFINE_FPR_COMPOSITE(d4, 4),
    DEFINE_FPR_COMPOSITE(d6, 6),
    DEFINE_FPR_COMPOSITE(d8, 8),
    DEFINE_FPR_COMPOSITE(d10, 10),
    DEFINE_FPR_COMPOSITE(d12, 12),
    DEFINE_FPR_COMPOSITE(d14, 14),
    DEFINE_FPR_COMPOSITE(d16, 16),
    DEFINE_FPR_COMPOSITE(d18, 18),
    DEFINE_FPR_COMPOSITE(d20, 20),
    DEFINE_FPR_COMPOSITE(d22, 22),
    DEFINE_FPR_COMPOSITE(d24, 24),
    DEFINE_FPR_COMPOSITE(d26, 26),
    DEFINE_FPR_COMPOSITE(d28, 28),
    DEFINE_FPR_COMPOSITE(d30, 30),
};

static_assert((sizeof(g_register_infos_sparc) /
               sizeof(g_register_infos_sparc[0])) == k_num_registers_sparc,
              "g_register_infos_sparc has wrong number of register infos");

#undef GPR_OFFSET
#undef GPR_WINDOW_OFFSET
#undef FPR_OFFSET
#undef FPR_WORD_OFFSET
#undef DEFINE_GPR
#undef DEFINE_CTL
#undef DEFINE_FPR
#undef DEFINE_FPR_COMPOSITE
// clang-format on

#endif // DECLARE_REGISTER_INFOS_SPARC_STRUCT
