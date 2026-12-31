//===-- SparcTargetTransformInfo.cpp - SPARC specific TTI -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "SparcTargetTransformInfo.h"
#include <tuple>

using namespace llvm;

#define DEBUG_TYPE "sparctti"

bool SparcTTIImpl::isLSRCostLess(const TTI::LSRCost &C1,
                                 const TTI::LSRCost &C2) const {
  // Instruction count first. A base add needs a temporary register.
  unsigned C1NumRegs = C1.NumRegs + (C1.NumBaseAdds != 0);
  unsigned C2NumRegs = C2.NumRegs + (C2.NumBaseAdds != 0);
  return std::tie(C1.Insns, C1NumRegs, C1.AddRecCost, C1.NumIVMuls,
                  C1.NumBaseAdds, C1.ScaleCost, C1.ImmCost, C1.SetupCost) <
         std::tie(C2.Insns, C2NumRegs, C2.AddRecCost, C2.NumIVMuls,
                  C2.NumBaseAdds, C2.ScaleCost, C2.ImmCost, C2.SetupCost);
}

unsigned SparcTTIImpl::getRegisterClassForType(bool Vector, Type *Ty) const {
  if (Vector)
    return VRRC;
  if (Ty &&
      (Ty->getScalarType()->isFloatTy() || Ty->getScalarType()->isDoubleTy()))
    return FPRRC;
  if (Ty && (Ty->getScalarType()->isFP128Ty()))
    return FP128RRC;
  return GPRRC;
}

unsigned SparcTTIImpl::getNumberOfRegisters(unsigned ClassID) const {
  switch (ClassID) {
  case GPRRC:
    // %g0, %g6, %g7, %o6, %i6, and %i7 are used for special purposes so we
    // discount them here.
    return 26;
  case FPRRC:
    return 32;
  case FP128RRC:
    return 16;
  case VRRC:
    // With VIS the vectors are in the double floating-point registers.
    return TLI->hasVISVectors() ? 32 : 0;
  }

  llvm_unreachable("Unsupported register class");
}

TypeSize
SparcTTIImpl::getRegisterBitWidth(TargetTransformInfo::RegisterKind K) const {
  switch (K) {
  case TargetTransformInfo::RGK_Scalar:
    // TODO When targeting V8+ ABI, G and O registers are 64-bit.
    return TypeSize::getFixed(ST->is64Bit() ? 64 : 32);
  case TargetTransformInfo::RGK_FixedWidthVector:
    return TypeSize::getFixed(TLI->hasVISVectors() ? 64 : 0);
  case TargetTransformInfo::RGK_ScalableVector:
    return TypeSize::getScalable(0);
  }

  llvm_unreachable("Unsupported register kind");
}

bool SparcTTIImpl::isVISVectorType(MVT VT) const {
  return VT.isVector() && TLI->isFPRegType(VT);
}

// With VIS3 an element moves through an integer register, else through the
// stack.
InstructionCost SparcTTIImpl::getVectorInstrCost(
    unsigned Opcode, Type *Val, TTI::TargetCostKind CostKind, unsigned Index,
    const Value *Op0, const Value *Op1, TTI::VectorInstrContext VIC) const {
  std::pair<InstructionCost, MVT> LT = getTypeLegalizationCost(Val);
  if (CostKind != TTI::TCK_RecipThroughput || !isVISVectorType(LT.second) ||
      (Opcode != Instruction::ExtractElement &&
       Opcode != Instruction::InsertElement))
    return BaseT::getVectorInstrCost(Opcode, Val, CostKind, Index, Op0, Op1,
                                     VIC);
  bool InIntReg =
      ST->isVIS3() && Index != -1U &&
      TLI->isTypeLegal(MVT::getIntegerVT(LT.second.getSizeInBits()));
  if (Opcode == Instruction::ExtractElement)
    return InIntReg ? 2 : 4;
  return InIntReg ? 4 : 5;
}

// Any other vector access that is not aligned to its size is split into
// accesses of the alignment, each with a shift and, for a load, an or, in an
// integer register. The vector moves to or from it with VIS3, else through
// the stack.
InstructionCost SparcTTIImpl::getMemoryOpCost(
    unsigned Opcode, Type *Src, Align Alignment, unsigned AddressSpace,
    TTI::TargetCostKind CostKind, TTI::OperandValueInfo OpInfo,
    const Instruction *I) const {
  std::pair<InstructionCost, MVT> LT = getTypeLegalizationCost(Src);
  if (CostKind == TTI::TCK_RecipThroughput && isVISVectorType(LT.second)) {
    uint64_t Size = LT.second.getStoreSize();
    // On 64-bit, an 8-byte access is ldmfd or stmfd with OSA 2017, each about
    // two cycles slower than ldd or std on a SPARC M8. Else a load is two
    // alignaddr, two ldd and faligndata, and a store faligndata, the masks
    // and two partial stores, which are slow on a SPARC T5.
    if (Alignment.value() < Size && Size == 8 && ST->is64Bit()) {
      if (ST->isOSA2017())
        return LT.first * 6;
      return LT.first * (Opcode == Instruction::Load ? 8 : 20);
    }
    if (Alignment.value() < Size) {
      uint64_t Parts = Size / Alignment.value();
      unsigned Move = ST->isVIS3() ? 1 : 3;
      return LT.first *
             ((Opcode == Instruction::Load ? 3 : 2) * Parts + Move);
    }
  }
  return BaseT::getMemoryOpCost(Opcode, Src, Alignment, AddressSpace, CostKind,
                                OpInfo, I);
}

// With VIS2 a shuffle is bmask and bshuffle and the mask. With VIS a rotation
// is faligndata, else a shuffle goes through the stack.
InstructionCost SparcTTIImpl::getShuffleCost(
    TTI::ShuffleKind Kind, VectorType *DstTy, VectorType *SrcTy,
    TTI::TargetCostKind CostKind, ArrayRef<int> Mask, int Index,
    VectorType *SubTp, ArrayRef<const Value *> Args, const Instruction *CtxI,
    TTI::VectorInstrContext VIC) const {
  std::pair<InstructionCost, MVT> LT = getTypeLegalizationCost(SrcTy);
  if (CostKind != TTI::TCK_RecipThroughput || !isVISVectorType(LT.second) ||
      Kind == TTI::SK_ExtractSubvector || Kind == TTI::SK_InsertSubvector)
    return BaseT::getShuffleCost(Kind, DstTy, SrcTy, CostKind, Mask, Index,
                                 SubTp, Args, CtxI, VIC);
  if (ST->isVIS2())
    return LT.first * 3;
  if (Kind == TTI::SK_Splice)
    return LT.first * 3;
  return LT.first * (2 * LT.second.getVectorNumElements() + 2);
}

// A compare is a partitioned compare, cmask and bshuffle, and a select on it
// folds into the bshuffle.
InstructionCost SparcTTIImpl::getCmpSelInstrCost(
    unsigned Opcode, Type *ValTy, Type *CondTy, CmpInst::Predicate VecPred,
    TTI::TargetCostKind CostKind, TTI::OperandValueInfo Op1Info,
    TTI::OperandValueInfo Op2Info, const Instruction *I) const {
  std::pair<InstructionCost, MVT> LT = getTypeLegalizationCost(ValTy);
  if (CostKind == TTI::TCK_RecipThroughput && isVISVectorType(LT.second) &&
      TLI->isOperationCustom(ISD::SETCC, LT.second) &&
      (Opcode == Instruction::ICmp || Opcode == Instruction::Select))
    return LT.first * (Opcode == Instruction::ICmp ? 3 : 1);
  return BaseT::getCmpSelInstrCost(Opcode, ValTy, CondTy, VecPred, CostKind,
                                   Op1Info, Op2Info, I);
}
