//===- IntrinsicsSparc.td - Defines SPARC intrinsics -------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file defines the SPARC VIS intrinsics, for the VIS operations that
// have no generic IR equivalent.
//
//===----------------------------------------------------------------------===//

let TargetPrefix = "sparc" in {  // All intrinsics start with "llvm.sparc.".

class VISIntrinsic<string Name, list<LLVMType> Ret, list<LLVMType> Args,
                   list<IntrinsicProperty> Props = [IntrNoMem]>
    : ClangBuiltin<"__builtin_vis_" # Name>,
      DefaultAttrsIntrinsic<Ret, Args, Props>;

// Those that set or use %gsr are not IntrNoMem, so that they stay in order.
class VISGSRIntrinsic<string Name, list<LLVMType> Ret, list<LLVMType> Args>
    : ClangBuiltin<"__builtin_vis_" # Name>, Intrinsic<Ret, Args>;

// VIS 1.
def int_sparc_vis_write_gsr : VISGSRIntrinsic<"write_gsr", [], [llvm_i64_ty]>;
def int_sparc_vis_read_gsr : VISGSRIntrinsic<"read_gsr", [llvm_i64_ty], []>;
def int_sparc_vis_alignaddr
    : VISGSRIntrinsic<"alignaddr", [llvm_ptr_ty], [llvm_ptr_ty, llvm_i64_ty]>;
def int_sparc_vis_alignaddrl
    : VISGSRIntrinsic<"alignaddrl", [llvm_ptr_ty], [llvm_ptr_ty, llvm_i64_ty]>;
def int_sparc_vis_faligndata
    : Intrinsic<[llvm_v8i8_ty], [llvm_v8i8_ty, llvm_v8i8_ty]>;
def int_sparc_vis_fpack16
    : VISGSRIntrinsic<"fpack16", [llvm_v4i8_ty], [llvm_v4i16_ty]>;
def int_sparc_vis_fpack32
    : VISGSRIntrinsic<"fpack32", [llvm_v8i8_ty], [llvm_v2i32_ty, llvm_v8i8_ty]>;
def int_sparc_vis_fpackfix
    : VISGSRIntrinsic<"fpackfix", [llvm_v2i16_ty], [llvm_v2i32_ty]>;

def int_sparc_vis_fmul8x16
    : VISIntrinsic<"fmul8x16", [llvm_v4i16_ty], [llvm_v4i8_ty, llvm_v4i16_ty]>;
def int_sparc_vis_fmul8x16au
    : VISIntrinsic<"fmul8x16au", [llvm_v4i16_ty], [llvm_v4i8_ty, llvm_v2i16_ty]>;
def int_sparc_vis_fmul8x16al
    : VISIntrinsic<"fmul8x16al", [llvm_v4i16_ty], [llvm_v4i8_ty, llvm_v2i16_ty]>;
def int_sparc_vis_fmul8sux16
    : VISIntrinsic<"fmul8sux16", [llvm_v4i16_ty], [llvm_v8i8_ty, llvm_v4i16_ty]>;
def int_sparc_vis_fmul8ulx16
    : VISIntrinsic<"fmul8ulx16", [llvm_v4i16_ty], [llvm_v8i8_ty, llvm_v4i16_ty]>;
def int_sparc_vis_fmuld8sux16
    : VISIntrinsic<"fmuld8sux16", [llvm_v2i32_ty], [llvm_v4i8_ty, llvm_v2i16_ty]>;
def int_sparc_vis_fmuld8ulx16
    : VISIntrinsic<"fmuld8ulx16", [llvm_v2i32_ty], [llvm_v4i8_ty, llvm_v2i16_ty]>;

// The pdist accumulator and result are in a floating-point register.
def int_sparc_vis_pdist
    : DefaultAttrsIntrinsic<[llvm_double_ty],
                            [llvm_v8i8_ty, llvm_v8i8_ty, llvm_double_ty],
                            [IntrNoMem]>;

foreach N = ["8", "8l", "16", "16l", "32", "32l",
             "8n", "8ln", "16n", "16ln", "32n", "32ln"] in
def int_sparc_vis_edge # N
    : VISIntrinsic<"edge" # N, [llvm_i64_ty], [llvm_ptr_ty, llvm_ptr_ty]>;

foreach N = ["8", "16", "32"] in
def int_sparc_vis_array # N
    : VISIntrinsic<"array" # N, [llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty]>;

foreach C = ["le", "ne", "gt", "eq"] in {
  def int_sparc_vis_fcmp # C # 16
      : VISIntrinsic<"fcmp" # C # "16", [llvm_i64_ty],
                     [llvm_v4i16_ty, llvm_v4i16_ty]>;
  def int_sparc_vis_fcmp # C # 32
      : VISIntrinsic<"fcmp" # C # "32", [llvm_i64_ty],
                     [llvm_v2i32_ty, llvm_v2i32_ty]>;
}

// VIS 2.
def int_sparc_vis_bmask
    : VISGSRIntrinsic<"bmask", [llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty]>;
def int_sparc_vis_bshuffle
    : Intrinsic<[llvm_v8i8_ty], [llvm_v8i8_ty, llvm_v8i8_ty]>;

// VIS 3.
foreach N = ["8", "16", "32"] in
def int_sparc_vis_cmask # N : VISGSRIntrinsic<"cmask" # N, [], [llvm_i64_ty]>;

def int_sparc_vis_fchksm16
    : VISIntrinsic<"fchksm16", [llvm_v4i16_ty], [llvm_v4i16_ty, llvm_v4i16_ty]>;
def int_sparc_vis_fmean16
    : VISIntrinsic<"fmean16", [llvm_v4i16_ty], [llvm_v4i16_ty, llvm_v4i16_ty]>;
// The hardware shifts by the low bits of each count.
foreach S = ["sll", "slas", "srl", "sra"] in {
  def int_sparc_vis_f # S # 16
      : VISIntrinsic<"f" # S # "16", [llvm_v4i16_ty],
                     [llvm_v4i16_ty, llvm_v4i16_ty]>;
  def int_sparc_vis_f # S # 32
      : VISIntrinsic<"f" # S # "32", [llvm_v2i32_ty],
                     [llvm_v2i32_ty, llvm_v2i32_ty]>;
}
def int_sparc_vis_pdistn
    : VISIntrinsic<"pdistn", [llvm_i64_ty], [llvm_v8i8_ty, llvm_v8i8_ty]>;
foreach N = ["fhadds", "fhsubs", "fnhadds"] in
def int_sparc_vis_ # N
    : VISIntrinsic<N, [llvm_float_ty], [llvm_float_ty, llvm_float_ty]>;
foreach N = ["fhaddd", "fhsubd", "fnhaddd"] in
def int_sparc_vis_ # N
    : VISIntrinsic<N, [llvm_double_ty], [llvm_double_ty, llvm_double_ty]>;
foreach N = ["umulxhi", "xmulx", "xmulxhi"] in
def int_sparc_vis_ # N
    : VISIntrinsic<N, [llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty]>;

// VIS 3B.
foreach C = ["le", "ne", "gt", "eq"] in
def int_sparc_vis_fucmp # C # 8
    : VISIntrinsic<"fucmp" # C # "8", [llvm_i64_ty],
                   [llvm_v8i8_ty, llvm_v8i8_ty]>;

// VIS 4.
foreach N = ["fpcmple8", "fpcmpgt8"] in
def int_sparc_vis_ # N
    : VISIntrinsic<N, [llvm_i64_ty], [llvm_v8i8_ty, llvm_v8i8_ty]>;
foreach N = ["fpcmpule16", "fpcmpugt16"] in
def int_sparc_vis_ # N
    : VISIntrinsic<N, [llvm_i64_ty], [llvm_v4i16_ty, llvm_v4i16_ty]>;
foreach N = ["fpcmpule32", "fpcmpugt32"] in
def int_sparc_vis_ # N
    : VISIntrinsic<N, [llvm_i64_ty], [llvm_v2i32_ty, llvm_v2i32_ty]>;

// VIS 4B.
multiclass VIS4BIntrinsics<string N, LLVMType VT> {
  def int_sparc_vis_dictunpack # N
      : VISIntrinsic<"dictunpack" # N, [VT], [llvm_double_ty, llvm_i32_ty],
                     [IntrNoMem, ImmArg<ArgIndex<1>>]>;
  foreach C = ["eq", "ne", "ule", "ugt", "de", "ur"] in
  def int_sparc_vis_fpcmp # C # N # shl
      : VISIntrinsic<"fpcmp" # C # N # "shl", [llvm_i64_ty],
                     [VT, VT, llvm_i32_ty], [IntrNoMem, ImmArg<ArgIndex<2>>]>;
}
defm "" : VIS4BIntrinsics<"8", llvm_v8i8_ty>;
defm "" : VIS4BIntrinsics<"16", llvm_v4i16_ty>;
defm "" : VIS4BIntrinsics<"32", llvm_v2i32_ty>;
} // TargetPrefix = "sparc"
