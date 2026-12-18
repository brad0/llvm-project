//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#if defined(__sparc__)

#include "NativeRegisterContextLinux_sparc.h"

#include "Plugins/Process/Linux/NativeProcessLinux.h"
#include "Register/Linux/RegisterInfoLinux_sparc.h"
#include "Register/Linux/RegisterInfoLinux_sparc64.h"
#include "lldb/Utility/DataBufferHeap.h"
#include "lldb/Utility/RegisterValue.h"
#include "lldb/Utility/Status.h"

// System includes - They have to be included after framework includes because
// they define some macros which collide with variable names in other modules
#include <elf.h>
#include <sys/uio.h>

#include <cassert>
#include <cstring>

using namespace lldb;
using namespace lldb_private;
using namespace lldb_private::process_linux;

// The "in syscall" bit of %tstate, and of %psr for 32-bit processes. The
// kernel restarts an interrupted system call at %pc and %npc if it is set.
static constexpr uint64_t TSTATE_SYSCALL = 0x20;
static constexpr uint64_t PSR_SYSCALL = 0x4000;

std::unique_ptr<NativeRegisterContextLinux>
NativeRegisterContextLinux::CreateHostNativeRegisterContextLinux(
    const ArchSpec &target_arch, NativeThreadLinux &native_thread) {
  switch (target_arch.GetMachine()) {
  case llvm::Triple::sparc:
    return std::make_unique<NativeRegisterContextLinux_sparc>(
        target_arch, native_thread,
        std::make_unique<RegisterInfoLinux_sparc>(target_arch));
  case llvm::Triple::sparcv9:
    return std::make_unique<NativeRegisterContextLinux_sparc>(
        target_arch, native_thread,
        std::make_unique<RegisterInfoLinux_sparc64>(target_arch));
  default:
    llvm_unreachable("have no register context for architecture");
  }
}

llvm::Expected<ArchSpec>
NativeRegisterContextLinux::DetermineArchitecture(lldb::tid_t tid) {
  // The NT_PRSTATUS register set of a 32-bit process is smaller than the
  // 36 64-bit registers of a sparc64 process.
  return DetermineArchitectureViaGPR(tid, 36 * sizeof(uint64_t));
}

NativeRegisterContextLinux_sparc::NativeRegisterContextLinux_sparc(
    const ArchSpec &target_arch, NativeThreadProtocol &native_thread,
    std::unique_ptr<RegisterInfoAndSetInterface> register_info_up)
    : NativeRegisterContextRegisterInfo(native_thread,
                                        register_info_up.release()),
      NativeRegisterContextLinux(native_thread) {
  ::memset(m_gpr, 0, sizeof(m_gpr));
  ::memset(m_fpr, 0, sizeof(m_fpr));
  assert(GetGPRSize() <= sizeof(m_gpr) && GetFPRSize() <= sizeof(m_fpr));
  m_npc_info = FindRegister("npc");
  if ((m_flags_info = FindRegister("tstate")))
    m_syscall_bit = TSTATE_SYSCALL;
  else if ((m_flags_info = FindRegister("psr")))
    m_syscall_bit = PSR_SYSCALL;
}

const RegisterInfoAndSetInterface &
NativeRegisterContextLinux_sparc::GetRegisterInfo() const {
  return static_cast<const RegisterInfoAndSetInterface &>(
      NativeRegisterContextRegisterInfo::GetRegisterInfoInterface());
}

const RegisterInfo *
NativeRegisterContextLinux_sparc::FindRegister(llvm::StringRef name) const {
  const RegisterInfo *infos = GetRegisterInfo().GetRegisterInfo();
  for (uint32_t i = 0; i < GetRegisterInfo().GetRegisterCount(); ++i)
    if (name == infos[i].name)
      return &infos[i];
  return nullptr;
}

uint32_t NativeRegisterContextLinux_sparc::GetRegisterSetCount() const {
  return GetRegisterInfo().GetRegisterSetCount();
}

const RegisterSet *
NativeRegisterContextLinux_sparc::GetRegisterSet(uint32_t set_index) const {
  return GetRegisterInfo().GetRegisterSet(set_index);
}

uint32_t NativeRegisterContextLinux_sparc::GetUserRegisterCount() const {
  uint32_t count = 0;
  for (uint32_t set_index = 0; set_index < GetRegisterSetCount(); ++set_index)
    count += GetRegisterSet(set_index)->num_registers;
  return count;
}

Status
NativeRegisterContextLinux_sparc::ReadRegister(const RegisterInfo *reg_info,
                                               RegisterValue &reg_value) {
  if (!reg_info)
    return Status::FromErrorString("reg_info NULL");

  // The register infos place the floating-point registers right after the
  // general purpose registers.
  Status error;
  const uint8_t *src;
  size_t offset = reg_info->byte_offset;
  if (offset < GetGPRSize()) {
    error = ReadGPR();
    if (error.Fail())
      return error;
    if (offset + reg_info->byte_size > GetGPRSize())
      return Status::FromErrorString("register is outside of the GPRs");
    src = m_gpr + offset;
  } else {
    error = ReadFPR();
    if (error.Fail())
      return error;
    offset -= GetGPRSize();
    if (offset + reg_info->byte_size > GetFPRSize())
      return Status::FromErrorString("register is outside of the FPRs");
    src = m_fpr + offset;
  }

  reg_value.SetFromMemoryData(*reg_info, src, reg_info->byte_size,
                              GetByteOrder(), error);
  return error;
}

Status NativeRegisterContextLinux_sparc::WriteUInt(const RegisterInfo &reg_info,
                                                   uint64_t value) {
  Status error;
  RegisterValue reg_value;
  if (!reg_value.SetUInt(value, reg_info.byte_size))
    return Status::FromErrorStringWithFormat("cannot set %s", reg_info.name);
  reg_value.GetAsMemoryData(reg_info, m_gpr + reg_info.byte_offset,
                            reg_info.byte_size, GetByteOrder(), error);
  return error;
}

Status NativeRegisterContextLinux_sparc::WriteRegister(
    const RegisterInfo *reg_info, const RegisterValue &reg_value) {
  if (!reg_info)
    return Status::FromErrorString("reg_info NULL");

  // %g0 is always zero.
  if (llvm::StringRef(reg_info->name) == "g0")
    return Status();

  Status error;
  size_t offset = reg_info->byte_offset;
  if (offset < GetGPRSize()) {
    if (offset + reg_info->byte_size > GetGPRSize())
      return Status::FromErrorString("register is outside of the GPRs");

    // Writing the general purpose registers also writes the locals and ins
    // back to the stack, so read them again in case the memory changed.
    m_gpr_is_valid = false;
    error = ReadGPR();
    if (error.Fail())
      return error;
    reg_value.GetAsMemoryData(*reg_info, m_gpr + offset, reg_info->byte_size,
                              GetByteOrder(), error);
    if (error.Fail())
      return error;

    // A new %pc also needs a new %npc. Also clear the "in syscall" bit, so
    // the kernel does not restart an interrupted system call at the old %pc.
    if (reg_info->kinds[lldb::eRegisterKindGeneric] == LLDB_REGNUM_GENERIC_PC &&
        m_npc_info) {
      uint64_t npc = reg_value.GetAsUInt64() + 4;
      if (m_npc_info->byte_size == 4)
        npc &= UINT32_MAX;
      error = WriteUInt(*m_npc_info, npc);
      if (error.Fail())
        return error;
      if (m_flags_info) {
        RegisterValue flags;
        flags.SetFromMemoryData(*m_flags_info,
                                m_gpr + m_flags_info->byte_offset,
                                m_flags_info->byte_size, GetByteOrder(), error);
        if (error.Fail())
          return error;
        error = WriteUInt(*m_flags_info, flags.GetAsUInt64() & ~m_syscall_bit);
        if (error.Fail())
          return error;
      }
    }
    return WriteGPR();
  }

  offset -= GetGPRSize();
  if (offset + reg_info->byte_size > GetFPRSize())
    return Status::FromErrorString("register is outside of the FPRs");
  error = ReadFPR();
  if (error.Fail())
    return error;
  reg_value.GetAsMemoryData(*reg_info, m_fpr + offset, reg_info->byte_size,
                            GetByteOrder(), error);
  if (error.Fail())
    return error;
  return WriteFPR();
}

Status NativeRegisterContextLinux_sparc::ReadAllRegisterValues(
    lldb::WritableDataBufferSP &data_sp) {
  Status error = ReadGPR();
  if (error.Fail())
    return error;
  error = ReadFPR();
  if (error.Fail())
    return error;

  data_sp.reset(new DataBufferHeap(GetGPRSize() + GetFPRSize(), 0));
  uint8_t *dst = data_sp->GetBytes();
  ::memcpy(dst, m_gpr, GetGPRSize());
  ::memcpy(dst + GetGPRSize(), m_fpr, GetFPRSize());
  return error;
}

Status NativeRegisterContextLinux_sparc::WriteAllRegisterValues(
    const lldb::DataBufferSP &data_sp) {
  if (!data_sp || data_sp->GetByteSize() != GetGPRSize() + GetFPRSize())
    return Status::FromErrorStringWithFormat(
        "NativeRegisterContextLinux_sparc::%s invalid data_sp provided",
        __FUNCTION__);

  const uint8_t *src = data_sp->GetBytes();
  ::memcpy(m_gpr, src, GetGPRSize());
  Status error = WriteGPR();
  if (error.Fail())
    return error;

  ::memcpy(m_fpr, src + GetGPRSize(), GetFPRSize());
  return WriteFPR();
}

void NativeRegisterContextLinux_sparc::InvalidateAllRegisters() {
  m_gpr_is_valid = false;
  m_fpr_is_valid = false;
}

Status NativeRegisterContextLinux_sparc::ReadGPR() {
  if (m_gpr_is_valid)
    return Status();

  struct iovec iov;
  iov.iov_base = m_gpr;
  iov.iov_len = GetGPRSize();
  Status error = ReadRegisterSet(&iov, GetGPRSize(), NT_PRSTATUS);
  if (error.Success())
    m_gpr_is_valid = true;
  return error;
}

Status NativeRegisterContextLinux_sparc::WriteGPR() {
  struct iovec iov;
  iov.iov_base = m_gpr;
  iov.iov_len = GetGPRSize();
  m_gpr_is_valid = false;
  return WriteRegisterSet(&iov, GetGPRSize(), NT_PRSTATUS);
}

Status NativeRegisterContextLinux_sparc::ReadFPR() {
  if (m_fpr_is_valid)
    return Status();

  struct iovec iov;
  iov.iov_base = m_fpr;
  iov.iov_len = GetFPRSize();
  Status error = ReadRegisterSet(&iov, GetFPRSize(), NT_PRFPREG);
  if (error.Success())
    m_fpr_is_valid = true;
  return error;
}

Status NativeRegisterContextLinux_sparc::WriteFPR() {
  struct iovec iov;
  iov.iov_base = m_fpr;
  iov.iov_len = GetFPRSize();
  m_fpr_is_valid = false;
  return WriteRegisterSet(&iov, GetFPRSize(), NT_PRFPREG);
}

#endif // defined(__sparc__)
