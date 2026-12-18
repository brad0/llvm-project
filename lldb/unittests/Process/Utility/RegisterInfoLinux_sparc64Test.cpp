//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

// Check that the Linux/sparc64 register infos match the NT_PRSTATUS and
// NT_PRFPREG register sets that Linux uses for ptrace and core files, since
// the register contexts access registers by their byte_offset into those
// register sets, one after the other.

#include "gmock/gmock.h"
#include "gtest/gtest.h"

#include "Register/Arch/lldb-sparc64-register-enums.h"
#include "Register/Linux/RegisterInfoLinux_sparc64.h"

#include <cstddef>

using namespace lldb;
using namespace lldb_private;

static std::pair<size_t, size_t> GetRegParams(RegisterInfoInterface &ctx,
                                              uint32_t reg) {
  const RegisterInfo &info = ctx.GetRegisterInfo()[reg];
  return {info.byte_offset, info.byte_size};
}

#define EXPECT_REG(reg, offset, size)                                          \
  EXPECT_THAT(GetRegParams(reg_ctx, reg), ::testing::Pair(offset, size))

TEST(RegisterInfoLinuxTest, sparc64) {
  ArchSpec arch{"sparcv9-unknown-linux-gnu"};
  RegisterInfoLinux_sparc64 reg_ctx{arch};

  // elf_gregset_t: %g0-%g7, %o0-%o7, %l0-%l7, %i0-%i7, %tstate, %tpc, %tnpc,
  // %y, each in a 64-bit slot.
  EXPECT_EQ(reg_ctx.GetGPRSize(), 36u * 8);
  for (uint32_t i = 0; i < 8; ++i) {
    EXPECT_REG(lldb_g0_sparc64 + i, i * 8, 8u) << "g" << i;
    EXPECT_REG(lldb_o0_sparc64 + i, (8 + i) * 8, 8u) << "o" << i;
    EXPECT_REG(lldb_l0_sparc64 + i, (16 + i) * 8, 8u) << "l" << i;
    EXPECT_REG(lldb_i0_sparc64 + i, (24 + i) * 8, 8u) << "i" << i;
  }
  EXPECT_REG(lldb_tstate_sparc64, 32u * 8, 8u);
  EXPECT_REG(lldb_pc_sparc64, 33u * 8, 8u);
  EXPECT_REG(lldb_npc_sparc64, 34u * 8, 8u);
  // %y is the low half of its big-endian slot.
  EXPECT_REG(lldb_y_sparc64, 35u * 8 + 4, 4u);

  // elf_fpregset_t follows: %f0-%f63, %fsr, %gsr, %fprs.
  EXPECT_EQ(reg_ctx.GetFPRSize(), 35u * 8);
  const size_t base_offset = 36 * 8;
  for (uint32_t i = 0; i < 32; ++i)
    EXPECT_REG(lldb_f0_sparc64 + i, base_offset + i * 4, 4u) << "f" << i;
  for (uint32_t i = 0; i < 16; ++i) {
    EXPECT_REG(lldb_f32_sparc64 + i, base_offset + (32 + i * 2) * 4, 8u)
        << "f" << 32 + i * 2;
    EXPECT_REG(lldb_d0_sparc64 + i, base_offset + i * 2 * 4, 8u)
        << "d" << i * 2;
  }
  EXPECT_REG(lldb_fsr_sparc64, base_offset + 32 * 8, 8u);
  EXPECT_REG(lldb_gsr_sparc64, base_offset + 33 * 8 + 4, 4u);

  // Linux has no StackGhost cookie.
  EXPECT_EQ(reg_ctx.GetRegisterCount(),
            static_cast<uint32_t>(k_num_common_registers_sparc64));
  EXPECT_EQ(reg_ctx.GetRegisterSetCount(), 2u);
  EXPECT_EQ(reg_ctx.GetRegisterSetFromRegisterIndex(lldb_i7_sparc64), 0u);
  EXPECT_EQ(reg_ctx.GetRegisterSetFromRegisterIndex(lldb_d30_sparc64), 1u);
}
