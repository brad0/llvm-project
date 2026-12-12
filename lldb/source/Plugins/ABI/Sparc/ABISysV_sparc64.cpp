//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "ABISysV_sparc64.h"
#include "Utility/SPARC_DWARF_Registers.h"

#include "lldb/Core/PluginManager.h"
#include "lldb/Core/Value.h"
#include "lldb/Symbol/CompilerType.h"
#include "lldb/Target/Process.h"
#include "lldb/Target/RegisterContext.h"
#include "lldb/Target/StackFrame.h"
#include "lldb/Target/Thread.h"
#include "lldb/Utility/DataBufferHeap.h"
#include "lldb/Utility/DataExtractor.h"
#include "lldb/Utility/RegisterValue.h"
#include "lldb/Utility/Status.h"
#include "lldb/ValueObject/ValueObjectConstResult.h"
#include "lldb/ValueObject/ValueObjectMemory.h"

#include "llvm/Support/Endian.h"
#include "llvm/Support/MathExtras.h"
#include "llvm/TargetParser/Triple.h"

#include <cstring>
#include <optional>
#include <string>

using namespace lldb;
using namespace lldb_private;
using namespace sparc_dwarf;

// The register save area of a frame holds %l0-%l7 and %i0-%i7. The stack
// slots for the arguments follow it, and the first six of them are reserved
// for the arguments passed in %o0-%o5.
static constexpr uint64_t k_reg_save_area_size = 16 * 8;
static constexpr uint64_t k_min_frame_size = k_reg_save_area_size + 6 * 8;

// Aggregates of up to this size are returned in registers.
static constexpr uint64_t k_max_reg_return_size = 32;

// RegisterKind: EHFrame, DWARF, Generic, Process Plugin, LLDB

// clang-format off
#define DEFINE_GPR(name, alt, generic)                                         \
  {                                                                            \
    #name, alt, 8, 0, eEncodingUint, eFormatHex,                               \
        {dwarf_##name, dwarf_##name, generic, LLDB_INVALID_REGNUM,             \
         LLDB_INVALID_REGNUM},                                                 \
        nullptr, nullptr, nullptr,                                             \
  }

#define DEFINE_FPR(name, size)                                                 \
  {                                                                            \
    #name, nullptr, size, 0, eEncodingIEEE754, eFormatFloat,                   \
        {dwarf_##name, dwarf_##name, LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM, \
         LLDB_INVALID_REGNUM},                                                 \
        nullptr, nullptr, nullptr,                                             \
  }

#define DEFINE_CTL(name, size, generic)                                        \
  {                                                                            \
    #name, nullptr, size, 0, eEncodingUint, eFormatHex,                        \
        {LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM, generic,                    \
         LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM},                            \
        nullptr, nullptr, nullptr,                                             \
  }

static const RegisterInfo g_register_infos[] = {
    DEFINE_GPR(g0, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g1, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g2, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g3, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g4, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g5, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g6, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(g7, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(o0, nullptr, LLDB_REGNUM_GENERIC_ARG1),
    DEFINE_GPR(o1, nullptr, LLDB_REGNUM_GENERIC_ARG2),
    DEFINE_GPR(o2, nullptr, LLDB_REGNUM_GENERIC_ARG3),
    DEFINE_GPR(o3, nullptr, LLDB_REGNUM_GENERIC_ARG4),
    DEFINE_GPR(o4, nullptr, LLDB_REGNUM_GENERIC_ARG5),
    DEFINE_GPR(o5, nullptr, LLDB_REGNUM_GENERIC_ARG6),
    DEFINE_GPR(o6, "sp", LLDB_REGNUM_GENERIC_SP),
    DEFINE_GPR(o7, nullptr, LLDB_REGNUM_GENERIC_RA),
    DEFINE_GPR(l0, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l1, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l2, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l3, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l4, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l5, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l6, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(l7, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i0, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i1, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i2, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i3, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i4, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i5, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_GPR(i6, "fp", LLDB_REGNUM_GENERIC_FP),
    DEFINE_GPR(i7, nullptr, LLDB_INVALID_REGNUM),
    DEFINE_CTL(pc, 8, LLDB_REGNUM_GENERIC_PC),
    DEFINE_CTL(npc, 8, LLDB_INVALID_REGNUM),
    DEFINE_CTL(tstate, 8, LLDB_REGNUM_GENERIC_FLAGS),
    DEFINE_CTL(y, 4, LLDB_INVALID_REGNUM),
    DEFINE_FPR(f0, 4),
    DEFINE_FPR(f1, 4),
    DEFINE_FPR(f2, 4),
    DEFINE_FPR(f3, 4),
    DEFINE_FPR(f4, 4),
    DEFINE_FPR(f5, 4),
    DEFINE_FPR(f6, 4),
    DEFINE_FPR(f7, 4),
    DEFINE_FPR(f8, 4),
    DEFINE_FPR(f9, 4),
    DEFINE_FPR(f10, 4),
    DEFINE_FPR(f11, 4),
    DEFINE_FPR(f12, 4),
    DEFINE_FPR(f13, 4),
    DEFINE_FPR(f14, 4),
    DEFINE_FPR(f15, 4),
    DEFINE_FPR(f16, 4),
    DEFINE_FPR(f17, 4),
    DEFINE_FPR(f18, 4),
    DEFINE_FPR(f19, 4),
    DEFINE_FPR(f20, 4),
    DEFINE_FPR(f21, 4),
    DEFINE_FPR(f22, 4),
    DEFINE_FPR(f23, 4),
    DEFINE_FPR(f24, 4),
    DEFINE_FPR(f25, 4),
    DEFINE_FPR(f26, 4),
    DEFINE_FPR(f27, 4),
    DEFINE_FPR(f28, 4),
    DEFINE_FPR(f29, 4),
    DEFINE_FPR(f30, 4),
    DEFINE_FPR(f31, 4),
    DEFINE_FPR(f32, 8),
    DEFINE_FPR(f34, 8),
    DEFINE_FPR(f36, 8),
    DEFINE_FPR(f38, 8),
    DEFINE_FPR(f40, 8),
    DEFINE_FPR(f42, 8),
    DEFINE_FPR(f44, 8),
    DEFINE_FPR(f46, 8),
    DEFINE_FPR(f48, 8),
    DEFINE_FPR(f50, 8),
    DEFINE_FPR(f52, 8),
    DEFINE_FPR(f54, 8),
    DEFINE_FPR(f56, 8),
    DEFINE_FPR(f58, 8),
    DEFINE_FPR(f60, 8),
    DEFINE_FPR(f62, 8),
    DEFINE_CTL(fsr, 8, LLDB_INVALID_REGNUM),
};

#undef DEFINE_GPR
#undef DEFINE_FPR
#undef DEFINE_CTL
// clang-format on

const RegisterInfo *ABISysV_sparc64::GetRegisterInfoArray(uint32_t &count) {
  count = std::size(g_register_infos);
  return g_register_infos;
}

ABISP ABISysV_sparc64::CreateInstance(ProcessSP process_sp,
                                      const ArchSpec &arch) {
  if (arch.GetTriple().getArch() == llvm::Triple::sparcv9)
    return ABISP(
        new ABISysV_sparc64(std::move(process_sp), MakeMCRegisterInfo(arch)));
  return ABISP();
}

void ABISysV_sparc64::Initialize() {
  PluginManager::RegisterPlugin(GetPluginNameStatic(),
                                "System V ABI for sparc64 targets",
                                CreateInstance);
}

void ABISysV_sparc64::Terminate() {
  PluginManager::UnregisterPlugin(CreateInstance);
}

bool ABISysV_sparc64::PrepareTrivialCall(Thread &thread, addr_t sp,
                                         addr_t func_addr, addr_t return_addr,
                                         llvm::ArrayRef<addr_t> args) const {
  return PrepareCall(thread, sp, func_addr, return_addr, args, k_min_frame_size,
                     k_min_frame_size, 16);
}

bool ABISysV_sparc64::GetArgumentValues(Thread &thread,
                                        ValueList &values) const {
  RegisterContext *reg_ctx = thread.GetRegisterContext().get();
  ProcessSP process_sp = thread.GetProcess();
  if (!reg_ctx || !process_sp)
    return false;

  const addr_t sp = reg_ctx->GetSP(0);
  if (!sp)
    return false;

  // Each argument has an 8-byte stack slot, but the first six are passed in
  // %o0-%o5. An integer is right-justified in its slot.
  const addr_t slots_addr = sp + GetStackBias() + k_reg_save_area_size;

  for (size_t i = 0; i < values.GetSize(); ++i) {
    Value *value = values.GetValueAtIndex(i);
    if (!value)
      return false;

    CompilerType type = value->GetCompilerType();
    std::optional<uint64_t> byte_size =
        llvm::expectedToOptional(type.GetByteSize(&thread));
    if (!byte_size || *byte_size == 0 || *byte_size > 8)
      return false;

    bool is_signed = false;
    if (!type.IsIntegerOrEnumerationType(is_signed) && !type.IsPointerType())
      return false;

    Scalar &scalar = value->GetScalar();
    if (i < 6) {
      const std::string name = "o" + std::to_string(i);
      const RegisterInfo *reg_info = reg_ctx->GetRegisterInfoByName(name);
      if (!reg_info)
        return false;
      scalar = reg_ctx->ReadRegisterAsUnsigned(reg_info, 0);
      scalar.TruncOrExtendTo(*byte_size * 8, is_signed);
    } else {
      Status error;
      const addr_t slot_addr = slots_addr + i * 8;
      if (!process_sp->ReadScalarIntegerFromMemory(
              slot_addr + 8 - *byte_size, *byte_size, is_signed, scalar, error))
        return false;
    }
  }
  return true;
}

// Read the floating-point value of \a size bytes that starts in the 32-bit
// floating-point register %f<word> into \a buf.
static bool ReadFloatRegisters(RegisterContext &reg_ctx, uint64_t word,
                               uint8_t *buf, uint64_t size) {
  for (uint64_t i = 0; i < size / 4; ++i) {
    const std::string name = "f" + std::to_string(word + i);
    if (!ABISparc::ReadRegisterBytes(reg_ctx, name, buf + i * 4, 4))
      return false;
  }
  return true;
}

static void ExtractFloatValues(RegisterContext &reg_ctx,
                               ExecutionContextScope *exe_scope,
                               const CompilerType &type, uint64_t offset,
                               uint8_t *buf, uint64_t buf_size);

// Copy the floating-point fields of a structure that is returned in
// registers from the floating-point registers into \a buf. A floating-point
// field at offset N in the structure is returned in the floating-point
// registers that start at %f(N / 4); the other fields are in %o0-%o3.
static void ExtractFloatFields(RegisterContext &reg_ctx,
                               ExecutionContextScope *exe_scope,
                               const CompilerType &type, uint64_t offset,
                               uint8_t *buf, uint64_t buf_size) {
  const uint32_t num_fields = type.GetNumFields();
  for (uint32_t i = 0; i < num_fields; ++i) {
    std::string name;
    uint64_t bit_offset = 0;
    uint32_t bitfield_bit_size = 0;
    bool is_bitfield = false;
    CompilerType field_type = type.GetFieldAtIndex(
        i, name, &bit_offset, &bitfield_bit_size, &is_bitfield);
    if (is_bitfield)
      continue;
    ExtractFloatValues(reg_ctx, exe_scope, field_type, offset + bit_offset / 8,
                       buf, buf_size);
  }
}

static void ExtractFloatValues(RegisterContext &reg_ctx,
                               ExecutionContextScope *exe_scope,
                               const CompilerType &type, uint64_t offset,
                               uint8_t *buf, uint64_t buf_size) {
  const CompilerType canonical_type = type.GetCanonicalType();
  std::optional<uint64_t> byte_size =
      llvm::expectedToOptional(canonical_type.GetByteSize(exe_scope));
  if (!byte_size || offset + *byte_size > buf_size)
    return;

  if (canonical_type.IsFloatingPointType()) {
    // The parts of a complex value are in consecutive registers.
    if (offset % 4 == 0 && *byte_size % 4 == 0)
      ReadFloatRegisters(reg_ctx, offset / 4, buf + offset, *byte_size);
    return;
  }

  CompilerType element_type;
  uint64_t element_count = 0;
  if (canonical_type.IsArrayType(&element_type, &element_count)) {
    std::optional<uint64_t> element_size =
        llvm::expectedToOptional(element_type.GetByteSize(exe_scope));
    if (!element_size)
      return;
    for (uint64_t i = 0; i < element_count; ++i)
      ExtractFloatValues(reg_ctx, exe_scope, element_type,
                         offset + i * *element_size, buf, buf_size);
    return;
  }

  // The fields of a union are returned in %o0-%o3.
  const TypeClass type_class = canonical_type.GetTypeClass();
  if (type_class == eTypeClassStruct || type_class == eTypeClassClass)
    ExtractFloatFields(reg_ctx, exe_scope, canonical_type, offset, buf,
                       buf_size);
}

ValueObjectSP
ABISysV_sparc64::GetReturnValueObjectImpl(Thread &thread,
                                          CompilerType &type) const {
  if (!type)
    return ValueObjectSP();

  RegisterContextSP reg_ctx_sp = thread.GetRegisterContext();
  if (!reg_ctx_sp)
    return ValueObjectSP();
  RegisterContext &reg_ctx = *reg_ctx_sp;

  std::optional<uint64_t> byte_size =
      llvm::expectedToOptional(type.GetByteSize(&thread));
  if (!byte_size || *byte_size == 0)
    return ValueObjectSP();

  const uint32_t type_flags = type.GetTypeInfo();
  WritableDataBufferSP data_sp =
      std::make_shared<DataBufferHeap>(*byte_size, 0);
  uint8_t *buf = data_sp->GetBytes();

  if (type_flags & eTypeIsFloat) {
    // A float is returned in %f0, a double in %f0-%f1, a long double in
    // %f0-%f3, and the parts of a complex value in consecutive registers
    // from %f0.
    if (*byte_size % 4 != 0 || *byte_size > 32 ||
        !ReadFloatRegisters(reg_ctx, 0, buf, *byte_size))
      return ValueObjectSP();
  } else if (type_flags & (eTypeIsInteger | eTypeIsEnumeration |
                           eTypeIsPointer | eTypeIsReference)) {
    // An integer is returned in %o0, extended to 64 bits. A 128-bit integer
    // is returned in %o0 and %o1.
    if (*byte_size <= 8) {
      uint8_t reg_buf[8];
      if (!ReadRegisterBytes(reg_ctx, "o0", reg_buf, sizeof(reg_buf)))
        return ValueObjectSP();
      std::memcpy(buf, reg_buf + 8 - *byte_size, *byte_size);
    } else if (*byte_size == 16) {
      if (!ReadRegisterBytes(reg_ctx, "o0", buf, 8) ||
          !ReadRegisterBytes(reg_ctx, "o1", buf + 8, 8))
        return ValueObjectSP();
    } else {
      return ValueObjectSP();
    }
  } else if (type_flags & (eTypeIsStructUnion | eTypeIsClass)) {
    if (*byte_size > k_max_reg_return_size) {
      // The caller passes the address of the return value in %o0, and the
      // function returns it in %o0.
      const RegisterInfo *o0_info = reg_ctx.GetRegisterInfoByName("o0");
      if (!o0_info)
        return ValueObjectSP();
      const addr_t addr =
          reg_ctx.ReadRegisterAsUnsigned(o0_info, LLDB_INVALID_ADDRESS);
      if (addr == LLDB_INVALID_ADDRESS)
        return ValueObjectSP();
      return ValueObjectMemory::Create(&thread, "", Address(addr), type);
    }

    // The aggregate is laid out in %o0-%o3 as it is in memory, except for
    // the floating-point fields of a structure, which are in the
    // floating-point registers.
    uint8_t reg_buf[k_max_reg_return_size];
    for (uint64_t i = 0; i * 8 < *byte_size; ++i) {
      const std::string name = "o" + std::to_string(i);
      if (!ReadRegisterBytes(reg_ctx, name, reg_buf + i * 8, 8))
        return ValueObjectSP();
    }
    std::memcpy(buf, reg_buf, *byte_size);
    if (type.GetCanonicalType().GetTypeClass() != eTypeClassUnion)
      ExtractFloatFields(reg_ctx, &thread, type.GetCanonicalType(), 0, buf,
                         *byte_size);
  } else {
    return ValueObjectSP();
  }

  DataExtractor data(data_sp, eByteOrderBig, 8);
  return ValueObjectConstResult::Create(&thread, type, "", data);
}

Status ABISysV_sparc64::SetReturnValueObject(StackFrameSP &frame_sp,
                                             ValueObjectSP &new_value_sp) {
  if (!new_value_sp)
    return Status::FromErrorString("Empty value object for return value.");

  CompilerType type = new_value_sp->GetCompilerType();
  if (!type)
    return Status::FromErrorString("Null clang type for return value.");

  DataExtractor data;
  Status data_error;
  const size_t num_bytes = new_value_sp->GetData(data, data_error);
  if (data_error.Fail())
    return Status::FromErrorStringWithFormat(
        "Could not convert return value to raw data: %s",
        data_error.AsCString());

  uint8_t buf[16] = {};
  const uint32_t type_flags = type.GetTypeInfo();
  if ((type_flags & eTypeIsFloat) && !(type_flags & eTypeIsComplex)) {
    // A float is returned in %f0, a double in %f0-%f1 and a long double in
    // %f0-%f3.
    if (num_bytes != 4 && num_bytes != 8 && num_bytes != 16)
      return Status::FromErrorString(
          "unsupported size for a floating-point return value");
    data.CopyByteOrderedData(0, num_bytes, buf, num_bytes, eByteOrderBig);
    for (size_t i = 0; i < num_bytes / 4; ++i) {
      const std::string name = "f" + std::to_string(i);
      Status error = WriteReturnRegister(frame_sp, name, buf + i * 4, 4);
      if (error.Fail())
        return error;
    }
    return Status();
  }

  if (type_flags & (eTypeIsInteger | eTypeIsEnumeration | eTypeIsPointer |
                    eTypeIsReference)) {
    // An integer is returned in %o0, extended to 64 bits.
    if (num_bytes == 0 || num_bytes > 8)
      return Status::FromErrorString(
          "Returning integer values longer than 64 bits is not supported.");
    lldb::offset_t offset = 0;
    uint64_t raw_value = data.GetMaxU64(&offset, num_bytes);
    if ((type_flags & eTypeIsSigned) && num_bytes < 8)
      raw_value = llvm::SignExtend64(raw_value, num_bytes * 8);
    llvm::support::endian::write64be(buf, raw_value);
    return WriteReturnRegister(frame_sp, "o0", buf, 8);
  }

  return Status::FromErrorString(
      "Only setting simple integer and float return values is supported.");
}

void ABISysV_sparc64::FixSavedRegisterValue(Thread &thread,
                                            const RegisterInfo &reg_info,
                                            RegisterValue &value) {
  // OpenBSD (StackGhost) saves the return address (%i7) of a register window
  // XORed with a per-process cookie, which its register contexts provide as
  // the wcookie register.
  if (llvm::StringRef(reg_info.name) != "i7")
    return;

  RegisterContextSP reg_ctx_sp = thread.GetRegisterContext();
  if (!reg_ctx_sp)
    return;
  const RegisterInfo *cookie_info =
      reg_ctx_sp->GetRegisterInfoByName("wcookie");
  if (!cookie_info)
    return;

  RegisterValue cookie;
  if (!reg_ctx_sp->ReadRegister(cookie_info, cookie))
    return;

  bool success = false;
  const uint64_t cookie_value = cookie.GetAsUInt64(0, &success);
  if (!success || cookie_value == 0)
    return;

  const uint64_t saved_value = value.GetAsUInt64(0, &success);
  if (success)
    value.SetUInt64(saved_value ^ cookie_value);
}
