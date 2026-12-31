//===------ SemaSPARC.cpp ------- SPARC target-specific routines ----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
//  This file implements semantic analysis functions specific to SPARC.
//
//===----------------------------------------------------------------------===//

#include "clang/Sema/SemaSPARC.h"
#include "clang/AST/Expr.h"
#include "clang/Basic/DiagnosticSema.h"
#include "clang/Basic/TargetBuiltins.h"
#include "clang/Basic/TargetInfo.h"
#include "clang/Sema/Sema.h"

namespace clang {

SemaSPARC::SemaSPARC(Sema &S) : SemaBase(S) {}

// The builtins that need 64-bit code: those with a long, pointer, %gsr or
// two 32-bit element operand, or that only select in 64-bit mode.
static bool is64BitOnlyBuiltin(unsigned BuiltinID) {
  switch (BuiltinID) {
  case Sparc::BI__builtin_vis_fpack32:
  case Sparc::BI__builtin_vis_fpackfix:
  case Sparc::BI__builtin_vis_fmuld8sux16:
  case Sparc::BI__builtin_vis_fmuld8ulx16:
  case Sparc::BI__builtin_vis_fsll32:
  case Sparc::BI__builtin_vis_fslas32:
  case Sparc::BI__builtin_vis_fsrl32:
  case Sparc::BI__builtin_vis_fsra32:
  case Sparc::BI__builtin_vis_write_gsr:
  case Sparc::BI__builtin_vis_read_gsr:
  case Sparc::BI__builtin_vis_alignaddr:
  case Sparc::BI__builtin_vis_alignaddrl:
  case Sparc::BI__builtin_vis_edge8:
  case Sparc::BI__builtin_vis_edge8l:
  case Sparc::BI__builtin_vis_edge16:
  case Sparc::BI__builtin_vis_edge16l:
  case Sparc::BI__builtin_vis_edge32:
  case Sparc::BI__builtin_vis_edge32l:
  case Sparc::BI__builtin_vis_edge8n:
  case Sparc::BI__builtin_vis_edge8ln:
  case Sparc::BI__builtin_vis_edge16n:
  case Sparc::BI__builtin_vis_edge16ln:
  case Sparc::BI__builtin_vis_edge32n:
  case Sparc::BI__builtin_vis_edge32ln:
  case Sparc::BI__builtin_vis_fcmple16:
  case Sparc::BI__builtin_vis_fcmple32:
  case Sparc::BI__builtin_vis_fcmpne16:
  case Sparc::BI__builtin_vis_fcmpne32:
  case Sparc::BI__builtin_vis_fcmpgt16:
  case Sparc::BI__builtin_vis_fcmpgt32:
  case Sparc::BI__builtin_vis_fcmpeq16:
  case Sparc::BI__builtin_vis_fcmpeq32:
  case Sparc::BI__builtin_vis_array8:
  case Sparc::BI__builtin_vis_array16:
  case Sparc::BI__builtin_vis_array32:
  case Sparc::BI__builtin_vis_bmask:
  case Sparc::BI__builtin_vis_cmask8:
  case Sparc::BI__builtin_vis_cmask16:
  case Sparc::BI__builtin_vis_cmask32:
  case Sparc::BI__builtin_vis_pdistn:
  case Sparc::BI__builtin_vis_umulxhi:
  case Sparc::BI__builtin_vis_xmulx:
  case Sparc::BI__builtin_vis_xmulxhi:
  case Sparc::BI__builtin_vis_fucmple8:
  case Sparc::BI__builtin_vis_fucmpne8:
  case Sparc::BI__builtin_vis_fucmpgt8:
  case Sparc::BI__builtin_vis_fucmpeq8:
  case Sparc::BI__builtin_vis_fpcmple8:
  case Sparc::BI__builtin_vis_fpcmpgt8:
  case Sparc::BI__builtin_vis_fpcmpule16:
  case Sparc::BI__builtin_vis_fpcmpugt16:
  case Sparc::BI__builtin_vis_fpcmpule32:
  case Sparc::BI__builtin_vis_fpcmpugt32:
  case Sparc::BI__builtin_vis_dictunpack8:
  case Sparc::BI__builtin_vis_dictunpack16:
  case Sparc::BI__builtin_vis_dictunpack32:
  case Sparc::BI__builtin_vis_fpcmpeq8shl:
  case Sparc::BI__builtin_vis_fpcmpne8shl:
  case Sparc::BI__builtin_vis_fpcmpule8shl:
  case Sparc::BI__builtin_vis_fpcmpugt8shl:
  case Sparc::BI__builtin_vis_fpcmpde8shl:
  case Sparc::BI__builtin_vis_fpcmpur8shl:
  case Sparc::BI__builtin_vis_fpcmpeq16shl:
  case Sparc::BI__builtin_vis_fpcmpne16shl:
  case Sparc::BI__builtin_vis_fpcmpule16shl:
  case Sparc::BI__builtin_vis_fpcmpugt16shl:
  case Sparc::BI__builtin_vis_fpcmpde16shl:
  case Sparc::BI__builtin_vis_fpcmpur16shl:
  case Sparc::BI__builtin_vis_fpcmpeq32shl:
  case Sparc::BI__builtin_vis_fpcmpne32shl:
  case Sparc::BI__builtin_vis_fpcmpule32shl:
  case Sparc::BI__builtin_vis_fpcmpugt32shl:
  case Sparc::BI__builtin_vis_fpcmpde32shl:
  case Sparc::BI__builtin_vis_fpcmpur32shl:
    return true;
  default:
    return false;
  }
}

bool SemaSPARC::CheckSPARCBuiltinFunctionCall(const TargetInfo &TI,
                                              unsigned BuiltinID,
                                              CallExpr *TheCall) {
  if (is64BitOnlyBuiltin(BuiltinID) &&
      TI.getPointerWidth(LangAS::Default) != 64)
    return Diag(TheCall->getBeginLoc(), diag::err_64_bit_builtin_32_bit_tgt)
           << TheCall->getSourceRange();

  switch (BuiltinID) {
  case Sparc::BI__builtin_vis_dictunpack8:
  case Sparc::BI__builtin_vis_dictunpack16:
  case Sparc::BI__builtin_vis_dictunpack32:
    return SemaRef.BuiltinConstantArgRange(TheCall, 1, 0, 31);
  case Sparc::BI__builtin_vis_fpcmpeq8shl:
  case Sparc::BI__builtin_vis_fpcmpne8shl:
  case Sparc::BI__builtin_vis_fpcmpule8shl:
  case Sparc::BI__builtin_vis_fpcmpugt8shl:
  case Sparc::BI__builtin_vis_fpcmpde8shl:
  case Sparc::BI__builtin_vis_fpcmpur8shl:
  case Sparc::BI__builtin_vis_fpcmpeq16shl:
  case Sparc::BI__builtin_vis_fpcmpne16shl:
  case Sparc::BI__builtin_vis_fpcmpule16shl:
  case Sparc::BI__builtin_vis_fpcmpugt16shl:
  case Sparc::BI__builtin_vis_fpcmpde16shl:
  case Sparc::BI__builtin_vis_fpcmpur16shl:
  case Sparc::BI__builtin_vis_fpcmpeq32shl:
  case Sparc::BI__builtin_vis_fpcmpne32shl:
  case Sparc::BI__builtin_vis_fpcmpule32shl:
  case Sparc::BI__builtin_vis_fpcmpugt32shl:
  case Sparc::BI__builtin_vis_fpcmpde32shl:
  case Sparc::BI__builtin_vis_fpcmpur32shl:
    return SemaRef.BuiltinConstantArgRange(TheCall, 2, 0, 3);
  default:
    return false;
  }
}

} // namespace clang
