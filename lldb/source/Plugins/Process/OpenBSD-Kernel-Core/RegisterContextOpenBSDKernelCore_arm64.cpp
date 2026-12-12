//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterContextOpenBSDKernelCore_arm64.h"
#include "ProcessOpenBSDKernelCore.h"
#include "Register/Arch/lldb-arm64-register-enums.h"

#include "lldb/Target/Process.h"
#include "lldb/Target/Thread.h"
#include "lldb/Utility/RegisterValue.h"
#include "llvm/Support/Endian.h"

#include <sys/time.h>
#include <sys/types.h>
#define _KERNEL
#include <machine/cpu.h>
#undef _KERNEL
#include <frame.h>
#include <machine/pcb.h>

using namespace lldb;
using namespace lldb_private;

RegisterContextOpenBSDKernelCore_arm64::RegisterContextOpenBSDKernelCore_arm64(
    Thread &thread, std::unique_ptr<RegisterInfo_arm64> register_info_up,
    lldb::addr_t pcb_addr)
    : RegisterContextCore_arm64(thread, std::move(register_info_up)),
      m_pcb_addr(pcb_addr) {}

bool RegisterContextOpenBSDKernelCore_arm64::ReadGPR() { return true; }

bool RegisterContextOpenBSDKernelCore_arm64::ReadFPR() { return true; }

bool RegisterContextOpenBSDKernelCore_arm64::WriteGPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_arm64::WriteFPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_arm64::ReadRegister(
    const RegisterInfo *reg_info, RegisterValue &value) {
  if (m_pcb_addr == LLDB_INVALID_ADDRESS)
    return false;

#if defined(__aarch64__)
  auto *process =
      static_cast<ProcessOpenBSDKernelCore *>(m_thread.GetProcess().get());
  auto set_value = [&](std::optional<lldb::addr_t> word) {
    if (word)
      value = static_cast<uint64_t>(*word);
    return word.has_value();
  };

  // cpu_switchto() stores the callee-saved registers and the return address
  // in a switchframe on the stack and saves the stack pointer in the pcb.
  std::optional<lldb::addr_t> sp = process->ReadWord(
      m_pcb_addr + OPENBSD_KERNEL_FIELD_OFFSET(process, pcb, pcb_sp));
  if (!sp)
    return false;

  uint32_t reg = reg_info->kinds[lldb::eRegisterKindLLDB];
  switch (reg) {
#define SFREG(reg, field)                                                      \
  case gpr_##reg##_arm64:                                                      \
    return set_value(process->ReadWord(                                        \
        *sp + OPENBSD_KERNEL_FIELD_OFFSET(process, switchframe, field)));

    SFREG(x19, sf_x19);
    SFREG(x20, sf_x20);
    SFREG(x21, sf_x21);
    SFREG(x22, sf_x22);
    SFREG(x23, sf_x23);
    SFREG(x24, sf_x24);
    SFREG(x25, sf_x25);
    SFREG(x26, sf_x26);
    SFREG(x27, sf_x27);
    SFREG(x28, sf_x28);
    SFREG(fp, sf_x29);
    SFREG(pc, sf_lr);
#undef SFREG
  case gpr_sp_arm64:
    return set_value(
        *sp + process->GetTypeSize("switchframe", sizeof(struct switchframe)));
  }
#endif
  return false;
}

bool RegisterContextOpenBSDKernelCore_arm64::WriteRegister(
    const RegisterInfo *reg_info, const RegisterValue &value) {
  return false;
}
