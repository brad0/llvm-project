//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_REGISTER_LINUX_REGISTERINFOLINUX_SPARC_H
#define LLDB_SOURCE_REGISTER_LINUX_REGISTERINFOLINUX_SPARC_H

#include "Register/RegisterInfoAndSetInterface.h"

/// The 32-bit SPARC registers as Linux lays them out in the NT_PRSTATUS and
/// NT_PRFPREG register sets, which ptrace and core files both use. A 32-bit
/// process on Linux/sparc64 has the same register sets.
class RegisterInfoLinux_sparc
    : public lldb_private::RegisterInfoAndSetInterface {
public:
  RegisterInfoLinux_sparc(const lldb_private::ArchSpec &target_arch);

  size_t GetGPRSize() const override;

  size_t GetFPRSize() const override;

  const lldb_private::RegisterInfo *GetRegisterInfo() const override;

  uint32_t GetRegisterCount() const override;

  /// The register sets are the general purpose registers and the
  /// floating-point registers.
  size_t GetRegisterSetCount() const override;

  const lldb_private::RegisterSet *GetRegisterSet(size_t set) const override;

  size_t GetRegisterSetFromRegisterIndex(uint32_t reg_index) const override;

private:
  const lldb_private::RegisterInfo *m_register_info_p;
  const uint32_t m_register_count;
};

#endif
