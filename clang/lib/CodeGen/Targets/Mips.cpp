//===- Mips.cpp -----------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "ABIInfoImpl.h"
#include "TargetInfo.h"

using namespace clang;
using namespace clang::CodeGen;

//===----------------------------------------------------------------------===//
// MIPS ABI Implementation.  This works for both little-endian and
// big-endian variants.
//===----------------------------------------------------------------------===//

namespace {
class MipsABIInfo : public ABIInfo {
  bool IsO32;
  // The 32-bit EABI (GCC's -mabi=eabi). This also sets IsO32, as the EABI
  // shares its type sizes, slot sizes and stack alignment.
  bool IsEABI;
  const unsigned MinABIStackAlignInBytes, StackAlignInBytes;
  void CoerceToIntArgs(uint64_t TySize,
                       SmallVectorImpl<llvm::Type *> &ArgList) const;
  llvm::Type *HandleAggregates(QualType Ty, uint64_t TySize,
                               bool ComplexFitsInFPRs) const;
  llvm::Type* returnAggregateInRegs(QualType RetTy, uint64_t Size) const;
  llvm::Type* getPaddingType(uint64_t Align, uint64_t Offset) const;

  /// Whether `_Complex` values with an integer element type are returned the
  /// way GCC returns them. Clang 23 and earlier returned the real and the
  /// imaginary part in two separate GPRs, later versions match GCC and pack
  /// them into one when possible.
  bool isComplexGnuABI() const {
    return !getContext().getLangOpts().isCompatibleWith(
        LangOptions::ClangABI::Ver23);
  }

  ABIArgInfo classifyComplexReturnType(QualType RetTy, uint64_t Size) const;

  QualType getEABIScalarModeType(QualType Ty) const;
  bool gccForcesBLKMode(QualType Ty) const;
  bool isEABIPassedByReference(QualType Ty) const;
  ABIArgInfo classifyArgumentTypeEABI(QualType Ty, bool IsNamedArg) const;
  ABIArgInfo classifyReturnTypeEABI(QualType RetTy) const;

public:
  MipsABIInfo(CodeGenTypes &CGT, bool _IsO32, bool _IsEABI)
      : ABIInfo(CGT), IsO32(_IsO32 || _IsEABI), IsEABI(_IsEABI),
        MinABIStackAlignInBytes(IsO32 ? 4 : 8),
        StackAlignInBytes(IsO32 ? 8 : 16) {}

  ABIArgInfo classifyReturnType(QualType RetTy) const;
  ABIArgInfo classifyArgumentType(QualType RetTy, uint64_t &Offset,
                                  bool IsNamedArg) const;
  void computeInfo(CGFunctionInfo &FI) const override;
  RValue EmitVAArg(CodeGenFunction &CGF, Address VAListAddr, QualType Ty,
                   AggValueSlot Slot) const override;
  ABIArgInfo extendType(QualType Ty, llvm::Type *Padding = nullptr) const;
};

class MIPSTargetCodeGenInfo : public TargetCodeGenInfo {
  unsigned SizeOfUnwindException;
public:
  MIPSTargetCodeGenInfo(CodeGenTypes &CGT, bool IsO32, bool IsEABI = false)
      : TargetCodeGenInfo(std::make_unique<MipsABIInfo>(CGT, IsO32, IsEABI)),
        SizeOfUnwindException(IsO32 ? 24 : 32) {}

  int getDwarfEHStackPointer(CodeGen::CodeGenModule &CGM) const override {
    return 29;
  }

  void setTargetAttributes(const Decl *D, llvm::GlobalValue *GV,
                           CodeGen::CodeGenModule &CGM) const override {
    const FunctionDecl *FD = dyn_cast_or_null<FunctionDecl>(D);
    if (!FD) return;
    llvm::Function *Fn = cast<llvm::Function>(GV);

    if (FD->hasAttr<MipsLongCallAttr>())
      Fn->addFnAttr("long-call");
    else if (FD->hasAttr<MipsShortCallAttr>())
      Fn->addFnAttr("short-call");

    // Other attributes do not have a meaning for declarations.
    if (GV->isDeclaration())
      return;

    if (FD->hasAttr<Mips16Attr>()) {
      Fn->addFnAttr("mips16");
    }
    else if (FD->hasAttr<NoMips16Attr>()) {
      Fn->addFnAttr("nomips16");
    }

    if (FD->hasAttr<MicroMipsAttr>())
      Fn->addFnAttr("micromips");
    else if (FD->hasAttr<NoMicroMipsAttr>())
      Fn->addFnAttr("nomicromips");

    const MipsInterruptAttr *Attr = FD->getAttr<MipsInterruptAttr>();
    if (!Attr)
      return;

    const char *Kind;
    switch (Attr->getInterrupt()) {
    case MipsInterruptAttr::eic:     Kind = "eic"; break;
    case MipsInterruptAttr::sw0:     Kind = "sw0"; break;
    case MipsInterruptAttr::sw1:     Kind = "sw1"; break;
    case MipsInterruptAttr::hw0:     Kind = "hw0"; break;
    case MipsInterruptAttr::hw1:     Kind = "hw1"; break;
    case MipsInterruptAttr::hw2:     Kind = "hw2"; break;
    case MipsInterruptAttr::hw3:     Kind = "hw3"; break;
    case MipsInterruptAttr::hw4:     Kind = "hw4"; break;
    case MipsInterruptAttr::hw5:     Kind = "hw5"; break;
    }

    Fn->addFnAttr("interrupt", Kind);

  }

  bool initDwarfEHRegSizeTable(CodeGen::CodeGenFunction &CGF,
                               llvm::Value *Address) const override;

  unsigned getSizeOfUnwindException() const override {
    return SizeOfUnwindException;
  }
};

class WindowsMIPSTargetCodeGenInfo : public MIPSTargetCodeGenInfo {
public:
  WindowsMIPSTargetCodeGenInfo(CodeGenTypes &CGT, bool IsO32)
      : MIPSTargetCodeGenInfo(CGT, IsO32) {}

  void getDependentLibraryOption(llvm::StringRef Lib,
                                 llvm::SmallString<24> &Opt) const override {
    Opt = "/DEFAULTLIB:";
    Opt += qualifyWindowsLibrary(Lib);
  }

  void getDetectMismatchOption(llvm::StringRef Name, llvm::StringRef Value,
                               llvm::SmallString<32> &Opt) const override {
    Opt = "/FAILIFMISMATCH:\"" + Name.str() + "=" + Value.str() + "\"";
  }
};
}

void MipsABIInfo::CoerceToIntArgs(
    uint64_t TySize, SmallVectorImpl<llvm::Type *> &ArgList) const {
  llvm::IntegerType *IntTy =
    llvm::IntegerType::get(getVMContext(), MinABIStackAlignInBytes * 8);

  // Add (TySize / MinABIStackAlignInBytes) args of IntTy.
  for (unsigned N = TySize / (MinABIStackAlignInBytes * 8); N; --N)
    ArgList.push_back(IntTy);

  // If necessary, add one more integer type to ArgList.
  unsigned R = TySize % (MinABIStackAlignInBytes * 8);

  if (R)
    ArgList.push_back(llvm::IntegerType::get(getVMContext(), R));
}

// In N32/64, an aligned double precision floating point field is passed in
// a register.
llvm::Type *MipsABIInfo::HandleAggregates(QualType Ty, uint64_t TySize,
                                          bool ComplexFitsInFPRs) const {
  SmallVector<llvm::Type*, 8> ArgList, IntArgList;

  if (IsO32) {
    CoerceToIntArgs(TySize, ArgList);
    return llvm::StructType::get(getVMContext(), ArgList);
  }

  // A `_Complex` value that stays in FPRs is passed as its two parts.
  // When that does not fit, it is passed like an integer of the same size.
  if (Ty->isComplexType()) {
    if (ComplexFitsInFPRs)
      return CGT.ConvertType(Ty);

    CoerceToIntArgs(TySize, ArgList);
    return llvm::StructType::get(getVMContext(), ArgList);
  }

  const RecordType *RT = Ty->getAsCanonical<RecordType>();

  // Unions/vectors are passed in integer registers.
  if (!RT || !RT->isStructureOrClassType()) {
    CoerceToIntArgs(TySize, ArgList);
    return llvm::StructType::get(getVMContext(), ArgList);
  }

  const RecordDecl *RD = RT->getDecl()->getDefinitionOrSelf();
  const ASTRecordLayout &Layout = getContext().getASTRecordLayout(RD);
  assert(!(TySize % 8) && "Size of structure must be multiple of 8.");

  uint64_t LastOffset = 0;
  unsigned idx = 0;
  llvm::IntegerType *I64 = llvm::IntegerType::get(getVMContext(), 64);

  // Iterate over fields in the struct/class and check if there are any aligned
  // double fields.
  for (RecordDecl::field_iterator i = RD->field_begin(), e = RD->field_end();
       i != e; ++i, ++idx) {
    const QualType Ty = i->getType();
    const BuiltinType *BT = Ty->getAs<BuiltinType>();

    if (!BT || BT->getKind() != BuiltinType::Double)
      continue;

    uint64_t Offset = Layout.getFieldOffset(idx);
    if (Offset % 64) // Ignore doubles that are not aligned.
      continue;

    // Add ((Offset - LastOffset) / 64) args of type i64.
    for (unsigned j = (Offset - LastOffset) / 64; j > 0; --j)
      ArgList.push_back(I64);

    // Add double type.
    ArgList.push_back(llvm::Type::getDoubleTy(getVMContext()));
    LastOffset = Offset + 64;
  }

  CoerceToIntArgs(TySize - LastOffset, IntArgList);
  ArgList.append(IntArgList.begin(), IntArgList.end());

  return llvm::StructType::get(getVMContext(), ArgList);
}

llvm::Type *MipsABIInfo::getPaddingType(uint64_t OrigOffset,
                                        uint64_t Offset) const {
  if (OrigOffset + MinABIStackAlignInBytes > Offset)
    return nullptr;

  return llvm::IntegerType::get(getVMContext(), (Offset - OrigOffset) * 8);
}

// GCC's EABI decides how to pass and return a value from its machine mode
// rather than its type. For example, "struct { float f; }" has the same mode
// as float and is passed in the same way. The following helpers follow GCC's
// compute_record_mode() and mode_for_array().
//
// If Ty has the mode of a scalar, return the type of that scalar. A struct
// has the mode of a field that is as large as the struct itself, provided
// that the struct is at least as aligned as that mode. A one-element array
// has the mode of its element. Unions and other aggregates only get integer
// modes made up from their size, so return a null type for them.
QualType MipsABIInfo::getEABIScalarModeType(QualType Ty) const {
  ASTContext &Context = getContext();
  while (true) {
    if (const ConstantArrayType *AT = Context.getAsConstantArrayType(Ty)) {
      if (AT->getZExtSize() != 1)
        return QualType();
      Ty = AT->getElementType();
      continue;
    }

    const RecordType *RT = Ty->getAsCanonical<RecordType>();
    if (!RT)
      break;
    const RecordDecl *RD = RT->getDecl()->getDefinitionOrSelf();
    if (RD->isUnion() || RD->hasFlexibleArrayMember())
      return QualType();

    // Find the only field, or base, that is not empty.
    QualType Member;
    if (const auto *CXXRD = dyn_cast<CXXRecordDecl>(RD)) {
      for (const CXXBaseSpecifier &Base : CXXRD->bases()) {
        if (isEmptyRecord(Context, Base.getType(), true))
          continue;
        if (!Member.isNull())
          return QualType();
        Member = Base.getType();
      }
    }
    for (const FieldDecl *FD : RD->fields()) {
      if (isEmptyField(Context, FD, true))
        continue;
      // A bit-field never has the mode of a floating-point scalar.
      if (!Member.isNull() || FD->isBitField())
        return QualType();
      Member = FD->getType();
    }

    if (Member.isNull() ||
        Context.getTypeSize(Member) != Context.getTypeSize(Ty) ||
        Context.getTypeAlign(Ty) < Context.getTypeAlign(Member))
      return QualType();
    Ty = Member;
  }

  if (Ty->isAggregateType() && !Ty->isAnyComplexType())
    return QualType();
  return Ty;
}

// Return true if GCC gives Ty BLKmode in a way that also forces BLKmode on
// any aggregate that contains it. That is, when there is no integer mode of
// its size, or when one of its members forces BLKmode.
bool MipsABIInfo::gccForcesBLKMode(QualType Ty) const {
  ASTContext &Context = getContext();
  uint64_t Size = Context.getTypeSize(Ty);
  if (Size == 0 || !isAggregateTypeForABI(Ty))
    return false;
  if (Size != 8 && Size != 16 && Size != 32 && Size != 64)
    return true;

  const RecordType *RT = Ty->getAsCanonical<RecordType>();
  if (!RT)
    return false;
  const RecordDecl *RD = RT->getDecl()->getDefinitionOrSelf();
  if (const auto *CXXRD = dyn_cast<CXXRecordDecl>(RD))
    for (const CXXBaseSpecifier &Base : CXXRD->bases())
      if (gccForcesBLKMode(Base.getType()))
        return true;
  for (const FieldDecl *FD : RD->fields())
    if (!FD->isBitField() && gccForcesBLKMode(FD->getType()))
      return true;
  return false;
}

// The EABI passes values that are larger than a word by reference, unless
// they have the mode of a 64-bit integer or double.
bool MipsABIInfo::isEABIPassedByReference(QualType Ty) const {
  ASTContext &Context = getContext();
  uint64_t Size = Context.getTypeSize(Ty);
  if (Size <= 32)
    return false;
  if (Size != 64)
    return true;

  QualType ScalarTy = getEABIScalarModeType(Ty);
  if (!ScalarTy.isNull()) {
    // A vector of integers without hardware support has the integer mode of
    // its size. A vector of floats gets BLKmode instead.
    if (const auto *VT = ScalarTy->getAs<VectorType>())
      return !VT->getElementType()->isIntegerType();
    return ScalarTy->isAnyComplexType();
  }

  // Otherwise, the aggregate gets an integer mode of its size if it is
  // aligned enough for one. Complex values have complex modes.
  return Ty->isAnyComplexType() || Context.getTypeAlign(Ty) < 64 ||
         gccForcesBLKMode(Ty);
}

ABIArgInfo MipsABIInfo::classifyArgumentTypeEABI(QualType Ty,
                                                 bool IsNamedArg) const {
  ASTContext &Context = getContext();
  Ty = useFirstFieldIfTransparentUnion(Ty);
  uint64_t TySize = Context.getTypeSize(Ty);

  if (isAggregateTypeForABI(Ty) || Ty->isVectorType() ||
      Ty->isAnyComplexType()) {
    // Empty aggregates are not passed.
    if (TySize == 0)
      return ABIArgInfo::getIgnore();

    if (CGCXXABI::RecordArgABI RAA = getRecordArgABI(Ty, getCXXABI()))
      return getNaturalAlignIndirect(Ty, getDataLayout().getAllocaAddrSpace(),
                                     RAA == CGCXXABI::RAA_DirectInMemory);

    // Values larger than a word are passed by reference. The callee makes a
    // copy for a named argument, and the caller does for a variable one.
    if (isEABIPassedByReference(Ty)) {
      unsigned AddrSpace = getDataLayout().getAllocaAddrSpace();
      if (IsNamedArg)
        return ABIArgInfo::getIndirectAliased(Context.getTypeAlignInChars(Ty),
                                              AddrSpace);
      return getNaturalAlignIndirect(Ty, AddrSpace, /*ByVal=*/false);
    }

    // A value with the mode of a float is passed like a float.
    QualType ScalarTy = getEABIScalarModeType(Ty);
    if (!ScalarTy.isNull() &&
        ScalarTy->isSpecificBuiltinType(BuiltinType::Float))
      return ABIArgInfo::getDirect(CGT.ConvertType(ScalarTy));

    // Anything else is passed like an integer of the same size, in GPRs.
    return ABIArgInfo::getDirect(
        llvm::IntegerType::get(getVMContext(), TySize));
  }

  // Treat an enum type as its underlying type.
  if (const auto *ED = Ty->getAsEnumDecl())
    Ty = ED->getIntegerType();

  // Make sure we pass indirectly things that are too large.
  if (const auto *EIT = Ty->getAs<BitIntType>())
    if (EIT->getNumBits() > 64)
      return getNaturalAlignIndirect(Ty, getDataLayout().getAllocaAddrSpace());

  // All integral types are promoted to the GPR width.
  if (Ty->isIntegralOrEnumerationType())
    return extendType(Ty);

  return ABIArgInfo::getDirect();
}

ABIArgInfo MipsABIInfo::classifyArgumentType(QualType Ty, uint64_t &Offset,
                                             bool IsNamedArg) const {
  if (IsEABI)
    return classifyArgumentTypeEABI(Ty, IsNamedArg);

  Ty = useFirstFieldIfTransparentUnion(Ty);

  uint64_t OrigOffset = Offset;
  uint64_t TySize = getContext().getTypeSize(Ty);
  uint64_t Align = getContext().getTypeAlign(Ty) / 8;

  Align = std::clamp(Align, (uint64_t)MinABIStackAlignInBytes,
                     (uint64_t)StackAlignInBytes);
  unsigned CurrOffset = llvm::alignTo(Offset, Align);
  Offset = CurrOffset + llvm::alignTo(TySize, Align * 8) / 8;

  // Only pass _Complex float and _Complex double in FPRs when there are 2 free
  // slots, and it's not a variadic argument otherwise use GPRs (or the stack).
  //
  // _Complex long double never uses GPRs. Its parts are an FPR pair each,
  // so passing them as they are puts each part in a pair and spills to
  // the stack the parts that don't fit.
  bool ComplexFitsInFPRs = IsNamedArg;
  if (!IsO32 && IsNamedArg && Ty->isComplexType() && isComplexGnuABI() &&
      TySize < 256) {
    unsigned NumArgSlots = 8;
    uint64_t SlotsUsed = CurrOffset / MinABIStackAlignInBytes;
    if (SlotsUsed + 2 <= NumArgSlots)
      // Claim 2 slots. Only a `_Complex float` needs this,
      // a `_Complex double` is already two slots.
      Offset = CurrOffset + 2 * MinABIStackAlignInBytes;
    else
      // Pass like an integer of the same size, packing both parts into GPRs
      // (or the stack).
      ComplexFitsInFPRs = false;
  }

  if (isAggregateTypeForABI(Ty) || Ty->isVectorType()) {
    // Ignore empty aggregates, but do insert padding for over-aligned
    // zero-sized types.
    if (TySize == 0) {
      if (llvm::Type *Padding = getPaddingType(OrigOffset, CurrOffset))
        return ABIArgInfo::getExpandWithPadding(/*PaddingInReg=*/false,
                                                Padding);
      return ABIArgInfo::getIgnore();
    }

    if (CGCXXABI::RecordArgABI RAA = getRecordArgABI(Ty, getCXXABI())) {
      Offset = OrigOffset + MinABIStackAlignInBytes;
      return getNaturalAlignIndirect(Ty, getDataLayout().getAllocaAddrSpace(),
                                     RAA == CGCXXABI::RAA_DirectInMemory);
    }

    // If we have reached here, aggregates are passed directly by coercing to
    // another structure type. Padding is inserted if the offset of the
    // aggregate is unaligned.
    ABIArgInfo ArgInfo =
        ABIArgInfo::getDirect(HandleAggregates(Ty, TySize, ComplexFitsInFPRs),
                              0, getPaddingType(OrigOffset, CurrOffset));
    ArgInfo.setInReg(true);
    return ArgInfo;
  }

  // Treat an enum type as its underlying type.
  if (const auto *ED = Ty->getAsEnumDecl())
    Ty = ED->getIntegerType();

  // Make sure we pass indirectly things that are too large.
  if (const auto *EIT = Ty->getAs<BitIntType>())
    if (EIT->getNumBits() > 128 ||
        (EIT->getNumBits() > 64 &&
         !getContext().getTargetInfo().hasInt128Type()))
      return getNaturalAlignIndirect(Ty, getDataLayout().getAllocaAddrSpace());

  // Scalars never get explicit padding on O32: CC_MipsO32 already does the
  // alignment itself based on the argument's original alignment.
  //
  // For __int128 and other types that are 16-byte aligned this padding ensures
  // that the value starts in an even-numbered register or stack slot.
  llvm::Type *Padding =
      IsO32 ? nullptr : getPaddingType(OrigOffset, CurrOffset);

  // All integral types are promoted to the GPR width.
  if (Ty->isIntegralOrEnumerationType())
    return extendType(Ty, Padding);

  return ABIArgInfo::getDirect(nullptr, 0, Padding);
}

llvm::Type*
MipsABIInfo::returnAggregateInRegs(QualType RetTy, uint64_t Size) const {
  const RecordType *RT = RetTy->getAsCanonical<RecordType>();
  SmallVector<llvm::Type*, 8> RTList;

  if (RT && RT->isStructureOrClassType()) {
    const RecordDecl *RD = RT->getDecl()->getDefinitionOrSelf();
    const ASTRecordLayout &Layout = getContext().getASTRecordLayout(RD);
    unsigned FieldCnt = Layout.getFieldCount();

    // N32/64 returns struct/classes in floating point registers if the
    // following conditions are met:
    // 1. The size of the struct/class is no larger than 128-bit.
    // 2. The struct/class has one or two fields all of which are floating
    //    point types.
    // 3. The offset of the first field is zero (this follows what gcc does).
    //
    // Any other composite results are returned in integer registers.
    //
    if (FieldCnt && (FieldCnt <= 2) && !Layout.getFieldOffset(0)) {
      RecordDecl::field_iterator b = RD->field_begin(), e = RD->field_end();
      for (; b != e; ++b) {
        const BuiltinType *BT = b->getType()->getAs<BuiltinType>();

        if (!BT || !BT->isFloatingPoint())
          break;

        RTList.push_back(CGT.ConvertType(b->getType()));
      }

      if (b == e)
        return llvm::StructType::get(getVMContext(), RTList,
                                     RD->hasAttr<PackedAttr>());

      RTList.clear();
    }
  }

  CoerceToIntArgs(Size, RTList);
  return llvm::StructType::get(getVMContext(), RTList);
}

ABIArgInfo MipsABIInfo::classifyComplexReturnType(QualType RetTy,
                                                  uint64_t Size) const {
  // A `_Complex` value with a floating-point element type is returned in FPRs,
  // `_Complex long long` is returned in 2 GPRs. For older ABI versions all
  // `_Complex {integer}` types are returned in 2 GPRs.
  uint64_t RegisterWidth = MinABIStackAlignInBytes * 8;
  if (!isComplexGnuABI() || RetTy->isFloatingType() || Size > RegisterWidth)
    return ABIArgInfo::getDirect();

  // Match GCC for `_Complex int`, `_Complex short` and `_Complex char` by
  // packing the real and imaginary field into one GPR.
  return ABIArgInfo::getDirect(llvm::IntegerType::get(getVMContext(), Size));
}

// The EABI returns values of up to two words in registers. As for
// arguments, the register class depends on the mode of the value, so a value
// with the mode of a float, or of a complex float, is returned in $f0 (and
// $f1).
ABIArgInfo MipsABIInfo::classifyReturnTypeEABI(QualType RetTy) const {
  uint64_t Size = getContext().getTypeSize(RetTy);

  if (RetTy->isVoidType())
    return ABIArgInfo::getIgnore();

  if (isAggregateTypeForABI(RetTy) || RetTy->isVectorType() ||
      RetTy->isAnyComplexType()) {
    if (Size == 0)
      return ABIArgInfo::getIgnore();
    if (Size > 64)
      return getNaturalAlignIndirect(RetTy,
                                     getDataLayout().getAllocaAddrSpace());

    QualType ScalarTy = getEABIScalarModeType(RetTy);
    if (!ScalarTy.isNull()) {
      if (ScalarTy->isSpecificBuiltinType(BuiltinType::Float))
        return ABIArgInfo::getDirect(CGT.ConvertType(ScalarTy));
      if (const auto *CT = ScalarTy->getAs<ComplexType>()) {
        if (CT->getElementType()->isSpecificBuiltinType(BuiltinType::Float))
          return ABIArgInfo::getDirect(CGT.ConvertType(ScalarTy));
        if (RetTy->isAnyComplexType())
          return classifyComplexReturnType(RetTy, Size);
      }
    }

    // Anything else is returned like an integer of the same size, in GPRs.
    return ABIArgInfo::getDirect(llvm::IntegerType::get(getVMContext(), Size));
  }

  // Treat an enum type as its underlying type.
  if (const auto *ED = RetTy->getAsEnumDecl())
    RetTy = ED->getIntegerType();

  // Make sure we pass indirectly things that are too large.
  if (const auto *EIT = RetTy->getAs<BitIntType>())
    if (EIT->getNumBits() > 64)
      return getNaturalAlignIndirect(RetTy,
                                     getDataLayout().getAllocaAddrSpace());

  if (isPromotableIntegerTypeForABI(RetTy))
    return ABIArgInfo::getExtend(RetTy);

  return ABIArgInfo::getDirect();
}

ABIArgInfo MipsABIInfo::classifyReturnType(QualType RetTy) const {
  if (IsEABI)
    return classifyReturnTypeEABI(RetTy);

  uint64_t Size = getContext().getTypeSize(RetTy);

  if (RetTy->isVoidType())
    return ABIArgInfo::getIgnore();

  // O32 doesn't treat zero-sized structs differently from other structs.
  // However, N32/N64 ignores zero sized return values.
  if (!IsO32 && Size == 0)
    return ABIArgInfo::getIgnore();

  if (isAggregateTypeForABI(RetTy) || RetTy->isVectorType()) {
    if (Size <= 128) {
      if (RetTy->isAnyComplexType())
        return classifyComplexReturnType(RetTy, Size);

      // O32 returns integer vectors in registers and N32/N64 returns all small
      // aggregates in registers.
      if (!IsO32 ||
          (RetTy->isVectorType() && !RetTy->hasFloatingRepresentation())) {
        ABIArgInfo ArgInfo =
            ABIArgInfo::getDirect(returnAggregateInRegs(RetTy, Size));
        ArgInfo.setInReg(true);
        return ArgInfo;
      }
    }

    return getNaturalAlignIndirect(RetTy, getDataLayout().getAllocaAddrSpace());
  }

  // Treat an enum type as its underlying type.
  if (const auto *ED = RetTy->getAsEnumDecl())
    RetTy = ED->getIntegerType();

  // Make sure we pass indirectly things that are too large.
  if (const auto *EIT = RetTy->getAs<BitIntType>())
    if (EIT->getNumBits() > 128 ||
        (EIT->getNumBits() > 64 &&
         !getContext().getTargetInfo().hasInt128Type()))
      return getNaturalAlignIndirect(RetTy,
                                     getDataLayout().getAllocaAddrSpace());

  if (isPromotableIntegerTypeForABI(RetTy))
    return ABIArgInfo::getExtend(RetTy);

  if ((RetTy->isUnsignedIntegerOrEnumerationType() ||
      RetTy->isSignedIntegerOrEnumerationType()) && Size == 32 && !IsO32)
    return ABIArgInfo::getSignExtend(RetTy);

  return ABIArgInfo::getDirect();
}

void MipsABIInfo::computeInfo(CGFunctionInfo &FI) const {
  ABIArgInfo &RetInfo = FI.getReturnInfo();
  if (!getCXXABI().classifyReturnType(FI))
    RetInfo = classifyReturnType(FI.getReturnType());

  // Check if a pointer to an aggregate is passed as a hidden argument.
  uint64_t Offset = RetInfo.isIndirect() ? MinABIStackAlignInBytes : 0;

  // Zero-sized arguments are not passed, but do end the run of floats.
  bool SawZeroSizedArg = false;

  for (auto [ArgNo, I] : llvm::enumerate(FI.arguments())) {
    bool IsNamedArg = ArgNo < FI.getNumRequiredArgs();
    I.info = classifyArgumentType(I.type, Offset, IsNamedArg);

    // N32 and N64 always pass floating points in float registers, and so does
    // the EABI.
    if (!IsO32 || IsEABI)
      continue;

    if (getContext().getTypeSize(I.type) == 0)
      SawZeroSizedArg = true;
    else if (SawZeroSizedArg && I.type->isRealFloatingType()) {
      // A zero-sized type ends the leading run of float arguments that is
      // passed in FPRs. Any subsequent floats must be passed via GPRs. Cast the
      // float to an integer now because we drop the zero-sized argument here
      // and later stages have no way of inferring that it was there.
      I.info = ABIArgInfo::getDirect(llvm::IntegerType::get(
          getVMContext(), getContext().getTypeSize(I.type)));
    }
  }
}

RValue MipsABIInfo::EmitVAArg(CodeGenFunction &CGF, Address VAListAddr,
                              QualType OrigTy, AggValueSlot Slot) const {
  QualType Ty = OrigTy;

  // Integer arguments are promoted to 32-bit on O32 and 64-bit on N32/N64.
  // Pointers are also promoted in the same way but this only matters for N32.
  unsigned SlotSizeInBits = IsO32 ? 32 : 64;
  unsigned PtrWidth = getTarget().getPointerWidth(LangAS::Default);
  bool DidPromote = false;
  if ((Ty->isIntegerType() &&
          getContext().getIntWidth(Ty) < SlotSizeInBits) ||
      (Ty->isPointerType() && PtrWidth < SlotSizeInBits)) {
    DidPromote = true;
    Ty = getContext().getIntTypeForBitwidth(SlotSizeInBits,
                                            Ty->isSignedIntegerType());
  }

  auto TyInfo = getContext().getTypeInfoInChars(Ty);

  // The alignment of things in the argument area is never larger than
  // StackAlignInBytes.
  TyInfo.Align =
    std::min(TyInfo.Align, CharUnits::fromQuantity(StackAlignInBytes));

  // MinABIStackAlignInBytes is the size of argument slots on the stack.
  CharUnits ArgSlotSize = CharUnits::fromQuantity(MinABIStackAlignInBytes);

  // The EABI passes large values by reference, and pads every value smaller
  // than a slot downward, which right-adjusts it on big-endian targets.
  bool IsIndirect = false;
  bool ForceRightAdjust = false;
  if (IsEABI) {
    IsIndirect =
        classifyArgumentTypeEABI(OrigTy, /*IsNamedArg=*/false).isIndirect();
    ForceRightAdjust = true;
  } else if (Ty->isVectorType() && TyInfo.Width < ArgSlotSize) {
    // Vectors are passed like aggregates, so on big-endian targets a vector
    // smaller than a slot is at the start of its slot rather than the end.
    // Treat it as filling the slot so it is not right-adjusted.
    TyInfo.Width = ArgSlotSize;
  }

  RValue Res =
      emitVoidPtrVAArg(CGF, VAListAddr, Ty, IsIndirect, TyInfo, ArgSlotSize,
                       /*AllowHigherAlign=*/true, Slot, ForceRightAdjust);

  // If there was a promotion, "unpromote".
  // TODO: can we just use a pointer into a subset of the original slot?
  if (DidPromote) {
    llvm::Type *ValTy = CGF.ConvertType(OrigTy);
    llvm::Value *Promoted = Res.getScalarVal();

    // Truncate down to the right width.
    llvm::Type *IntTy = (OrigTy->isIntegerType() ? ValTy : CGF.IntPtrTy);
    llvm::Value *V = CGF.Builder.CreateTrunc(Promoted, IntTy);
    if (OrigTy->isPointerType())
      V = CGF.Builder.CreateIntToPtr(V, ValTy);

    return RValue::get(V);
  }

  return Res;
}

ABIArgInfo MipsABIInfo::extendType(QualType Ty, llvm::Type *Padding) const {
  int TySize = getContext().getTypeSize(Ty);

  // MIPS64 ABI requires unsigned 32 bit integers to be sign extended.
  if (Ty->isUnsignedIntegerOrEnumerationType() && TySize == 32)
    return ABIArgInfo::getSignExtend(Ty, /*T=*/nullptr, Padding);

  return ABIArgInfo::getExtend(Ty, /*T=*/nullptr, Padding);
}

bool
MIPSTargetCodeGenInfo::initDwarfEHRegSizeTable(CodeGen::CodeGenFunction &CGF,
                                               llvm::Value *Address) const {
  // This information comes from gcc's implementation, which seems to
  // as canonical as it gets.

  // Everything on MIPS is 4 bytes.  Double-precision FP registers
  // are aliased to pairs of single-precision FP registers.
  llvm::Value *Four8 = llvm::ConstantInt::get(CGF.Int8Ty, 4);

  // 0-31 are the general purpose registers, $0 - $31.
  // 32-63 are the floating-point registers, $f0 - $f31.
  // 64 and 65 are the multiply/divide registers, $hi and $lo.
  // 66 is the (notional, I think) register for signal-handler return.
  AssignToArrayRange(CGF.Builder, Address, Four8, 0, 65);

  // 67-74 are the floating-point status registers, $fcc0 - $fcc7.
  // They are one bit wide and ignored here.

  // 80-111 are the coprocessor 0 registers, $c0r0 - $c0r31.
  // (coprocessor 1 is the FP unit)
  // 112-143 are the coprocessor 2 registers, $c2r0 - $c2r31.
  // 144-175 are the coprocessor 3 registers, $c3r0 - $c3r31.
  // 176-181 are the DSP accumulator registers.
  AssignToArrayRange(CGF.Builder, Address, Four8, 80, 181);
  return false;
}

std::unique_ptr<TargetCodeGenInfo>
CodeGen::createMIPSTargetCodeGenInfo(CodeGenModule &CGM, bool IsOS32) {
  bool IsEABI = CGM.getTarget().getABI() == "eabi";
  return std::make_unique<MIPSTargetCodeGenInfo>(CGM.getTypes(), IsOS32,
                                                 IsEABI);
}

std::unique_ptr<TargetCodeGenInfo>
CodeGen::createWindowsMIPSTargetCodeGenInfo(CodeGenModule &CGM, bool IsOS32) {
  return std::make_unique<WindowsMIPSTargetCodeGenInfo>(CGM.getTypes(), IsOS32);
}
