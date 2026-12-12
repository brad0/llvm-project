//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_ABI_SPARC_ABISYSV_SPARC64_H
#define LLDB_SOURCE_PLUGINS_ABI_SPARC_ABISYSV_SPARC64_H

#include "ABISparc.h"

class ABISysV_sparc64 : public ABISparc {
public:
  ~ABISysV_sparc64() override = default;

  bool PrepareTrivialCall(lldb_private::Thread &thread, lldb::addr_t sp,
                          lldb::addr_t func_addr, lldb::addr_t return_addr,
                          llvm::ArrayRef<lldb::addr_t> args) const override;

  bool GetArgumentValues(lldb_private::Thread &thread,
                         lldb_private::ValueList &values) const override;

  lldb_private::Status
  SetReturnValueObject(lldb::StackFrameSP &frame_sp,
                       lldb::ValueObjectSP &new_value) override;

  lldb::ValueObjectSP
  GetReturnValueObjectImpl(lldb_private::Thread &thread,
                           lldb_private::CompilerType &type) const override;

  bool CallFrameAddressIsValid(lldb::addr_t cfa) override {
    // The CFA is the caller's stack pointer without the stack bias, which is
    // 16-byte aligned.
    return cfa != 0 && (cfa & 0xf) == 0;
  }

  void FixSavedRegisterValue(lldb_private::Thread &thread,
                             const lldb_private::RegisterInfo &reg_info,
                             lldb_private::RegisterValue &value) override;

  const lldb_private::RegisterInfo *
  GetRegisterInfoArray(uint32_t &count) override;

  // Static Functions

  static void Initialize();

  static void Terminate();

  static lldb::ABISP CreateInstance(lldb::ProcessSP process_sp,
                                    const lldb_private::ArchSpec &arch);

  static llvm::StringRef GetPluginNameStatic() { return "sysv-sparc64"; }

  // PluginInterface protocol

  llvm::StringRef GetPluginName() override { return GetPluginNameStatic(); }

protected:
  uint64_t GetStackBias() const override { return 2047; }

  uint32_t GetWordSize() const override { return 8; }

private:
  using ABISparc::ABISparc; // Call CreateInstance instead.
};

#endif // LLDB_SOURCE_PLUGINS_ABI_SPARC_ABISYSV_SPARC64_H
