//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#if defined(__sparc__)

#ifndef lldb_NativeRegisterContextLinux_sparc_h
#define lldb_NativeRegisterContextLinux_sparc_h

#include "Plugins/Process/Linux/NativeRegisterContextLinux.h"
#include "Register/RegisterInfoAndSetInterface.h"

#include <memory>

namespace lldb_private {
namespace process_linux {

/// The registers of a SPARC thread, which ptrace reads and writes as the
/// NT_PRSTATUS and NT_PRFPREG register sets. The kernel reads and writes the
/// locals and ins in the register window saved on the stack.
class NativeRegisterContextLinux_sparc : public NativeRegisterContextLinux {
public:
  NativeRegisterContextLinux_sparc(
      const ArchSpec &target_arch, NativeThreadProtocol &native_thread,
      std::unique_ptr<RegisterInfoAndSetInterface> register_info_up);

  uint32_t GetRegisterSetCount() const override;

  uint32_t GetUserRegisterCount() const override;

  const RegisterSet *GetRegisterSet(uint32_t set_index) const override;

  Status ReadRegister(const RegisterInfo *reg_info,
                      RegisterValue &reg_value) override;

  Status WriteRegister(const RegisterInfo *reg_info,
                       const RegisterValue &reg_value) override;

  Status ReadAllRegisterValues(lldb::WritableDataBufferSP &data_sp) override;

  Status WriteAllRegisterValues(const lldb::DataBufferSP &data_sp) override;

  void InvalidateAllRegisters() override;

protected:
  Status ReadGPR() override;

  Status WriteGPR() override;

  Status ReadFPR() override;

  Status WriteFPR() override;

  void *GetGPRBuffer() override { return m_gpr; }

  void *GetFPRBuffer() override { return m_fpr; }

  size_t GetGPRSize() const override { return GetRegisterInfo().GetGPRSize(); }

  size_t GetFPRSize() override { return GetRegisterInfo().GetFPRSize(); }

private:
  const RegisterInfoAndSetInterface &GetRegisterInfo() const;

  const RegisterInfo *FindRegister(llvm::StringRef name) const;

  Status WriteUInt(const RegisterInfo &reg_info, uint64_t value);

  // Large enough for the sparc64 and the 32-bit SPARC register sets.
  alignas(8) uint8_t m_gpr[36 * 8];
  alignas(8) uint8_t m_fpr[99 * 4];
  bool m_gpr_is_valid = false;
  bool m_fpr_is_valid = false;

  const RegisterInfo *m_npc_info;
  // %tstate, or %psr for 32-bit processes, and its "in syscall" bit.
  const RegisterInfo *m_flags_info = nullptr;
  uint64_t m_syscall_bit = 0;
};

} // namespace process_linux
} // namespace lldb_private

#endif // #ifndef lldb_NativeRegisterContextLinux_sparc_h

#endif // defined(__sparc__)
