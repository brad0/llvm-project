//===-- ABISysV_sparc.cpp -------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "ABISysV_sparc.h"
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

// The register save area of a frame holds %l0-%l7 and %i0-%i7. It is
// followed by the address for a returned aggregate, and by the stack slots
// for the arguments. The first six slots are reserved for the arguments
// passed in %o0-%o5.
static constexpr uint64_t k_reg_save_area_size = 16 * 4;
static constexpr uint64_t k_aggregate_return_offset = k_reg_save_area_size;
static constexpr uint64_t k_arg_slots_offset = k_aggregate_return_offset + 4;
static constexpr uint64_t k_stack_args_offset = k_arg_slots_offset + 6 * 4;
static constexpr uint64_t k_min_frame_size =
    llvm::alignTo(k_stack_args_offset, 8);

// RegisterKind: EHFrame, DWARF, Generic, Process Plugin, LLDB

// clang-format off
#define DEFINE_GPR(name, alt, generic)                                         \
  {                                                                            \
    #name, alt, 4, 0, eEncodingUint, eFormatHex,                               \
        {dwarf_##name, dwarf_##name, generic, LLDB_INVALID_REGNUM,             \
         LLDB_INVALID_REGNUM},                                                 \
        nullptr, nullptr, nullptr,                                             \
  }

#define DEFINE_FPR(name)                                                       \
  {                                                                            \
    #name, nullptr, 4, 0, eEncodingIEEE754, eFormatFloat,                      \
        {dwarf_##name, dwarf_##name, LLDB_INVALID_REGNUM, LLDB_INVALID_REGNUM, \
         LLDB_INVALID_REGNUM},                                                 \
        nullptr, nullptr, nullptr,                                             \
  }

#define DEFINE_CTL(name, generic)                                              \
  {                                                                            \
    #name, nullptr, 4, 0, eEncodingUint, eFormatHex,                           \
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
    DEFINE_CTL(pc, LLDB_REGNUM_GENERIC_PC),
    DEFINE_CTL(npc, LLDB_INVALID_REGNUM),
    DEFINE_CTL(psr, LLDB_REGNUM_GENERIC_FLAGS),
    DEFINE_CTL(wim, LLDB_INVALID_REGNUM),
    DEFINE_CTL(tbr, LLDB_INVALID_REGNUM),
    DEFINE_CTL(y, LLDB_INVALID_REGNUM),
    DEFINE_FPR(f0),
    DEFINE_FPR(f1),
    DEFINE_FPR(f2),
    DEFINE_FPR(f3),
    DEFINE_FPR(f4),
    DEFINE_FPR(f5),
    DEFINE_FPR(f6),
    DEFINE_FPR(f7),
    DEFINE_FPR(f8),
    DEFINE_FPR(f9),
    DEFINE_FPR(f10),
    DEFINE_FPR(f11),
    DEFINE_FPR(f12),
    DEFINE_FPR(f13),
    DEFINE_FPR(f14),
    DEFINE_FPR(f15),
    DEFINE_FPR(f16),
    DEFINE_FPR(f17),
    DEFINE_FPR(f18),
    DEFINE_FPR(f19),
    DEFINE_FPR(f20),
    DEFINE_FPR(f21),
    DEFINE_FPR(f22),
    DEFINE_FPR(f23),
    DEFINE_FPR(f24),
    DEFINE_FPR(f25),
    DEFINE_FPR(f26),
    DEFINE_FPR(f27),
    DEFINE_FPR(f28),
    DEFINE_FPR(f29),
    DEFINE_FPR(f30),
    DEFINE_FPR(f31),
    DEFINE_CTL(fsr, LLDB_INVALID_REGNUM),
};

#undef DEFINE_GPR
#undef DEFINE_FPR
#undef DEFINE_CTL
// clang-format on

const RegisterInfo *ABISysV_sparc::GetRegisterInfoArray(uint32_t &count) {
  count = std::size(g_register_infos);
  return g_register_infos;
}

ABISP ABISysV_sparc::CreateInstance(ProcessSP process_sp,
                                    const ArchSpec &arch) {
  if (arch.GetTriple().getArch() == llvm::Triple::sparc)
    return ABISP(
        new ABISysV_sparc(std::move(process_sp), MakeMCRegisterInfo(arch)));
  return ABISP();
}

void ABISysV_sparc::Initialize() {
  PluginManager::RegisterPlugin(
      GetPluginNameStatic(), "System V ABI for sparc targets", CreateInstance);
}

void ABISysV_sparc::Terminate() {
  PluginManager::UnregisterPlugin(CreateInstance);
}

bool ABISysV_sparc::PrepareTrivialCall(Thread &thread, addr_t sp,
                                       addr_t func_addr, addr_t return_addr,
                                       llvm::ArrayRef<addr_t> args) const {
  return PrepareCall(thread, sp, func_addr, return_addr, args, k_min_frame_size,
                     k_stack_args_offset, 8);
}

// Read the 32-bit integer register named \a name.
static bool ReadWordRegister(RegisterContext &reg_ctx, llvm::StringRef name,
                             uint32_t &value) {
  const RegisterInfo *reg_info = reg_ctx.GetRegisterInfoByName(name);
  if (!reg_info)
    return false;
  RegisterValue reg_value;
  if (!reg_ctx.ReadRegister(reg_info, reg_value))
    return false;
  bool success = false;
  value = static_cast<uint32_t>(reg_value.GetAsUInt64(0, &success));
  return success;
}

bool ABISysV_sparc::GetArgumentValues(Thread &thread, ValueList &values) const {
  RegisterContext *reg_ctx = thread.GetRegisterContext().get();
  ProcessSP process_sp = thread.GetProcess();
  if (!reg_ctx || !process_sp)
    return false;

  const addr_t sp = reg_ctx->GetSP(0);
  if (!sp)
    return false;

  // The arguments are passed in 4-byte words, in %o0-%o5 and then in the
  // stack slots after the six that are reserved for %o0-%o5.
  auto read_word = [&](size_t word, uint32_t &value) {
    if (word < 6)
      return ReadWordRegister(*reg_ctx, "o" + std::to_string(word), value);
    Status error;
    value = process_sp->ReadUnsignedIntegerFromMemory(
        sp + k_arg_slots_offset + word * 4, 4, 0, error);
    return error.Success();
  };

  size_t word = 0;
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

    // A 64-bit integer takes two words, with the most significant first.
    uint64_t raw_value = 0;
    for (size_t j = 0; j < (*byte_size + 3) / 4; ++j) {
      uint32_t word_value = 0;
      if (!read_word(word++, word_value))
        return false;
      raw_value = (raw_value << 32) | word_value;
    }

    Scalar &scalar = value->GetScalar();
    scalar = raw_value;
    scalar.TruncOrExtendTo(*byte_size * 8, is_signed);
  }
  return true;
}

// Read the floating-point value of \a size bytes that starts in %f0.
static bool ReadFloatRegisters(RegisterContext &reg_ctx, uint8_t *buf,
                               uint64_t size) {
  for (uint64_t i = 0; i < size / 4; ++i) {
    const std::string name = "f" + std::to_string(i);
    if (!ABISparc::ReadRegisterBytes(reg_ctx, name, buf + i * 4, 4))
      return false;
  }
  return true;
}

ValueObjectSP
ABISysV_sparc::GetReturnValueObjectImpl(Thread &thread,
                                        CompilerType &type) const {
  if (!type)
    return ValueObjectSP();

  RegisterContextSP reg_ctx_sp = thread.GetRegisterContext();
  ProcessSP process_sp = thread.GetProcess();
  if (!reg_ctx_sp || !process_sp)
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

  if ((type_flags & eTypeIsFloat) &&
      (*byte_size <= 8 ||
       ((type_flags & eTypeIsComplex) && *byte_size <= 16))) {
    // A float is returned in %f0, a double in %f0-%f1, and the parts of a
    // complex value in consecutive registers from %f0. A long double is
    // returned in memory, like an aggregate.
    if (*byte_size % 4 != 0 || !ReadFloatRegisters(reg_ctx, buf, *byte_size))
      return ValueObjectSP();
  } else if ((type_flags & (eTypeIsInteger | eTypeIsEnumeration |
                            eTypeIsPointer | eTypeIsReference)) &&
             !(type_flags & eTypeIsFloat)) {
    // An integer is returned in %o0. A 64-bit integer is returned in %o0 and
    // %o1, with the most significant word in %o0.
    uint32_t o0 = 0;
    if (!ReadWordRegister(reg_ctx, "o0", o0))
      return ValueObjectSP();
    if (*byte_size <= 4) {
      uint8_t word[4];
      llvm::support::endian::write32be(word, o0);
      std::memcpy(buf, word + 4 - *byte_size, *byte_size);
    } else if (*byte_size == 8) {
      uint32_t o1 = 0;
      if (!ReadWordRegister(reg_ctx, "o1", o1))
        return ValueObjectSP();
      llvm::support::endian::write32be(buf, o0);
      llvm::support::endian::write32be(buf + 4, o1);
    } else {
      return ValueObjectSP();
    }
  } else if (type_flags & (eTypeIsStructUnion | eTypeIsClass | eTypeIsFloat)) {
    // An aggregate or a long double is returned in memory. The caller stores
    // its address in the stack frame, after the register save area.
    const addr_t sp = reg_ctx.GetSP(0);
    if (!sp)
      return ValueObjectSP();
    llvm::Expected<addr_t> addr =
        process_sp->ReadPointerFromMemory(sp + k_aggregate_return_offset);
    if (!addr) {
      llvm::consumeError(addr.takeError());
      return ValueObjectSP();
    }
    return ValueObjectMemory::Create(&thread, "", Address(*addr), type);
  } else {
    return ValueObjectSP();
  }

  DataExtractor data(data_sp, eByteOrderBig, 4);
  return ValueObjectConstResult::Create(&thread, type, "", data);
}

Status ABISysV_sparc::SetReturnValueObject(StackFrameSP &frame_sp,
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

  uint8_t buf[8] = {};
  const uint32_t type_flags = type.GetTypeInfo();
  if ((type_flags & eTypeIsFloat) && !(type_flags & eTypeIsComplex)) {
    // A float is returned in %f0 and a double in %f0-%f1.
    if (num_bytes != 4 && num_bytes != 8)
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
    // An integer is returned in %o0, and a 64-bit integer in %o0 and %o1.
    if (num_bytes == 0 || num_bytes > 8)
      return Status::FromErrorString(
          "Returning integer values longer than 64 bits is not supported.");
    lldb::offset_t offset = 0;
    uint64_t raw_value = data.GetMaxU64(&offset, num_bytes);
    if ((type_flags & eTypeIsSigned) && num_bytes < 8)
      raw_value = llvm::SignExtend64(raw_value, num_bytes * 8);
    llvm::support::endian::write64be(buf, raw_value);
    if (num_bytes <= 4)
      return WriteReturnRegister(frame_sp, "o0", buf + 4, 4);
    Status error = WriteReturnRegister(frame_sp, "o0", buf, 4);
    if (error.Fail())
      return error;
    return WriteReturnRegister(frame_sp, "o1", buf + 4, 4);
  }

  return Status::FromErrorString(
      "Only setting simple integer and float return values is supported.");
}
