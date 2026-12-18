//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterContextOpenBSDKernelCore_x86_64.h"
#include "ProcessOpenBSDKernelCore.h"

#include "lldb/Target/Process.h"
#include "lldb/Target/Thread.h"
#include "lldb/Utility/RegisterValue.h"
#include "llvm/Support/Endian.h"

#if defined(__amd64__)
#include <sys/time.h>
#include <sys/types.h>
#define _KERNEL
#include <machine/cpu.h>
#undef _KERNEL
#include <frame.h>
#include <machine/pcb.h>
#endif

using namespace lldb;
using namespace lldb_private;

RegisterContextOpenBSDKernelCore_x86_64::
    RegisterContextOpenBSDKernelCore_x86_64(
        Thread &thread, RegisterInfoInterface *register_info, lldb::addr_t pcb,
        bool savectx)
    : RegisterContextCore_x86(thread, 0, register_info), m_pcb_addr(pcb),
      m_savectx(savectx) {}

bool RegisterContextOpenBSDKernelCore_x86_64::ReadGPR() { return true; }

bool RegisterContextOpenBSDKernelCore_x86_64::ReadFPR() { return true; }

bool RegisterContextOpenBSDKernelCore_x86_64::WriteGPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_x86_64::WriteFPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_x86_64::ReadRegister(
    const RegisterInfo *reg_info, RegisterValue &value) {
  if (m_pcb_addr == LLDB_INVALID_ADDRESS)
    return false;

#if defined(__amd64__)
  auto *process =
      static_cast<ProcessOpenBSDKernelCore *>(m_thread.GetProcess().get());
  auto set_value = [&](std::optional<lldb::addr_t> word) {
    if (word)
      value = static_cast<uint64_t>(*word);
    return word.has_value();
  };

  std::optional<lldb::addr_t> rsp = ReadSavedStackPointer(*process, m_pcb_addr);
  if (!rsp)
    return false;

  uint32_t reg = reg_info->kinds[lldb::eRegisterKindLLDB];

  if (m_savectx) {
    // savectx() only saves the stack and frame pointers. The stack pointer
    // points to the return address into the caller of savectx().
    switch (reg) {
    case lldb_rbp_x86_64:
      return set_value(process->ReadWord(
          m_pcb_addr + OPENBSD_KERNEL_FIELD_OFFSET(process, pcb, pcb_rbp)));
    case lldb_rsp_x86_64:
      return set_value(*rsp + 8);
    case lldb_rip_x86_64:
      return set_value(process->ReadWord(*rsp));
    }
    return false;
  }

  // cpu_switchto() pushes the callee-saved registers and the return address
  // as a switchframe and saves the stack pointer in the pcb.
  switch (reg) {
#define SFREG(x)                                                               \
  case lldb_##x##_x86_64:                                                      \
    return set_value(process->ReadWord(                                        \
        *rsp + OPENBSD_KERNEL_FIELD_OFFSET(process, switchframe, sf_##x)));

    SFREG(r15);
    SFREG(r14);
    SFREG(r13);
    SFREG(r12);
    SFREG(rbp);
    SFREG(rbx);
    SFREG(rip);
#undef SFREG
  case lldb_rsp_x86_64:
    return set_value(
        *rsp + process->GetTypeSize("switchframe", sizeof(struct switchframe)));
  }
#endif
  return false;
}

std::optional<lldb::addr_t>
RegisterContextOpenBSDKernelCore_x86_64::ReadSavedStackPointer(
    ProcessOpenBSDKernelCore &process, lldb::addr_t pcb_addr) {
#if defined(__amd64__)
  return process.ReadWord(pcb_addr +
                          OPENBSD_KERNEL_FIELD_OFFSET(&process, pcb, pcb_rsp));
#else
  return std::nullopt;
#endif
}

bool RegisterContextOpenBSDKernelCore_x86_64::WriteRegister(
    const RegisterInfo *reg_info, const RegisterValue &value) {
  return false;
}
