//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterInfoOpenBSD_sparc64.h"
#include "Register/Arch/lldb-sparc64-register-enums.h"
#include "Utility/SPARC_DWARF_Registers.h"
#include "lldb/lldb-defines.h"
#include "llvm/Support/Compiler.h"

#include <array>
#include <cassert>
#include <cstddef>
#include <cstdint>
#include <iterator>

using namespace lldb_private;
using namespace lldb;

// struct reg from /usr/include/machine/reg.h. The kernel fills in the locals
// and ins from the register window of the trap's caller.
struct GPR {
  uint64_t tstate;
  uint64_t pc;
  uint64_t npc;
  uint32_t y;
  uint32_t pad;
  uint64_t g[8];
  uint64_t o[8];
  uint64_t l[8];
  uint64_t i[8];
};

// struct fpreg from /usr/include/machine/reg.h.
struct FPR {
  uint32_t f[64];
  uint64_t fsr;
  uint32_t gsr;
  uint32_t pad;
};

struct UserArea {
  GPR gpr;
  FPR fpr;
  uint64_t wcookie;
};

static_assert(sizeof(GPR) == 288, "GPR does not match struct reg");
static_assert(sizeof(FPR) == 272, "FPR does not match struct fpreg");

// Include RegisterInfos_sparc64 to declare our g_register_infos_sparc64
// structure.
#define DECLARE_REGISTER_INFOS_SPARC64_STRUCT
#define DECLARE_REGISTER_INFOS_SPARC64_OPENBSD
#include "Register/Arch/RegisterInfos_sparc64.h"
#undef DECLARE_REGISTER_INFOS_SPARC64_OPENBSD
#undef DECLARE_REGISTER_INFOS_SPARC64_STRUCT

template <uint32_t First, uint32_t Last>
static constexpr std::array<uint32_t, Last - First + 2> MakeRegNums() {
  std::array<uint32_t, Last - First + 2> regs{};
  for (uint32_t i = First; i <= Last; ++i)
    regs[i - First] = i;
  regs[Last - First + 1] = LLDB_INVALID_REGNUM;
  return regs;
}

static constexpr auto g_gpr_regnums =
    MakeRegNums<k_first_gpr_sparc64, k_last_gpr_sparc64>();
static constexpr auto g_fpr_regnums =
    MakeRegNums<k_first_fpr_sparc64, k_last_fpr_sparc64>();
static constexpr auto g_openbsd_regnums =
    MakeRegNums<k_first_openbsd_sparc64, k_last_openbsd_sparc64>();

static const RegisterSet g_reg_sets[] = {
    {"General Purpose Registers", "gpr", g_gpr_regnums.size() - 1,
     g_gpr_regnums.data()},
    {"Floating Point Registers", "fpr", g_fpr_regnums.size() - 1,
     g_fpr_regnums.data()},
    {"StackGhost Registers", "wcookie", g_openbsd_regnums.size() - 1,
     g_openbsd_regnums.data()},
};

static const RegisterInfo *
PrivateGetRegisterInfoPtr(const lldb_private::ArchSpec &target_arch) {
  switch (target_arch.GetMachine()) {
  case llvm::Triple::sparcv9:
    return g_register_infos_sparc64;
  default:
    assert(false && "Unhandled target architecture.");
    return nullptr;
  }
}

static uint32_t
PrivateGetRegisterCount(const lldb_private::ArchSpec &target_arch) {
  switch (target_arch.GetMachine()) {
  case llvm::Triple::sparcv9:
    return static_cast<uint32_t>(sizeof(g_register_infos_sparc64) /
                                 sizeof(g_register_infos_sparc64[0]));
  default:
    assert(false && "Unhandled target architecture.");
    return 0;
  }
}

RegisterInfoOpenBSD_sparc64::RegisterInfoOpenBSD_sparc64(
    const ArchSpec &target_arch)
    : lldb_private::RegisterInfoAndSetInterface(target_arch),
      m_register_info_p(PrivateGetRegisterInfoPtr(target_arch)),
      m_register_count(PrivateGetRegisterCount(target_arch)) {}

size_t RegisterInfoOpenBSD_sparc64::GetGPRSize() const { return sizeof(GPR); }

size_t RegisterInfoOpenBSD_sparc64::GetFPRSize() const { return sizeof(FPR); }

const RegisterInfo *RegisterInfoOpenBSD_sparc64::GetRegisterInfo() const {
  return m_register_info_p;
}

uint32_t RegisterInfoOpenBSD_sparc64::GetRegisterCount() const {
  return m_register_count;
}

size_t RegisterInfoOpenBSD_sparc64::GetRegisterSetCount() const {
  return std::size(g_reg_sets);
}

const RegisterSet *
RegisterInfoOpenBSD_sparc64::GetRegisterSet(size_t set) const {
  if (set < GetRegisterSetCount())
    return &g_reg_sets[set];
  return nullptr;
}

size_t RegisterInfoOpenBSD_sparc64::GetRegisterSetFromRegisterIndex(
    uint32_t reg_index) const {
  for (size_t set = 0; set < GetRegisterSetCount(); ++set) {
    const RegisterSet &reg_set = g_reg_sets[set];
    for (size_t i = 0; i < reg_set.num_registers; ++i)
      if (reg_set.registers[i] == reg_index)
        return set;
  }
  return LLDB_INVALID_REGNUM;
}
