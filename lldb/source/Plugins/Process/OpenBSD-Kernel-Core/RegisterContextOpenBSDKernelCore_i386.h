//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_KERNEL_CORE_REGISTERCONTEXTOPENBSDKERNELCORE_I386_H
#define LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_KERNEL_CORE_REGISTERCONTEXTOPENBSDKERNELCORE_I386_H

#include "Plugins/Process/elf-core/RegisterUtilities.h"
#include "Plugins/Register/Core/RegisterContextCore_x86.h"

#include <optional>

class ProcessOpenBSDKernelCore;

class RegisterContextOpenBSDKernelCore_i386 : public RegisterContextCore_x86 {
public:
  RegisterContextOpenBSDKernelCore_i386(
      lldb_private::Thread &thread,
      lldb_private::RegisterInfoInterface *register_info, lldb::addr_t pcb_addr,
      bool savectx);

  bool ReadRegister(const lldb_private::RegisterInfo *reg_info,
                    lldb_private::RegisterValue &value) override;

  bool WriteRegister(const lldb_private::RegisterInfo *reg_info,
                     const lldb_private::RegisterValue &value) override;

  /// Read the stack pointer that savectx() or cpu_switchto() saved in the
  /// pcb at \a pcb_addr.
  static std::optional<lldb::addr_t>
  ReadSavedStackPointer(ProcessOpenBSDKernelCore &process,
                        lldb::addr_t pcb_addr);

protected:
  bool ReadGPR() override;

  bool ReadFPR() override;

  bool WriteGPR() override;

  bool WriteFPR() override;

private:
  lldb::addr_t m_pcb_addr;
  [[maybe_unused]] bool m_savectx;
};

#endif // LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_KERNEL_CORE_REGISTERCONTEXTOPENBSDKERNELCORE_I386_H
