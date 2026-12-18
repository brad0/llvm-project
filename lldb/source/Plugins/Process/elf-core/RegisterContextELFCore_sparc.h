//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_PROCESS_ELF_CORE_REGISTERCONTEXTELFCORE_SPARC_H
#define LLDB_SOURCE_PLUGINS_PROCESS_ELF_CORE_REGISTERCONTEXTELFCORE_SPARC_H

#include "Plugins/Process/elf-core/RegisterUtilities.h"
#include "Register/RegisterInfoAndSetInterface.h"
#include "lldb/Target/RegisterContext.h"
#include "lldb/Utility/DataExtractor.h"

#include <memory>

/// The registers of a SPARC core file thread. The general purpose registers
/// come from the thread's NT_PRSTATUS note and the floating-point registers
/// from its FPU note, in the layout of the OS's register infos, with the
/// floating-point registers right after the general purpose registers. On
/// OpenBSD, the StackGhost cookie comes from the NT_OPENBSD_WCOOKIE note.
class RegisterContextELFCore_sparc : public lldb_private::RegisterContext {
public:
  RegisterContextELFCore_sparc(
      lldb_private::Thread &thread,
      lldb_private::RegisterInfoAndSetInterface *register_info,
      const lldb_private::DataExtractor &gpregset,
      llvm::ArrayRef<lldb_private::CoreNote> notes);

  void InvalidateAllRegisters() override {}

  size_t GetRegisterCount() override;

  const lldb_private::RegisterInfo *GetRegisterInfoAtIndex(size_t reg) override;

  size_t GetRegisterSetCount() override;

  const lldb_private::RegisterSet *GetRegisterSet(size_t set) override;

  bool ReadRegister(const lldb_private::RegisterInfo *reg_info,
                    lldb_private::RegisterValue &value) override;

  bool WriteRegister(const lldb_private::RegisterInfo *reg_info,
                     const lldb_private::RegisterValue &value) override {
    return false;
  }

private:
  std::unique_ptr<lldb_private::RegisterInfoAndSetInterface> m_register_info_up;
  lldb_private::DataExtractor m_gpr;
  lldb_private::DataExtractor m_fpr;
  lldb_private::DataExtractor m_wcookie;
};

#endif // LLDB_SOURCE_PLUGINS_PROCESS_ELF_CORE_REGISTERCONTEXTELFCORE_SPARC_H
