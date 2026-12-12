//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_ABI_SPARC_ABISPARC_H
#define LLDB_SOURCE_PLUGINS_ABI_SPARC_ABISPARC_H

#include "lldb/Target/ABI.h"
#include "lldb/lldb-private.h"

/// The parts of the SPARC ABIs that are the same for 32-bit and 64-bit SPARC:
/// register windows, the return address and the trivial function call.
class ABISparc : public lldb_private::RegInfoBasedABI {
public:
  static void Initialize();
  static void Terminate();

  size_t GetRedZoneSize() const override { return 0; }

  lldb::UnwindPlanSP CreateFunctionEntryUnwindPlan() override;

  lldb::UnwindPlanSP CreateDefaultUnwindPlan() override;

  bool RegisterIsVolatile(const lldb_private::RegisterInfo *reg_info) override;

  bool GetFallbackRegisterLocation(
      const lldb_private::RegisterInfo *reg_info,
      lldb_private::UnwindPlan::Row::AbstractRegisterLocation &unwind_regloc)
      override;

  bool CodeAddressIsValid(lldb::addr_t pc) override { return (pc & 3) == 0; }

  // A call saves its own address in %o7, and the caller resumes after the
  // call and its delay slot.
  uint64_t GetReturnAddressOffset() const override { return 8; }

  /// Read the value of the register named \a name into \a buf, in target
  /// byte order. The register must be \a size bytes.
  static bool ReadRegisterBytes(lldb_private::RegisterContext &reg_ctx,
                                llvm::StringRef name, uint8_t *buf,
                                size_t size);

  /// Write \a size bytes from \a buf, in target byte order, to the register
  /// named \a name in \a frame_sp, the frame that receives a return value.
  /// If the register is not available in that frame, write the live
  /// register.
  static lldb_private::Status WriteReturnRegister(lldb::StackFrameSP &frame_sp,
                                                  llvm::StringRef name,
                                                  const uint8_t *buf,
                                                  size_t size);

protected:
  using lldb_private::RegInfoBasedABI::RegInfoBasedABI;

  /// The value to add to %sp to get the address of the register save area.
  virtual uint64_t GetStackBias() const = 0;

  /// The size of a general purpose register and of a stack slot.
  virtual uint32_t GetWordSize() const = 0;

  /// Set up the registers and the stack for a call to \a func_addr that
  /// returns to \a return_addr. The frame has room for the register save
  /// area and the arguments, which are in %o0-%o5 and then in the stack slots
  /// that start \a stack_args_offset bytes into the frame.
  bool PrepareCall(lldb_private::Thread &thread, lldb::addr_t sp,
                   lldb::addr_t func_addr, lldb::addr_t return_addr,
                   llvm::ArrayRef<lldb::addr_t> args, uint64_t frame_size,
                   uint64_t stack_args_offset, uint64_t stack_align) const;
};

#endif // LLDB_SOURCE_PLUGINS_ABI_SPARC_ABISPARC_H
