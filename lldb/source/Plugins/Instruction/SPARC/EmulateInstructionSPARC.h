//===-- EmulateInstructionSPARC.h -------------------------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_INSTRUCTION_SPARC_EMULATEINSTRUCTIONSPARC_H
#define LLDB_SOURCE_PLUGINS_INSTRUCTION_SPARC_EMULATEINSTRUCTIONSPARC_H

#include "lldb/Core/EmulateInstruction.h"
#include "lldb/Interpreter/OptionValue.h"

#include <optional>

namespace lldb_private {

/// Predicts where a thread stops after it executes one SPARC instruction,
/// for software single stepping.
///
/// SPARC has a program counter (%pc) and a next program counter (%npc), and
/// a delayed control transfer only changes %npc. After an instruction, %pc is
/// the old %npc, except when a branch annuls its delay slot: then %pc is the
/// old %npc + 4, or the branch target for an annulled branch always. A
/// compare-and-branch has no delay slot and continues at its target or at
/// %npc. The condition of a branch is not evaluated, so a breakpoint is put
/// at each place where a conditional branch can continue.
class SPARCSingleStepBreakpointLocationsPredictor
    : public SingleStepBreakpointLocationsPredictor {
public:
  SPARCSingleStepBreakpointLocationsPredictor(
      std::unique_ptr<EmulateInstruction> emulator_up)
      : SingleStepBreakpointLocationsPredictor{std::move(emulator_up)} {}

  llvm::Expected<BreakpointLocations> GetBreakpointLocations() override;
};

/// The instruction emulator for 32-bit and 64-bit SPARC. It only decodes
/// enough of an instruction to predict the next %pc for software single
/// stepping, and does not evaluate instructions.
class EmulateInstructionSPARC : public EmulateInstruction {
public:
  EmulateInstructionSPARC(const ArchSpec &arch) : EmulateInstruction(arch) {}

  static void Initialize();

  static void Terminate();

  static llvm::StringRef GetPluginNameStatic() { return "sparc"; }

  static llvm::StringRef GetPluginDescriptionStatic();

  static EmulateInstruction *CreateInstance(const ArchSpec &arch,
                                            InstructionType inst_type);

  static bool
  SupportsEmulatingInstructionsOfTypeStatic(InstructionType inst_type) {
    return inst_type == eInstructionTypePCModifying;
  }

  llvm::StringRef GetPluginName() override { return GetPluginNameStatic(); }

  bool SetTargetTriple(const ArchSpec &arch) override;

  bool SupportsEmulatingInstructionsOfType(InstructionType inst_type) override {
    return SupportsEmulatingInstructionsOfTypeStatic(inst_type);
  }

  bool ReadInstruction() override;

  std::optional<uint32_t> GetLastInstrSize() override { return 4; }

  bool EvaluateInstruction(uint32_t evaluate_options) override { return false; }

  bool TestEmulation(Stream &out_stream, ArchSpec &arch,
                     OptionValueDictionary *test_data) override {
    return false;
  }

  std::optional<RegisterInfo> GetRegisterInfo(lldb::RegisterKind reg_kind,
                                              uint32_t reg_num) override;

  /// The places where execution can continue after the instruction \a insn
  /// at \a pc, with \a npc as the next program counter.
  static BreakpointLocations GetNextPCs(uint32_t insn, lldb::addr_t pc,
                                        lldb::addr_t npc, bool is_64bit);

private:
  BreakpointLocationsPredictorCreator
  GetSingleStepBreakpointLocationsPredictorCreator() override {
    return [](std::unique_ptr<EmulateInstruction> emulator_up) {
      return std::make_unique<SPARCSingleStepBreakpointLocationsPredictor>(
          std::move(emulator_up));
    };
  }
};

} // namespace lldb_private

#endif // LLDB_SOURCE_PLUGINS_INSTRUCTION_SPARC_EMULATEINSTRUCTIONSPARC_H
