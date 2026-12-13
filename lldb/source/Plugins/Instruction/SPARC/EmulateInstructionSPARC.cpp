//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "EmulateInstructionSPARC.h"

#include "lldb/Core/PluginManager.h"
#include "lldb/Utility/ArchSpec.h"
#include "lldb/lldb-private-types.h"

#include "llvm/ADT/STLExtras.h"
#include "llvm/Support/Error.h"
#include "llvm/Support/MathExtras.h"

#include <algorithm>

using namespace lldb;
using namespace lldb_private;

LLDB_PLUGIN_DEFINE_ADV(EmulateInstructionSPARC, InstructionSPARC)

void EmulateInstructionSPARC::Initialize() {
  PluginManager::RegisterPlugin(GetPluginNameStatic(),
                                GetPluginDescriptionStatic(), CreateInstance);
}

void EmulateInstructionSPARC::Terminate() {
  PluginManager::UnregisterPlugin(CreateInstance);
}

llvm::StringRef EmulateInstructionSPARC::GetPluginDescriptionStatic() {
  return "Emulate instructions for the SPARC architecture.";
}

EmulateInstruction *
EmulateInstructionSPARC::CreateInstance(const ArchSpec &arch,
                                        InstructionType inst_type) {
  if (SupportsEmulatingInstructionsOfTypeStatic(inst_type) &&
      arch.GetTriple().isSPARC())
    return new EmulateInstructionSPARC(arch);
  return nullptr;
}

bool EmulateInstructionSPARC::SetTargetTriple(const ArchSpec &arch) {
  return arch.GetTriple().isSPARC();
}

// A register that is only known by its name, such as %npc, which has no DWARF
// or generic register number.
static RegisterInfo MakeRegisterInfo(const char *name, uint32_t byte_size,
                                     uint32_t generic_regnum) {
  RegisterInfo reg_info{};
  reg_info.name = name;
  reg_info.byte_size = byte_size;
  reg_info.encoding = eEncodingUint;
  reg_info.format = eFormatHex;
  std::fill(std::begin(reg_info.kinds), std::end(reg_info.kinds),
            LLDB_INVALID_REGNUM);
  reg_info.kinds[eRegisterKindGeneric] = generic_regnum;
  return reg_info;
}

std::optional<RegisterInfo>
EmulateInstructionSPARC::GetRegisterInfo(RegisterKind reg_kind,
                                         uint32_t reg_num) {
  if (reg_kind == eRegisterKindGeneric && reg_num == LLDB_REGNUM_GENERIC_PC)
    return MakeRegisterInfo("pc", GetAddressByteSize(), LLDB_REGNUM_GENERIC_PC);
  return std::nullopt;
}

bool EmulateInstructionSPARC::ReadInstruction() {
  bool success = false;
  m_addr = ReadRegisterUnsigned(eRegisterKindGeneric, LLDB_REGNUM_GENERIC_PC,
                                LLDB_INVALID_ADDRESS, &success);
  if (!success) {
    m_addr = LLDB_INVALID_ADDRESS;
    return false;
  }

  Context ctx;
  ctx.type = eContextReadOpcode;
  ctx.SetNoArgs();
  const uint32_t insn = ReadMemoryUnsigned(ctx, m_addr, 4, 0, &success);
  if (!success)
    return false;
  m_opcode.SetOpcode32(insn, GetByteOrder());
  return true;
}

BreakpointLocations EmulateInstructionSPARC::GetNextPCs(uint32_t insn,
                                                        addr_t pc, addr_t npc,
                                                        bool is_64bit) {
  auto wrap = [is_64bit](addr_t addr) -> addr_t {
    return is_64bit ? addr : addr & UINT32_MAX;
  };

  // Only the branches (format 2) can skip their delay slot.
  const uint32_t op = insn >> 30;
  if (op != 0)
    return {npc};

  const uint32_t op2 = (insn >> 22) & 0x7;
  const bool annul = (insn >> 29) & 0x1;
  const uint32_t cond = (insn >> 25) & 0xf;
  bool has_cond_always = true;
  int64_t disp;
  switch (op2) {
  case 1: // BPcc
  case 5: // FBPfcc
    disp = llvm::SignExtend64<19>(insn);
    break;
  case 2: // Bicc
  case 6: // FBfcc
  case 7: // CBccc
    disp = llvm::SignExtend64<22>(insn);
    break;
  case 3: {
    if (insn & (1u << 28)) {
      // A compare-and-branch has no delay slot.
      const uint32_t disp10 = ((insn >> 19) & 0x3) << 8 | ((insn >> 5) & 0xff);
      const addr_t target = wrap(pc + llvm::SignExtend64<10>(disp10) * 4);
      if (target == npc)
        return {npc};
      return {npc, target};
    }
    // BPr only has conditions on a register.
    disp = llvm::SignExtend64<16>(((insn >> 20) & 0x3) << 14 | (insn & 0x3fff));
    has_cond_always = false;
    break;
  }
  default: // SETHI, ILLTRAP
    return {npc};
  }

  const addr_t target = wrap(pc + disp * 4);
  if (has_cond_always && cond == 0x8) // Branch always.
    return {annul ? target : npc};
  if (has_cond_always && cond == 0x0) // Branch never.
    return {annul ? wrap(npc + 4) : npc};

  // A conditional branch that annuls its delay slot skips it when the branch
  // is not taken.
  if (annul)
    return {npc, wrap(npc + 4)};
  return {npc};
}

llvm::Expected<BreakpointLocations>
SPARCSingleStepBreakpointLocationsPredictor::GetBreakpointLocations() {
  auto *emulator = static_cast<EmulateInstructionSPARC *>(m_emulator_up.get());
  if (!emulator->ReadInstruction())
    return llvm::createStringError("failed to read the instruction at pc");

  std::optional<addr_t> pc = emulator->ReadPC();
  if (!pc)
    return llvm::createStringError("could not read the pc");

  bool success = false;
  const addr_t npc = emulator->ReadRegisterUnsigned(
      MakeRegisterInfo("npc", emulator->GetAddressByteSize(),
                       LLDB_INVALID_REGNUM),
      LLDB_INVALID_ADDRESS, &success);
  if (!success)
    return llvm::createStringError("could not read the npc");

  return EmulateInstructionSPARC::GetNextPCs(
      emulator->GetOpcode().GetOpcode32(), *pc, npc,
      emulator->GetAddressByteSize() == 8);
}
