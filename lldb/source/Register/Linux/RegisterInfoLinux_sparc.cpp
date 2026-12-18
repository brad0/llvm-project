//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterInfoLinux_sparc.h"
#include "Register/Arch/lldb-sparc-register-enums.h"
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

// The NT_PRSTATUS register set (elf_gregset_t). The kernel reads the locals
// and ins from the register window saved on the stack, and gives zero for
// %wim and %tbr.
struct GPR {
  uint32_t g[8];
  uint32_t o[8];
  uint32_t l[8];
  uint32_t i[8];
  uint32_t psr;
  uint32_t pc;
  uint32_t npc;
  uint32_t y;
  uint32_t wim;
  uint32_t tbr;
};

// The NT_PRFPREG register set (elf_fpregset_t), which ends with the unused
// floating-point queue.
struct FPR {
  uint32_t f[32];
  uint32_t unused;
  uint32_t fsr;
  uint8_t qcnt;
  uint8_t q_entrysize;
  uint8_t en;
  uint8_t pad;
  uint32_t q[64];
};

struct UserArea {
  GPR gpr;
  FPR fpr;
};

static_assert(sizeof(GPR) == 38 * 4, "GPR does not match elf_gregset_t");
static_assert(sizeof(FPR) == 99 * 4, "FPR does not match elf_fpregset_t");

// Include RegisterInfos_sparc to declare our g_register_infos_sparc
// structure.
#define DECLARE_REGISTER_INFOS_SPARC_STRUCT
#include "Register/Arch/RegisterInfos_sparc.h"
#undef DECLARE_REGISTER_INFOS_SPARC_STRUCT

template <uint32_t First, uint32_t Last>
static constexpr std::array<uint32_t, Last - First + 2> MakeRegNums() {
  std::array<uint32_t, Last - First + 2> regs{};
  for (uint32_t i = First; i <= Last; ++i)
    regs[i - First] = i;
  regs[Last - First + 1] = LLDB_INVALID_REGNUM;
  return regs;
}

static constexpr auto g_gpr_regnums =
    MakeRegNums<k_first_gpr_sparc, k_last_gpr_sparc>();
static constexpr auto g_fpr_regnums =
    MakeRegNums<k_first_fpr_sparc, k_last_fpr_sparc>();

static const RegisterSet g_reg_sets[] = {
    {"General Purpose Registers", "gpr", g_gpr_regnums.size() - 1,
     g_gpr_regnums.data()},
    {"Floating Point Registers", "fpr", g_fpr_regnums.size() - 1,
     g_fpr_regnums.data()},
};

static const RegisterInfo *
PrivateGetRegisterInfoPtr(const lldb_private::ArchSpec &target_arch) {
  switch (target_arch.GetMachine()) {
  case llvm::Triple::sparc:
    return g_register_infos_sparc;
  default:
    assert(false && "Unhandled target architecture.");
    return nullptr;
  }
}

static uint32_t
PrivateGetRegisterCount(const lldb_private::ArchSpec &target_arch) {
  switch (target_arch.GetMachine()) {
  case llvm::Triple::sparc:
    return static_cast<uint32_t>(std::size(g_register_infos_sparc));
  default:
    assert(false && "Unhandled target architecture.");
    return 0;
  }
}

RegisterInfoLinux_sparc::RegisterInfoLinux_sparc(const ArchSpec &target_arch)
    : lldb_private::RegisterInfoAndSetInterface(target_arch),
      m_register_info_p(PrivateGetRegisterInfoPtr(target_arch)),
      m_register_count(PrivateGetRegisterCount(target_arch)) {}

size_t RegisterInfoLinux_sparc::GetGPRSize() const { return sizeof(GPR); }

size_t RegisterInfoLinux_sparc::GetFPRSize() const { return sizeof(FPR); }

const RegisterInfo *RegisterInfoLinux_sparc::GetRegisterInfo() const {
  return m_register_info_p;
}

uint32_t RegisterInfoLinux_sparc::GetRegisterCount() const {
  return m_register_count;
}

size_t RegisterInfoLinux_sparc::GetRegisterSetCount() const {
  return std::size(g_reg_sets);
}

const RegisterSet *RegisterInfoLinux_sparc::GetRegisterSet(size_t set) const {
  if (set < GetRegisterSetCount())
    return &g_reg_sets[set];
  return nullptr;
}

size_t RegisterInfoLinux_sparc::GetRegisterSetFromRegisterIndex(
    uint32_t reg_index) const {
  for (size_t set = 0; set < GetRegisterSetCount(); ++set) {
    const RegisterSet &reg_set = g_reg_sets[set];
    for (size_t i = 0; i < reg_set.num_registers; ++i)
      if (reg_set.registers[i] == reg_index)
        return set;
  }
  return LLDB_INVALID_REGNUM;
}
