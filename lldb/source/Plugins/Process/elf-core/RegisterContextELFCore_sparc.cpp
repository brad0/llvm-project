//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RegisterContextELFCore_sparc.h"

#include "Register/Arch/lldb-sparc64-register-enums.h"
#include "lldb/Utility/RegisterValue.h"
#include "lldb/Utility/Status.h"

using namespace lldb_private;

RegisterContextELFCore_sparc::RegisterContextELFCore_sparc(
    Thread &thread, RegisterInfoAndSetInterface *register_info,
    const DataExtractor &gpregset, llvm::ArrayRef<CoreNote> notes)
    : RegisterContext(thread, 0), m_register_info_up(register_info),
      m_gpr(gpregset) {
  const llvm::Triple &triple =
      register_info->GetTargetArchitecture().GetTriple();
  m_fpr = getRegset(notes, triple, FPR_Desc);
  m_wcookie = getRegset(notes, triple, OPENBSD_WCOOKIE_Desc);
}

size_t RegisterContextELFCore_sparc::GetRegisterCount() {
  return m_register_info_up->GetRegisterCount();
}

const RegisterInfo *
RegisterContextELFCore_sparc::GetRegisterInfoAtIndex(size_t reg) {
  if (reg < GetRegisterCount())
    return &m_register_info_up->GetRegisterInfo()[reg];
  return nullptr;
}

size_t RegisterContextELFCore_sparc::GetRegisterSetCount() {
  return m_register_info_up->GetRegisterSetCount();
}

const RegisterSet *RegisterContextELFCore_sparc::GetRegisterSet(size_t set) {
  return m_register_info_up->GetRegisterSet(set);
}

bool RegisterContextELFCore_sparc::ReadRegister(const RegisterInfo *reg_info,
                                                RegisterValue &value) {
  // The register infos place the floating-point registers right after the
  // general purpose registers. The locals and ins are those of the register
  // window that was current when the thread entered the kernel, as GDB also
  // reads them.
  const DataExtractor *data;
  lldb::offset_t offset;
  if (reg_info->kinds[lldb::eRegisterKindLLDB] == lldb_wcookie_sparc64) {
    data = &m_wcookie;
    offset = 0;
  } else if (reg_info->byte_offset < m_register_info_up->GetGPRSize()) {
    data = &m_gpr;
    offset = reg_info->byte_offset;
  } else {
    data = &m_fpr;
    offset = reg_info->byte_offset - m_register_info_up->GetGPRSize();
  }

  if (!data->ValidOffsetForDataOfSize(offset, reg_info->byte_size))
    return false;

  Status error;
  value.SetFromMemoryData(*reg_info, data->GetDataStart() + offset,
                          reg_info->byte_size, data->GetByteOrder(), error);
  return error.Success();
}
