//===-- SPARC_DWARF_Registers.h ---------------------------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_UTILITY_SPARC_DWARF_REGISTERS_H
#define LLDB_SOURCE_UTILITY_SPARC_DWARF_REGISTERS_H

namespace sparc_dwarf {

// The DWARF register numbers used by GCC for 32-bit and 64-bit SPARC. The
// floating-point registers are numbered by their 32-bit halves, so the upper
// double-precision registers of SPARC V9 (%f32 to %f62) only use the even
// numbers from 64 to 94.
enum {
  dwarf_g0 = 0,
  dwarf_g1,
  dwarf_g2,
  dwarf_g3,
  dwarf_g4,
  dwarf_g5,
  dwarf_g6,
  dwarf_g7,
  dwarf_o0,
  dwarf_o1,
  dwarf_o2,
  dwarf_o3,
  dwarf_o4,
  dwarf_o5,
  dwarf_o6,
  dwarf_o7,
  dwarf_l0,
  dwarf_l1,
  dwarf_l2,
  dwarf_l3,
  dwarf_l4,
  dwarf_l5,
  dwarf_l6,
  dwarf_l7,
  dwarf_i0,
  dwarf_i1,
  dwarf_i2,
  dwarf_i3,
  dwarf_i4,
  dwarf_i5,
  dwarf_i6,
  dwarf_i7,
  dwarf_f0,
  dwarf_f1,
  dwarf_f2,
  dwarf_f3,
  dwarf_f4,
  dwarf_f5,
  dwarf_f6,
  dwarf_f7,
  dwarf_f8,
  dwarf_f9,
  dwarf_f10,
  dwarf_f11,
  dwarf_f12,
  dwarf_f13,
  dwarf_f14,
  dwarf_f15,
  dwarf_f16,
  dwarf_f17,
  dwarf_f18,
  dwarf_f19,
  dwarf_f20,
  dwarf_f21,
  dwarf_f22,
  dwarf_f23,
  dwarf_f24,
  dwarf_f25,
  dwarf_f26,
  dwarf_f27,
  dwarf_f28,
  dwarf_f29,
  dwarf_f30,
  dwarf_f31,
  dwarf_f32,
  dwarf_f34 = dwarf_f32 + 2,
  dwarf_f36 = dwarf_f32 + 4,
  dwarf_f38 = dwarf_f32 + 6,
  dwarf_f40 = dwarf_f32 + 8,
  dwarf_f42 = dwarf_f32 + 10,
  dwarf_f44 = dwarf_f32 + 12,
  dwarf_f46 = dwarf_f32 + 14,
  dwarf_f48 = dwarf_f32 + 16,
  dwarf_f50 = dwarf_f32 + 18,
  dwarf_f52 = dwarf_f32 + 20,
  dwarf_f54 = dwarf_f32 + 22,
  dwarf_f56 = dwarf_f32 + 24,
  dwarf_f58 = dwarf_f32 + 26,
  dwarf_f60 = dwarf_f32 + 28,
  dwarf_f62 = dwarf_f32 + 30,
};

} // namespace sparc_dwarf

#endif // LLDB_SOURCE_UTILITY_SPARC_DWARF_REGISTERS_H
