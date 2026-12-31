//===-------- Sparc.cpp - Emit LLVM Code for builtins ---------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This contains code to emit the SPARC VIS builtins that have no intrinsic of
// their own as LLVM code.
//
//===----------------------------------------------------------------------===//

#include "CodeGenFunction.h"
#include "clang/Basic/TargetBuiltins.h"
#include "llvm/IR/IntrinsicsSparc.h"

using namespace clang;
using namespace CodeGen;
using namespace llvm;

Value *CodeGenFunction::EmitSparcBuiltinExpr(unsigned BuiltinID,
                                             const CallExpr *E) {
  SmallVector<Value *, 3> Ops;
  for (unsigned I = 0, N = E->getNumArgs(); I != N; ++I)
    Ops.push_back(EmitScalarExpr(E->getArg(I)));
  llvm::Type *ResultTy = ConvertType(E->getType());

  auto BinaryIntrinsic = [&](Intrinsic::ID IID) {
    return Builder.CreateIntrinsic(IID, {ResultTy}, {Ops[0], Ops[1]});
  };
  // faligndata and bshuffle work on any 8-byte value.
  auto ByteIntrinsic = [&](Intrinsic::ID IID) {
    llvm::Type *V8I8 = FixedVectorType::get(Int8Ty, 8);
    Value *A = Builder.CreateBitCast(Ops[0], V8I8);
    Value *B = Builder.CreateBitCast(Ops[1], V8I8);
    return Builder.CreateBitCast(Builder.CreateIntrinsic(IID, {}, {A, B}),
                                 ResultTy);
  };

  switch (BuiltinID) {
  default:
    return nullptr;

  case Sparc::BI__builtin_vis_faligndatadi:
  case Sparc::BI__builtin_vis_faligndatav2si:
  case Sparc::BI__builtin_vis_faligndatav4hi:
  case Sparc::BI__builtin_vis_faligndatav8qi:
    return ByteIntrinsic(Intrinsic::sparc_vis_faligndata);
  case Sparc::BI__builtin_vis_bshuffledi:
  case Sparc::BI__builtin_vis_bshufflev2si:
  case Sparc::BI__builtin_vis_bshufflev4hi:
  case Sparc::BI__builtin_vis_bshufflev8qi:
    return ByteIntrinsic(Intrinsic::sparc_vis_bshuffle);

  case Sparc::BI__builtin_vis_pdist: {
    // The accumulator is in a floating-point register.
    Value *Acc = Builder.CreateBitCast(Ops[2], DoubleTy);
    Value *R = Builder.CreateIntrinsic(Intrinsic::sparc_vis_pdist, {},
                                       {Ops[0], Ops[1], Acc});
    return Builder.CreateBitCast(R, ResultTy);
  }

  case Sparc::BI__builtin_vis_fexpand: {
    // Each byte becomes a 16-bit value shifted left by 4.
    Value *Ext = Builder.CreateZExt(Ops[0], ResultTy);
    return Builder.CreateShl(Ext, ConstantInt::get(ResultTy, 4));
  }
  case Sparc::BI__builtin_vis_fpmerge:
    return Builder.CreateShuffleVector(Ops[0], Ops[1],
                                       {0, 4, 1, 5, 2, 6, 3, 7});

  case Sparc::BI__builtin_vis_fpadd8:
  case Sparc::BI__builtin_vis_fpadd16:
  case Sparc::BI__builtin_vis_fpadd16s:
  case Sparc::BI__builtin_vis_fpadd32:
  case Sparc::BI__builtin_vis_fpadd32s:
  case Sparc::BI__builtin_vis_fpadd64:
    return Builder.CreateAdd(Ops[0], Ops[1]);
  case Sparc::BI__builtin_vis_fpsub8:
  case Sparc::BI__builtin_vis_fpsub16:
  case Sparc::BI__builtin_vis_fpsub16s:
  case Sparc::BI__builtin_vis_fpsub32:
  case Sparc::BI__builtin_vis_fpsub32s:
  case Sparc::BI__builtin_vis_fpsub64:
    return Builder.CreateSub(Ops[0], Ops[1]);

  case Sparc::BI__builtin_vis_fpadds8:
  case Sparc::BI__builtin_vis_fpadds16:
  case Sparc::BI__builtin_vis_fpadds16s:
  case Sparc::BI__builtin_vis_fpadds32:
  case Sparc::BI__builtin_vis_fpadds32s:
    return BinaryIntrinsic(Intrinsic::sadd_sat);
  case Sparc::BI__builtin_vis_fpsubs8:
  case Sparc::BI__builtin_vis_fpsubs16:
  case Sparc::BI__builtin_vis_fpsubs16s:
  case Sparc::BI__builtin_vis_fpsubs32:
  case Sparc::BI__builtin_vis_fpsubs32s:
    return BinaryIntrinsic(Intrinsic::ssub_sat);
  case Sparc::BI__builtin_vis_fpaddus8:
  case Sparc::BI__builtin_vis_fpaddus16:
    return BinaryIntrinsic(Intrinsic::uadd_sat);
  case Sparc::BI__builtin_vis_fpsubus8:
  case Sparc::BI__builtin_vis_fpsubus16:
    return BinaryIntrinsic(Intrinsic::usub_sat);

  case Sparc::BI__builtin_vis_fpmax8:
  case Sparc::BI__builtin_vis_fpmax16:
  case Sparc::BI__builtin_vis_fpmax32:
    return BinaryIntrinsic(Intrinsic::smax);
  case Sparc::BI__builtin_vis_fpmaxu8:
  case Sparc::BI__builtin_vis_fpmaxu16:
  case Sparc::BI__builtin_vis_fpmaxu32:
    return BinaryIntrinsic(Intrinsic::umax);
  case Sparc::BI__builtin_vis_fpmin8:
  case Sparc::BI__builtin_vis_fpmin16:
  case Sparc::BI__builtin_vis_fpmin32:
    return BinaryIntrinsic(Intrinsic::smin);
  case Sparc::BI__builtin_vis_fpminu8:
  case Sparc::BI__builtin_vis_fpminu16:
  case Sparc::BI__builtin_vis_fpminu32:
    return BinaryIntrinsic(Intrinsic::umin);
  }
}
