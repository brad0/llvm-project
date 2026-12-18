//===-- ABISparc.cpp ------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "ABISparc.h"
#include "ABISysV_sparc.h"
#include "ABISysV_sparc64.h"
#include "Utility/SPARC_DWARF_Registers.h"

#include "lldb/Core/PluginManager.h"
#include "lldb/Symbol/UnwindPlan.h"
#include "lldb/Target/Process.h"
#include "lldb/Target/RegisterContext.h"
#include "lldb/Target/StackFrame.h"
#include "lldb/Target/Thread.h"
#include "lldb/Utility/LLDBLog.h"
#include "lldb/Utility/Log.h"
#include "lldb/Utility/RegisterValue.h"
#include "lldb/Utility/Status.h"
#include "lldb/Utility/StreamString.h"

#include "llvm/ADT/StringSwitch.h"

#include <string>

using namespace lldb;
using namespace lldb_private;
using namespace sparc_dwarf;

LLDB_PLUGIN_DEFINE(ABISparc)

void ABISparc::Initialize() {
  ABISysV_sparc::Initialize();
  ABISysV_sparc64::Initialize();
}

void ABISparc::Terminate() {
  ABISysV_sparc::Terminate();
  ABISysV_sparc64::Terminate();
}

UnwindPlanSP ABISparc::CreateFunctionEntryUnwindPlan() {
  UnwindPlan::Row row;

  // The CFA is the caller's stack pointer, without the stack bias.
  row.GetCFAValue().SetIsRegisterPlusOffset(dwarf_o6, GetStackBias());

  // Nothing has been saved yet. The caller's pc comes from %o7, the return
  // address register.
  row.SetRegisterLocationToSame(dwarf_o7, /*must_replace=*/false);

  auto plan_sp = std::make_shared<UnwindPlan>(eRegisterKindDWARF);
  plan_sp->AppendRow(std::move(row));
  plan_sp->SetReturnAddressRegister(dwarf_o7);
  plan_sp->SetSourceName("sparc at-func-entry default");
  plan_sp->SetSourcedFromCompiler(eLazyBoolNo);
  plan_sp->SetUnwindPlanForSignalTrap(eLazyBoolNo);
  return plan_sp;
}

UnwindPlanSP ABISparc::CreateDefaultUnwindPlan() {
  UnwindPlan::Row row;

  // Assume that the function has executed a save instruction, which gave it
  // a new register window and set %fp to the caller's stack pointer.
  row.GetCFAValue().SetIsRegisterPlusOffset(dwarf_i6, GetStackBias());

  // The caller's outs (%o0-%o7) are this function's ins (%i0-%i7). The
  // caller's locals and ins are saved in the register save area at the CFA.
  for (uint32_t reg_num = dwarf_o0; reg_num <= dwarf_o7; ++reg_num)
    row.SetRegisterLocationToRegister(reg_num, reg_num + (dwarf_i0 - dwarf_o0),
                                      /*can_replace=*/true);
  for (uint32_t reg_num = dwarf_l0; reg_num <= dwarf_i7; ++reg_num)
    row.SetRegisterLocationToAtCFAPlusOffset(
        reg_num, (reg_num - dwarf_l0) * GetWordSize(), /*can_replace=*/true);
  row.SetUnspecifiedRegistersAreUndefined(true);

  auto plan_sp = std::make_shared<UnwindPlan>(eRegisterKindDWARF);
  plan_sp->AppendRow(std::move(row));
  plan_sp->SetReturnAddressRegister(dwarf_o7);
  plan_sp->SetSourceName("sparc default unwind plan");
  plan_sp->SetSourcedFromCompiler(eLazyBoolNo);
  plan_sp->SetUnwindPlanValidAtAllInstructions(eLazyBoolNo);
  plan_sp->SetUnwindPlanForSignalTrap(eLazyBoolNo);
  return plan_sp;
}

bool ABISparc::RegisterIsVolatile(const RegisterInfo *reg_info) {
  if (!reg_info)
    return true;

  // A call keeps the caller's locals and ins in its register window, and its
  // stack pointer. %g6 and %g7 are reserved for the system, and the
  // StackGhost cookie does not change.
  return !llvm::StringSwitch<bool>(reg_info->name)
              .Cases({"g0", "g6", "g7", "o6", "sp"}, true)
              .Cases({"l0", "l1", "l2", "l3", "l4", "l5", "l6", "l7"}, true)
              .Cases({"i0", "i1", "i2", "i3", "i4", "i5", "i6", "i7"}, true)
              .Cases({"fp", "wcookie"}, true)
              .Default(false);
}

bool ABISparc::GetFallbackRegisterLocation(
    const RegisterInfo *reg_info,
    UnwindPlan::Row::AbstractRegisterLocation &unwind_regloc) {
  // A volatile register is not preserved by a call, so its value in the
  // caller is not known.
  if (RegisterIsVolatile(reg_info)) {
    unwind_regloc.SetUndefined();
    return true;
  }

  return false;
}

static bool WriteRegisterByName(RegisterContext &reg_ctx, const char *name,
                                uint64_t value) {
  Log *log = GetLog(LLDBLog::Expressions);
  const RegisterInfo *reg_info = reg_ctx.GetRegisterInfoByName(name);
  if (!reg_info)
    return false;
  LLDB_LOGF(log, "Writing %s: 0x%" PRIx64, name, value);
  return reg_ctx.WriteRegisterFromUnsigned(reg_info, value);
}

bool ABISparc::PrepareCall(Thread &thread, addr_t sp, addr_t func_addr,
                           addr_t return_addr, llvm::ArrayRef<addr_t> args,
                           uint64_t frame_size, uint64_t stack_args_offset,
                           uint64_t stack_align) const {
  Log *log = GetLog(LLDBLog::Expressions);

  if (log) {
    StreamString s;
    s.Printf("ABISparc::PrepareTrivialCall (tid = 0x%" PRIx64
             ", sp = 0x%" PRIx64 ", func_addr = 0x%" PRIx64
             ", return_addr = 0x%" PRIx64,
             thread.GetID(), (uint64_t)sp, (uint64_t)func_addr,
             (uint64_t)return_addr);
    for (size_t i = 0; i < args.size(); ++i)
      s.Printf(", arg%" PRIu64 " = 0x%" PRIx64, static_cast<uint64_t>(i + 1),
               args[i]);
    s.PutCString(")");
    log->PutString(s.GetString());
  }

  RegisterContext *reg_ctx = thread.GetRegisterContext().get();
  ProcessSP process_sp(thread.GetProcess());
  if (!reg_ctx || !process_sp)
    return false;

  const uint32_t word_size = GetWordSize();
  const size_t num_reg_args = 6;
  const size_t num_stack_args =
      args.size() > num_reg_args ? args.size() - num_reg_args : 0;

  // Make a new frame below the current one, with room for the register save
  // area and the arguments.
  addr_t frame_addr = sp + GetStackBias();
  frame_addr -= frame_size + num_stack_args * word_size;
  frame_addr &= ~(stack_align - 1);

  for (size_t i = 0; i < args.size(); ++i) {
    if (i < num_reg_args) {
      const std::string name = "o" + std::to_string(i);
      if (!WriteRegisterByName(*reg_ctx, name.c_str(), args[i]))
        return false;
    } else {
      addr_t arg_addr =
          frame_addr + stack_args_offset + (i - num_reg_args) * word_size;
      LLDB_LOGF(log,
                "About to write arg%" PRIu64 " (0x%" PRIx64
                ") onto the stack at 0x%" PRIx64,
                static_cast<uint64_t>(i + 1), args[i], arg_addr);
      Status error;
      if (!process_sp->WritePointerToMemory(arg_addr, args[i], error))
        return false;
    }
  }

  // The function returns to %o7 + 8.
  if (!WriteRegisterByName(*reg_ctx, "o7", return_addr - 8))
    return false;

  if (!WriteRegisterByName(*reg_ctx, "o6", frame_addr - GetStackBias()))
    return false;

  // Start at func_addr with no delayed branch pending.
  if (!WriteRegisterByName(*reg_ctx, "pc", func_addr))
    return false;
  if (reg_ctx->GetRegisterInfoByName("npc") &&
      !WriteRegisterByName(*reg_ctx, "npc", func_addr + 4))
    return false;

  return true;
}

bool ABISparc::ReadRegisterBytes(RegisterContext &reg_ctx, llvm::StringRef name,
                                 uint8_t *buf, size_t size) {
  const RegisterInfo *reg_info = reg_ctx.GetRegisterInfoByName(name);
  if (!reg_info || reg_info->byte_size != size)
    return false;

  RegisterValue reg_value;
  if (!reg_ctx.ReadRegister(reg_info, reg_value))
    return false;

  Status error;
  return reg_value.GetAsMemoryData(*reg_info, buf, size, eByteOrderBig,
                                   error) == size;
}

Status ABISparc::WriteReturnRegister(StackFrameSP &frame_sp,
                                     llvm::StringRef name, const uint8_t *buf,
                                     size_t size) {
  // Write the register as the caller sees it, so that a caller that receives
  // the value in a register of its window (%o0 is the callee's %i0) gets it
  // when its registers are copied back to the live registers.
  RegisterContextSP frame_reg_ctx_sp = frame_sp->GetRegisterContext();
  ThreadSP thread_sp = frame_sp->GetThread();
  if (!frame_reg_ctx_sp || !thread_sp)
    return Status::FromErrorString("no register context");

  const RegisterInfo *reg_info = frame_reg_ctx_sp->GetRegisterInfoByName(name);
  if (!reg_info || reg_info->byte_size != size)
    return Status::FromErrorStringWithFormatv("unable to find register {0}",
                                              name);

  RegisterValue reg_value;
  Status error;
  if (reg_value.SetFromMemoryData(*reg_info, buf, size, eByteOrderBig, error) !=
      size)
    return error;

  if (frame_reg_ctx_sp->WriteRegister(reg_info, reg_value))
    return Status();

  // The register is volatile in the caller, so it is the live register.
  RegisterContextSP live_reg_ctx_sp = thread_sp->GetRegisterContext();
  if (live_reg_ctx_sp && live_reg_ctx_sp->WriteRegister(reg_info, reg_value))
    return Status();

  return Status::FromErrorStringWithFormatv("unable to write register {0}",
                                            name);
}
