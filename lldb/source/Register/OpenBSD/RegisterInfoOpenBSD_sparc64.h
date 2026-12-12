//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_REGISTER_OPENBSD_REGISTERINFOOPENBSD_SPARC64_H
#define LLDB_SOURCE_REGISTER_OPENBSD_REGISTERINFOOPENBSD_SPARC64_H

#include "Register/RegisterInfoInterface.h"

class RegisterInfoOpenBSD_sparc64 : public lldb_private::RegisterInfoInterface {
public:
  RegisterInfoOpenBSD_sparc64(const lldb_private::ArchSpec &target_arch);

  size_t GetGPRSize() const override;

  const lldb_private::RegisterInfo *GetRegisterInfo() const override;

  uint32_t GetRegisterCount() const override;

  /// The register sets are the general purpose registers, the floating-point
  /// registers and the StackGhost cookie.
  size_t GetRegisterSetCount() const;

  const lldb_private::RegisterSet *GetRegisterSet(size_t set) const;

private:
  const lldb_private::RegisterInfo *m_register_info_p;
  const uint32_t m_register_count;
};

#endif
