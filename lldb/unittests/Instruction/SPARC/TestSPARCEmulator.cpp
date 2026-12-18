//===-- TestSPARCEmulator.cpp ---------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "gmock/gmock.h"
#include "gtest/gtest.h"

#include "Plugins/Instruction/SPARC/EmulateInstructionSPARC.h"

using namespace lldb;
using namespace lldb_private;
using ::testing::ElementsAre;

static constexpr addr_t pc = 0x100000;
static constexpr addr_t npc = pc + 4;

static BreakpointLocations NextPCs(uint32_t insn, addr_t insn_pc = pc,
                                   addr_t insn_npc = npc,
                                   bool is_64bit = true) {
  return EmulateInstructionSPARC::GetNextPCs(insn, insn_pc, insn_npc, is_64bit);
}

TEST(SPARCEmulatorTest, NotBranch) {
  // nop
  EXPECT_THAT(NextPCs(0x01000000), ElementsAre(npc));
  // add %o0, %o1, %o2
  EXPECT_THAT(NextPCs(0x94020009), ElementsAre(npc));
  // An instruction in a delay slot continues at the branch target.
  EXPECT_THAT(NextPCs(0x01000000, pc, 0x200000), ElementsAre(0x200000));
}

TEST(SPARCEmulatorTest, DelayedControlTransfer) {
  // call .+64
  EXPECT_THAT(NextPCs(0x40000010), ElementsAre(npc));
  // retl
  EXPECT_THAT(NextPCs(0x81c3e008), ElementsAre(npc));
  // ta 1
  EXPECT_THAT(NextPCs(0x91d02001), ElementsAre(npc));
}

TEST(SPARCEmulatorTest, Bicc) {
  // ba .+16
  EXPECT_THAT(NextPCs(0x10800004), ElementsAre(npc));
  // ba,a .+16
  EXPECT_THAT(NextPCs(0x30800004), ElementsAre(pc + 16));
  // bn .+16
  EXPECT_THAT(NextPCs(0x00800004), ElementsAre(npc));
  // bn,a .+16
  EXPECT_THAT(NextPCs(0x20800004), ElementsAre(npc + 4));
  // bne .+16
  EXPECT_THAT(NextPCs(0x12800004), ElementsAre(npc));
  // bne,a .+16
  EXPECT_THAT(NextPCs(0x32800004), ElementsAre(npc, npc + 4));
}

TEST(SPARCEmulatorTest, BPcc) {
  // ba,a %xcc, .+16
  EXPECT_THAT(NextPCs(0x30680004), ElementsAre(pc + 16));
  // ba,a %xcc, .-8
  EXPECT_THAT(NextPCs(0x306ffffe), ElementsAre(pc - 8));
  // bne %icc, .-8
  EXPECT_THAT(NextPCs(0x124ffffe), ElementsAre(npc));
  // bne,a %icc, .-8
  EXPECT_THAT(NextPCs(0x324ffffe), ElementsAre(npc, npc + 4));
}

TEST(SPARCEmulatorTest, BPr) {
  // brz %o0, .-16
  EXPECT_THAT(NextPCs(0x02fa3ffc), ElementsAre(npc));
  // brz,a %o0, .+16
  EXPECT_THAT(NextPCs(0x22ca0004), ElementsAre(npc, npc + 4));
}

TEST(SPARCEmulatorTest, CBcond) {
  // cwbe %o0, %o1, .+16
  EXPECT_THAT(NextPCs(0x12c20089), ElementsAre(npc, pc + 16));
  // cwbe %o0, %o1, .-16
  EXPECT_THAT(NextPCs(0x12da1f89), ElementsAre(npc, pc - 16));
}

TEST(SPARCEmulatorTest, Sparc32) {
  // ba,a .+32 wraps around the 32-bit address space.
  EXPECT_THAT(NextPCs(0x30800008, 0xfffffff0, 0xfffffff4, false),
              ElementsAre(0x10));
  // bne,a .+16
  EXPECT_THAT(NextPCs(0x32800004, 0xfffffff8, 0xfffffffc, false),
              ElementsAre(0xfffffffc, 0x0));
}
