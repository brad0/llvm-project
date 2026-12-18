//===-- lldb-sparc-register-enums.h -----------------------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_REGISTER_ARCH_LLDB_SPARC_REGISTER_ENUMS_H
#define LLDB_SOURCE_REGISTER_ARCH_LLDB_SPARC_REGISTER_ENUMS_H

namespace lldb_private {
// LLDB register codes (e.g. RegisterKind == eRegisterKindLLDB)

// Internal codes for all 32-bit SPARC registers.
enum {
  k_first_gpr_sparc,
  lldb_g0_sparc = k_first_gpr_sparc,
  lldb_g1_sparc,
  lldb_g2_sparc,
  lldb_g3_sparc,
  lldb_g4_sparc,
  lldb_g5_sparc,
  lldb_g6_sparc,
  lldb_g7_sparc,
  lldb_o0_sparc,
  lldb_o1_sparc,
  lldb_o2_sparc,
  lldb_o3_sparc,
  lldb_o4_sparc,
  lldb_o5_sparc,
  lldb_o6_sparc,
  lldb_o7_sparc,
  lldb_l0_sparc,
  lldb_l1_sparc,
  lldb_l2_sparc,
  lldb_l3_sparc,
  lldb_l4_sparc,
  lldb_l5_sparc,
  lldb_l6_sparc,
  lldb_l7_sparc,
  lldb_i0_sparc,
  lldb_i1_sparc,
  lldb_i2_sparc,
  lldb_i3_sparc,
  lldb_i4_sparc,
  lldb_i5_sparc,
  lldb_i6_sparc,
  lldb_i7_sparc,
  lldb_pc_sparc,
  lldb_npc_sparc,
  lldb_psr_sparc,
  lldb_y_sparc,
  k_last_gpr_sparc = lldb_y_sparc,

  k_first_fpr_sparc,
  lldb_f0_sparc = k_first_fpr_sparc,
  lldb_f1_sparc,
  lldb_f2_sparc,
  lldb_f3_sparc,
  lldb_f4_sparc,
  lldb_f5_sparc,
  lldb_f6_sparc,
  lldb_f7_sparc,
  lldb_f8_sparc,
  lldb_f9_sparc,
  lldb_f10_sparc,
  lldb_f11_sparc,
  lldb_f12_sparc,
  lldb_f13_sparc,
  lldb_f14_sparc,
  lldb_f15_sparc,
  lldb_f16_sparc,
  lldb_f17_sparc,
  lldb_f18_sparc,
  lldb_f19_sparc,
  lldb_f20_sparc,
  lldb_f21_sparc,
  lldb_f22_sparc,
  lldb_f23_sparc,
  lldb_f24_sparc,
  lldb_f25_sparc,
  lldb_f26_sparc,
  lldb_f27_sparc,
  lldb_f28_sparc,
  lldb_f29_sparc,
  lldb_f30_sparc,
  lldb_f31_sparc,
  lldb_fsr_sparc,
  // The double-precision registers that overlap %f0 to %f31.
  lldb_d0_sparc,
  lldb_d2_sparc,
  lldb_d4_sparc,
  lldb_d6_sparc,
  lldb_d8_sparc,
  lldb_d10_sparc,
  lldb_d12_sparc,
  lldb_d14_sparc,
  lldb_d16_sparc,
  lldb_d18_sparc,
  lldb_d20_sparc,
  lldb_d22_sparc,
  lldb_d24_sparc,
  lldb_d26_sparc,
  lldb_d28_sparc,
  lldb_d30_sparc,
  k_last_fpr_sparc = lldb_d30_sparc,

  k_num_registers_sparc,
  k_num_gpr_registers_sparc = k_last_gpr_sparc - k_first_gpr_sparc + 1,
  k_num_fpr_registers_sparc = k_last_fpr_sparc - k_first_fpr_sparc + 1,
};
} // namespace lldb_private

#endif // LLDB_SOURCE_REGISTER_ARCH_LLDB_SPARC_REGISTER_ENUMS_H
