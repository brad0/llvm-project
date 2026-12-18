//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

// Check that the 32-bit Linux/SPARC register infos match the NT_PRSTATUS and
// NT_PRFPREG register sets that Linux uses for ptrace and core files, since
// the register contexts access registers by their byte_offset into those
// register sets, one after the other.

#include "gmock/gmock.h"
#include "gtest/gtest.h"

#include "Register/Arch/lldb-sparc-register-enums.h"
#include "Register/Linux/RegisterInfoLinux_sparc.h"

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

TEST(RegisterInfoLinuxTest, sparc) {
  ArchSpec arch{"sparc-unknown-linux-gnu"};
  RegisterInfoLinux_sparc reg_ctx{arch};

  // elf_gregset_t: %g0-%g7, %o0-%o7, %l0-%l7, %i0-%i7, %psr, %pc, %npc, %y,
  // %wim, %tbr.
  EXPECT_EQ(reg_ctx.GetGPRSize(), 38u * 4);
  for (uint32_t i = 0; i < 8; ++i) {
    EXPECT_REG(lldb_g0_sparc + i, i * 4, 4u) << "g" << i;
    EXPECT_REG(lldb_o0_sparc + i, (8 + i) * 4, 4u) << "o" << i;
    EXPECT_REG(lldb_l0_sparc + i, (16 + i) * 4, 4u) << "l" << i;
    EXPECT_REG(lldb_i0_sparc + i, (24 + i) * 4, 4u) << "i" << i;
  }
  EXPECT_REG(lldb_psr_sparc, 32u * 4, 4u);
  EXPECT_REG(lldb_pc_sparc, 33u * 4, 4u);
  EXPECT_REG(lldb_npc_sparc, 34u * 4, 4u);
  EXPECT_REG(lldb_y_sparc, 35u * 4, 4u);

  // elf_fpregset_t follows: %f0-%f31, an unused word, %fsr, then the
  // floating-point queue.
  EXPECT_EQ(reg_ctx.GetFPRSize(), 99u * 4);
  const size_t base_offset = 38 * 4;
  for (uint32_t i = 0; i < 32; ++i)
    EXPECT_REG(lldb_f0_sparc + i, base_offset + i * 4, 4u) << "f" << i;
  for (uint32_t i = 0; i < 16; ++i)
    EXPECT_REG(lldb_d0_sparc + i, base_offset + i * 2 * 4, 8u) << "d" << i * 2;
  EXPECT_REG(lldb_fsr_sparc, base_offset + 33 * 4, 4u);

  EXPECT_EQ(reg_ctx.GetRegisterCount(),
            static_cast<uint32_t>(k_num_registers_sparc));
  EXPECT_EQ(reg_ctx.GetRegisterSetCount(), 2u);
  EXPECT_EQ(reg_ctx.GetRegisterSetFromRegisterIndex(lldb_i7_sparc), 0u);
  EXPECT_EQ(reg_ctx.GetRegisterSetFromRegisterIndex(lldb_d30_sparc), 1u);
}
