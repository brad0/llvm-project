//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterContextOpenBSDKernelCore_i386.h"
#include "ProcessOpenBSDKernelCore.h"

#include "lldb/Target/Process.h"
#include "lldb/Target/Thread.h"
#include "lldb/Utility/RegisterValue.h"
#include "llvm/Support/Endian.h"

#if defined(__i386__)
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

RegisterContextOpenBSDKernelCore_i386::RegisterContextOpenBSDKernelCore_i386(
    Thread &thread, RegisterInfoInterface *register_info, lldb::addr_t pcb_addr,
    bool savectx)
    : RegisterContextCore_x86(thread, 0, register_info), m_pcb_addr(pcb_addr),
      m_savectx(savectx) {}

bool RegisterContextOpenBSDKernelCore_i386::ReadGPR() { return true; }

bool RegisterContextOpenBSDKernelCore_i386::ReadFPR() { return true; }

bool RegisterContextOpenBSDKernelCore_i386::WriteGPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_i386::WriteFPR() {
  assert(0);
  return false;
}

bool RegisterContextOpenBSDKernelCore_i386::ReadRegister(
    const RegisterInfo *reg_info, RegisterValue &value) {
  if (m_pcb_addr == LLDB_INVALID_ADDRESS)
    return false;

#if defined(__i386__)
  auto *process =
      static_cast<ProcessOpenBSDKernelCore *>(m_thread.GetProcess().get());
  auto set_value = [&](std::optional<lldb::addr_t> word) {
    if (word)
      value = static_cast<uint32_t>(*word);
    return word.has_value();
  };

  std::optional<lldb::addr_t> esp = ReadSavedStackPointer(*process, m_pcb_addr);
  if (!esp)
    return false;

  uint32_t reg = reg_info->kinds[lldb::eRegisterKindLLDB];

  if (m_savectx) {
    // dumpsys() saves dumppcb with savectx(), which only saves the stack and
    // frame pointers. dumpsys() keeps running afterwards, and i386 passes
    // arguments on the stack, so by the time the dump is written its calls
    // have overwritten the return address at the saved stack pointer. The
    // saved frame pointer is still dumpsys()'s, so show the thread as it was
    // on entry to dumpsys(): the return address into its caller is just above
    // the saved frame pointer, and the caller's frame pointer is saved at it.
    std::optional<lldb::addr_t> ebp = process->ReadWord(
        m_pcb_addr + OPENBSD_KERNEL_FIELD_OFFSET(process, pcb, pcb_ebp));
    if (!ebp)
      return false;
    switch (reg) {
    case lldb_ebp_i386:
      return set_value(process->ReadWord(*ebp));
    case lldb_esp_i386:
      return set_value(*ebp + 4);
    case lldb_eip_i386: {
      lldb::addr_t dumpsys = process->FindSymbol("dumpsys");
      return dumpsys != LLDB_INVALID_ADDRESS && set_value(dumpsys);
    }
    }
    return false;
  }

  // cpu_switchto() pushes the callee-saved registers and the return address
  // as a switchframe and saves the stack and frame pointers in the pcb.
  switch (reg) {
#define SFREG(x)                                                               \
  case lldb_##x##_i386:                                                        \
    return set_value(process->ReadWord(                                        \
        *esp + OPENBSD_KERNEL_FIELD_OFFSET(process, switchframe, sf_##x)));

    SFREG(edi);
    SFREG(esi);
    SFREG(ebx);
    SFREG(eip);
#undef SFREG
  case lldb_ebp_i386:
    return set_value(process->ReadWord(
        m_pcb_addr + OPENBSD_KERNEL_FIELD_OFFSET(process, pcb, pcb_ebp)));
  case lldb_esp_i386:
    return set_value(
        *esp + process->GetTypeSize("switchframe", sizeof(struct switchframe)));
  }
#endif
  return false;
}

std::optional<lldb::addr_t>
RegisterContextOpenBSDKernelCore_i386::ReadSavedStackPointer(
    ProcessOpenBSDKernelCore &process, lldb::addr_t pcb_addr) {
#if defined(__i386__)
  return process.ReadWord(pcb_addr +
                          OPENBSD_KERNEL_FIELD_OFFSET(&process, pcb, pcb_esp));
#else
  return std::nullopt;
#endif
}

bool RegisterContextOpenBSDKernelCore_i386::WriteRegister(
    const RegisterInfo *reg_info, const RegisterValue &value) {
  return false;
}
