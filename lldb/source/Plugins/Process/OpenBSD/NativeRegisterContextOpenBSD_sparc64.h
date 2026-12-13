//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#if defined(__sparc64__)

#ifndef LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_NATIVEREGISTERCONTEXTOPENBSD_SPARC64_H
#define LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_NATIVEREGISTERCONTEXTOPENBSD_SPARC64_H

// clang-format off
#include <sys/types.h>
#include <machine/reg.h>
// clang-format on

#include <optional>

#include "Plugins/Process/OpenBSD/NativeRegisterContextOpenBSD.h"
#include "Register/OpenBSD/RegisterInfoOpenBSD_sparc64.h"

namespace lldb_private {
namespace process_openbsd {

class NativeProcessOpenBSD;

class NativeRegisterContextOpenBSD_sparc64
    : public NativeRegisterContextOpenBSD {
public:
  NativeRegisterContextOpenBSD_sparc64(const ArchSpec &target_arch,
                                       NativeThreadProtocol &native_thread);

  uint32_t GetUserRegisterCount() const override;
  uint32_t GetRegisterSetCount() const override;

  const RegisterSet *GetRegisterSet(uint32_t set_index) const override;

  Status ReadRegister(const RegisterInfo *reg_info,
                      RegisterValue &reg_value) override;

  Status WriteRegister(const RegisterInfo *reg_info,
                       const RegisterValue &reg_value) override;

  Status ReadAllRegisterValues(lldb::WritableDataBufferSP &data_sp) override;

  Status WriteAllRegisterValues(const lldb::DataBufferSP &data_sp) override;

private:
  enum RegSetKind {
    GPRegSet,
    FPRegSet,
    WCookieRegSet,
  };

  // The register infos lay out struct reg, struct fpreg and the StackGhost
  // cookie one after the other, so registers are accessed through their
  // byte_offset.
  struct reg m_gpr;
  struct fpreg m_fpr;
  register_t m_wcookie;

  RegisterInfoOpenBSD_sparc64 &GetRegisterInfo() const;

  static std::optional<RegSetKind> GetSetForNativeRegNum(uint32_t reg_num);

  Status ReadRegisterSet(RegSetKind set);
  Status WriteRegisterSet(RegSetKind set);

  Status ReadWindow();
  Status WriteWindow();

  uint8_t *GetRegisterData(RegSetKind set, const RegisterInfo &reg_info);
};

} // namespace process_openbsd
} // namespace lldb_private

#endif // LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_NATIVEREGISTERCONTEXTOPENBSD_SPARC64_H

#endif // defined(__sparc64__)
