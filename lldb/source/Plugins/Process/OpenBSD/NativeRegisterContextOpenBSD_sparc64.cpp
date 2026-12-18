//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#if defined(__sparc64__)

#include "NativeRegisterContextOpenBSD_sparc64.h"

#include "lldb/Utility/DataBufferHeap.h"
#include "lldb/Utility/Log.h"
#include "lldb/Utility/RegisterValue.h"
#include "lldb/Utility/Status.h"
#include "llvm/Support/ErrorHandling.h"

#include "Plugins/Process/OpenBSD/NativeProcessOpenBSD.h"
#include "Plugins/Process/POSIX/ProcessPOSIXLog.h"
#include "Register/Arch/lldb-sparc64-register-enums.h"

// clang-format off
#include <sys/types.h>
#include <sys/ptrace.h>
// clang-format on

#include <cinttypes>
#include <cstddef>
#include <cstring>

using namespace lldb;
using namespace lldb_private;
using namespace lldb_private::process_openbsd;

// The value added to %sp to get the address of the register save area.
static constexpr addr_t k_stack_bias = 2047;

// The register infos lay out struct reg, struct fpreg and the StackGhost
// cookie one after the other.
static_assert(sizeof(struct reg) == 288);
static_assert(sizeof(struct fpreg) == 272);
static_assert(offsetof(struct reg, r_local) + sizeof(reg::r_local) ==
              offsetof(struct reg, r_in));

std::unique_ptr<NativeRegisterContextOpenBSD>
NativeRegisterContextOpenBSD::CreateHostNativeRegisterContextOpenBSD(
    const ArchSpec &target_arch, NativeThreadProtocol &native_thread) {
  return std::make_unique<NativeRegisterContextOpenBSD_sparc64>(target_arch,
                                                                native_thread);
}

NativeRegisterContextOpenBSD_sparc64::NativeRegisterContextOpenBSD_sparc64(
    const ArchSpec &target_arch, NativeThreadProtocol &native_thread)
    : NativeRegisterContextOpenBSD(
          native_thread, new RegisterInfoOpenBSD_sparc64(target_arch)),
      m_gpr(), m_fpr(), m_wcookie() {}

RegisterInfoOpenBSD_sparc64 &
NativeRegisterContextOpenBSD_sparc64::GetRegisterInfo() const {
  return static_cast<RegisterInfoOpenBSD_sparc64 &>(
      *m_register_info_interface_up);
}

uint32_t NativeRegisterContextOpenBSD_sparc64::GetRegisterSetCount() const {
  return GetRegisterInfo().GetRegisterSetCount();
}

const RegisterSet *
NativeRegisterContextOpenBSD_sparc64::GetRegisterSet(uint32_t set_index) const {
  return GetRegisterInfo().GetRegisterSet(set_index);
}

uint32_t NativeRegisterContextOpenBSD_sparc64::GetUserRegisterCount() const {
  uint32_t count = 0;
  for (uint32_t set_index = 0; set_index < GetRegisterSetCount(); ++set_index)
    count += GetRegisterSet(set_index)->num_registers;
  return count;
}

std::optional<NativeRegisterContextOpenBSD_sparc64::RegSetKind>
NativeRegisterContextOpenBSD_sparc64::GetSetForNativeRegNum(uint32_t reg_num) {
  if (reg_num >= k_first_gpr_sparc64 && reg_num <= k_last_gpr_sparc64)
    return GPRegSet;
  if (reg_num >= k_first_fpr_sparc64 && reg_num <= k_last_fpr_sparc64)
    return FPRegSet;
  if (reg_num == lldb_wcookie_sparc64)
    return WCookieRegSet;
  return std::nullopt;
}

static bool IsWindowRegister(uint32_t reg_num) {
  return reg_num >= lldb_l0_sparc64 && reg_num <= lldb_i7_sparc64;
}

// The locals and ins of the current register window are in the register save
// area at %sp + 2047 while the thread is stopped, which is where the kernel
// loads them from when the thread resumes. The return address (%i7) is saved
// XORed with the StackGhost cookie. PT_GETREGS gives a copy of them from when
// the thread entered the kernel, and PT_SETREGS does not change them.
Status NativeRegisterContextOpenBSD_sparc64::ReadWindow() {
  Status error = ReadRegisterSet(WCookieRegSet);
  if (error.Fail())
    return error;

  uint64_t window[16];
  size_t bytes_read = 0;
  error = m_thread.GetProcess().ReadMemory(m_gpr.r_out[6] + k_stack_bias,
                                           window, sizeof(window), bytes_read);
  if (error.Fail())
    return error;
  if (bytes_read != sizeof(window))
    return Status::FromErrorString(
        "could not read the register window from the stack");

  ::memcpy(m_gpr.r_local, window, sizeof(m_gpr.r_local));
  ::memcpy(m_gpr.r_in, window + 8, sizeof(m_gpr.r_in));
  m_gpr.r_in[7] ^= m_wcookie;
  return Status();
}

Status NativeRegisterContextOpenBSD_sparc64::WriteWindow() {
  Status error = ReadRegisterSet(WCookieRegSet);
  if (error.Fail())
    return error;

  uint64_t window[16];
  ::memcpy(window, m_gpr.r_local, sizeof(m_gpr.r_local));
  ::memcpy(window + 8, m_gpr.r_in, sizeof(m_gpr.r_in));
  window[15] ^= m_wcookie;

  size_t bytes_written = 0;
  error = m_thread.GetProcess().WriteMemory(
      m_gpr.r_out[6] + k_stack_bias, window, sizeof(window), bytes_written);
  if (error.Fail())
    return error;
  if (bytes_written != sizeof(window))
    return Status::FromErrorString(
        "could not write the register window to the stack");
  return Status();
}

Status NativeRegisterContextOpenBSD_sparc64::ReadRegisterSet(RegSetKind set) {
  switch (set) {
  case GPRegSet: {
    Status error = NativeProcessOpenBSD::PtraceWrapper(
        PT_GETREGS, m_thread.GetID(), &m_gpr);
    if (error.Fail())
      return error;
    // Keep the copy of the register window from PT_GETREGS if the stack
    // cannot be read.
    if (Status window_error = ReadWindow(); window_error.Fail())
      LLDB_LOG(GetLog(POSIXLog::Registers),
               "could not read the register window of thread {0}: {1}",
               m_thread.GetID(), window_error);
    return Status();
  }
  case FPRegSet:
    return NativeProcessOpenBSD::PtraceWrapper(PT_GETFPREGS, m_thread.GetID(),
                                               &m_fpr);
  case WCookieRegSet:
    return NativeProcessOpenBSD::PtraceWrapper(PT_WCOOKIE, m_thread.GetID(),
                                               &m_wcookie, sizeof(m_wcookie));
  }
  llvm_unreachable("NativeRegisterContextOpenBSD_sparc64::ReadRegisterSet");
}

Status NativeRegisterContextOpenBSD_sparc64::WriteRegisterSet(RegSetKind set) {
  switch (set) {
  case GPRegSet: {
    Status error = NativeProcessOpenBSD::PtraceWrapper(
        PT_SETREGS, m_thread.GetID(), &m_gpr);
    if (error.Fail())
      return error;
    return WriteWindow();
  }
  case FPRegSet:
    return NativeProcessOpenBSD::PtraceWrapper(PT_SETFPREGS, m_thread.GetID(),
                                               &m_fpr);
  case WCookieRegSet:
    return Status::FromErrorString("the StackGhost cookie is read-only");
  }
  llvm_unreachable("NativeRegisterContextOpenBSD_sparc64::WriteRegisterSet");
}

uint8_t *NativeRegisterContextOpenBSD_sparc64::GetRegisterData(
    RegSetKind set, const RegisterInfo &info) {
  uint8_t *base = nullptr;
  size_t base_size = 0;
  uint32_t offset = info.byte_offset;

  switch (set) {
  case GPRegSet:
    base = reinterpret_cast<uint8_t *>(&m_gpr);
    base_size = sizeof(m_gpr);
    break;
  case FPRegSet:
    base = reinterpret_cast<uint8_t *>(&m_fpr);
    base_size = sizeof(m_fpr);
    offset -= sizeof(m_gpr);
    break;
  case WCookieRegSet:
    base = reinterpret_cast<uint8_t *>(&m_wcookie);
    base_size = sizeof(m_wcookie);
    offset -= sizeof(m_gpr) + sizeof(m_fpr);
    break;
  }

  assert(offset + info.byte_size <= base_size);
  UNUSED_IF_ASSERT_DISABLED(base_size);
  return base + offset;
}

Status
NativeRegisterContextOpenBSD_sparc64::ReadRegister(const RegisterInfo *reg_info,
                                                   RegisterValue &reg_value) {
  if (!reg_info)
    return Status::FromErrorString("reg_info NULL");

  const uint32_t reg = reg_info->kinds[lldb::eRegisterKindLLDB];
  if (reg == LLDB_INVALID_REGNUM)
    return Status::FromErrorStringWithFormat(
        "no lldb regnum for %s",
        reg_info->name ? reg_info->name : "<unknown register>");

  std::optional<RegSetKind> set = GetSetForNativeRegNum(reg);
  if (!set)
    return Status::FromErrorStringWithFormat(
        "register \"%s\" is not in any register set", reg_info->name);

  Status error = ReadRegisterSet(*set);
  if (error.Fail())
    return error;

  reg_value.SetBytes(GetRegisterData(*set, *reg_info), reg_info->byte_size,
                     endian::InlHostByteOrder());
  return error;
}

Status NativeRegisterContextOpenBSD_sparc64::WriteRegister(
    const RegisterInfo *reg_info, const RegisterValue &reg_value) {
  if (!reg_info)
    return Status::FromErrorString("reg_info NULL");

  const uint32_t reg = reg_info->kinds[lldb::eRegisterKindLLDB];
  if (reg == LLDB_INVALID_REGNUM)
    return Status::FromErrorStringWithFormat(
        "no lldb regnum for %s",
        reg_info->name ? reg_info->name : "<unknown register>");

  std::optional<RegSetKind> set = GetSetForNativeRegNum(reg);
  if (!set)
    return Status::FromErrorStringWithFormat(
        "register \"%s\" is not in any register set", reg_info->name);

  if (*set == WCookieRegSet)
    return Status::FromErrorStringWithFormat("register \"%s\" is read-only",
                                             reg_info->name);

  Status error = ReadRegisterSet(*set);
  if (error.Fail())
    return error;

  if (reg_value.GetByteSize() != reg_info->byte_size)
    return Status::FromErrorStringWithFormat(
        "value for register \"%s\" has the wrong size, expected %" PRIu32
        ", actual %" PRIu32,
        reg_info->name, reg_info->byte_size, reg_value.GetByteSize());

  ::memcpy(GetRegisterData(*set, *reg_info), reg_value.GetBytes(),
           reg_info->byte_size);

  // Like the kernel does when it sets the pc, continue at the new pc without
  // a delayed control transfer.
  if (reg == lldb_pc_sparc64)
    m_gpr.r_npc = m_gpr.r_pc + 4;

  if (IsWindowRegister(reg))
    return WriteWindow();

  if (*set != GPRegSet)
    return WriteRegisterSet(*set);

  // A new %sp moves the register save area, so save the register window there
  // too, as the processor would when it spills the window.
  if (reg == lldb_o6_sparc64)
    return WriteRegisterSet(GPRegSet);

  return NativeProcessOpenBSD::PtraceWrapper(PT_SETREGS, m_thread.GetID(),
                                             &m_gpr);
}

Status NativeRegisterContextOpenBSD_sparc64::ReadAllRegisterValues(
    lldb::WritableDataBufferSP &data_sp) {
  Status error = ReadRegisterSet(GPRegSet);
  if (error.Fail())
    return error;

  error = ReadRegisterSet(FPRegSet);
  if (error.Fail())
    return error;

  data_sp.reset(new DataBufferHeap(sizeof(m_gpr) + sizeof(m_fpr), 0));
  uint8_t *dst = data_sp->GetBytes();
  ::memcpy(dst, &m_gpr, sizeof(m_gpr));
  ::memcpy(dst + sizeof(m_gpr), &m_fpr, sizeof(m_fpr));

  return error;
}

Status NativeRegisterContextOpenBSD_sparc64::WriteAllRegisterValues(
    const lldb::DataBufferSP &data_sp) {
  if (!data_sp)
    return Status::FromErrorStringWithFormat(
        "NativeRegisterContextOpenBSD_sparc64::%s invalid data_sp provided",
        __FUNCTION__);

  const size_t size = sizeof(m_gpr) + sizeof(m_fpr);
  if (data_sp->GetByteSize() != size)
    return Status::FromErrorStringWithFormat(
        "NativeRegisterContextOpenBSD_sparc64::%s data_sp contained "
        "mismatched data size, expected %zu, actual %" PRIu64,
        __FUNCTION__, size, data_sp->GetByteSize());

  const uint8_t *src = data_sp->GetBytes();
  if (src == nullptr)
    return Status::FromErrorStringWithFormat(
        "NativeRegisterContextOpenBSD_sparc64::%s "
        "DataBuffer::GetBytes() returned a null pointer",
        __FUNCTION__);

  ::memcpy(&m_gpr, src, sizeof(m_gpr));
  ::memcpy(&m_fpr, src + sizeof(m_gpr), sizeof(m_fpr));

  // This writes the register window where the restored %sp points.
  Status error = WriteRegisterSet(GPRegSet);
  if (error.Fail())
    return error;

  return WriteRegisterSet(FPRegSet);
}

#endif // defined(__sparc64__)
