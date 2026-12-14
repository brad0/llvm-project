//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterContextOpenBSDKernelCore_arm.h"
#include "ProcessOpenBSDKernelCore.h"
#include "Register/Arch/lldb-arm-register-enums.h"

#include "lldb/Target/Process.h"
#include "lldb/Target/Thread.h"
#include "lldb/Utility/RegisterValue.h"

#include <sys/time.h>
#include <sys/types.h>
#define _KERNEL
#include <machine/cpu.h>
#undef _KERNEL
#include <frame.h>
#include <machine/pcb.h>

using namespace lldb;
using namespace lldb_private;

RegisterContextOpenBSDKernelCore_arm::RegisterContextOpenBSDKernelCore_arm(
    Thread &thread, std::unique_ptr<RegisterInfo_arm> register_info_up,
    lldb::addr_t pcb_addr)
    : RegisterContextCore_arm(thread, std::move(register_info_up)),
      m_pcb_addr(pcb_addr) {}

bool RegisterContextOpenBSDKernelCore_arm::ReadGPR() { return true; }

bool RegisterContextOpenBSDKernelCore_arm::ReadFPR() { return true; }

bool RegisterContextOpenBSDKernelCore_arm::WriteGPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_arm::WriteFPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_arm::ReadRegister(
    const RegisterInfo *reg_info, RegisterValue &value) {
  if (m_pcb_addr == LLDB_INVALID_ADDRESS)
    return false;

#if defined(__arm__)
  auto *process =
      static_cast<ProcessOpenBSDKernelCore *>(m_thread.GetProcess().get());
  auto set_value = [&](std::optional<lldb::addr_t> word) {
    if (word)
      value = static_cast<uint32_t>(*word);
    return word.has_value();
  };

  // cpu_switchto() and savectx() both store r4-r7 and the return address in
  // a switchframe on the stack, and r8-r12 and the stack pointer in the pcb.
  const uint64_t offset_pcb_un =
      OPENBSD_KERNEL_FIELD_OFFSET(process, pcb, pcb_un);
  auto read_pcb = [&](uint64_t offset) {
    return process->ReadWord(m_pcb_addr + offset_pcb_un + offset);
  };

  std::optional<lldb::addr_t> sp =
      read_pcb(OPENBSD_KERNEL_FIELD_OFFSET(process, pcb_arm32, pcb32_sp));
  if (!sp)
    return false;

  uint32_t reg = reg_info->kinds[lldb::eRegisterKindLLDB];
  switch (reg) {
#define PCBREG(x)                                                              \
  case gpr_##x##_arm:                                                          \
    return set_value(                                                          \
        read_pcb(OPENBSD_KERNEL_FIELD_OFFSET(process, pcb_arm32, pcb32_##x)));
#define SFREG(reg, field)                                                      \
  case gpr_##reg##_arm:                                                        \
    return set_value(process->ReadWord(                                        \
        *sp + OPENBSD_KERNEL_FIELD_OFFSET(process, switchframe, field)));

    SFREG(r4, sf_r4);
    SFREG(r5, sf_r5);
    SFREG(r6, sf_r6);
    SFREG(r7, sf_r7);
    PCBREG(r8);
    PCBREG(r9);
    PCBREG(r10);
    PCBREG(r11);
    PCBREG(r12);
    SFREG(pc, sf_pc);
#undef SFREG
#undef PCBREG
  case gpr_sp_arm:
    return set_value(
        *sp + process->GetTypeSize("switchframe", sizeof(struct switchframe)));
  }
#endif
  return false;
}

bool RegisterContextOpenBSDKernelCore_arm::WriteRegister(
    const RegisterInfo *reg_info, const RegisterValue &value) {
  return false;
}
