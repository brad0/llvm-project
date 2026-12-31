//===--- BuiltinsSparc.td - SPARC Builtin function database -----*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file defines the SPARC VIS builtins.
//
//===----------------------------------------------------------------------===//

include "clang/Basic/BuiltinsBase.td"

def VISPrefix : NamePrefix<"__builtin_vis_">;

class VISBuiltin<string prototype, list<Attribute> attrs = [NoThrow, Const]>
    : TargetBuiltin {
  let Spellings = [NAME];
  let Prototype = prototype;
  let Attributes = attrs;
  let RequiredNamePrefix = VISPrefix;
}

let Features = "vis" in {
  def write_gsr : VISBuiltin<"void(long long int)", [NoThrow]>;
  def read_gsr : VISBuiltin<"long long int()", [NoThrow]>;
  def alignaddr : VISBuiltin<"void *(void *, long int)", [NoThrow]>;
  def alignaddrl : VISBuiltin<"void *(void *, long int)", [NoThrow]>;
}

let Features = "vis" in {
  def faligndatadi : VISBuiltin<"long long int(long long int, long long int)", [NoThrow]>;
  def faligndatav2si : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)", [NoThrow]>;
  def faligndatav4hi : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)", [NoThrow]>;
  def faligndatav8qi : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)", [NoThrow]>;
  def fpack16 : VISBuiltin<"_Vector<4, unsigned char>(_Vector<4, short>)", [NoThrow]>;
  def fpack32 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<2, int>, _Vector<8, unsigned char>)", [NoThrow]>;
  def fpackfix : VISBuiltin<"_Vector<2, short>(_Vector<2, int>)", [NoThrow]>;
}

let Features = "vis" in {
  def fexpand : VISBuiltin<"_Vector<4, short>(_Vector<4, unsigned char>)">;
  def fmul8x16 : VISBuiltin<"_Vector<4, short>(_Vector<4, unsigned char>, _Vector<4, short>)">;
  def fmul8x16au : VISBuiltin<"_Vector<4, short>(_Vector<4, unsigned char>, _Vector<2, short>)">;
  def fmul8x16al : VISBuiltin<"_Vector<4, short>(_Vector<4, unsigned char>, _Vector<2, short>)">;
  def fmul8sux16 : VISBuiltin<"_Vector<4, short>(_Vector<8, unsigned char>, _Vector<4, short>)">;
  def fmul8ulx16 : VISBuiltin<"_Vector<4, short>(_Vector<8, unsigned char>, _Vector<4, short>)">;
  def fmuld8sux16 : VISBuiltin<"_Vector<2, int>(_Vector<4, unsigned char>, _Vector<2, short>)">;
  def fmuld8ulx16 : VISBuiltin<"_Vector<2, int>(_Vector<4, unsigned char>, _Vector<2, short>)">;
  def fpmerge : VISBuiltin<"_Vector<8, unsigned char>(_Vector<4, unsigned char>, _Vector<4, unsigned char>)">;
  def pdist : VISBuiltin<"long long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, long long int)">;
  def edge8 : VISBuiltin<"long int(void *, void *)">;
  def edge8l : VISBuiltin<"long int(void *, void *)">;
  def edge16 : VISBuiltin<"long int(void *, void *)">;
  def edge16l : VISBuiltin<"long int(void *, void *)">;
  def edge32 : VISBuiltin<"long int(void *, void *)">;
  def edge32l : VISBuiltin<"long int(void *, void *)">;
  def fcmple16 : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>)">;
  def fcmple32 : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>)">;
  def fcmpne16 : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>)">;
  def fcmpne32 : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>)">;
  def fcmpgt16 : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>)">;
  def fcmpgt32 : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>)">;
  def fcmpeq16 : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>)">;
  def fcmpeq32 : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>)">;
  def fpadd16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpadd16s : VISBuiltin<"_Vector<2, short>(_Vector<2, short>, _Vector<2, short>)">;
  def fpadd32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpadd32s : VISBuiltin<"_Vector<1, int>(_Vector<1, int>, _Vector<1, int>)">;
  def fpsub16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpsub16s : VISBuiltin<"_Vector<2, short>(_Vector<2, short>, _Vector<2, short>)">;
  def fpsub32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpsub32s : VISBuiltin<"_Vector<1, int>(_Vector<1, int>, _Vector<1, int>)">;
  def array8 : VISBuiltin<"long int(long int, long int)">;
  def array16 : VISBuiltin<"long int(long int, long int)">;
  def array32 : VISBuiltin<"long int(long int, long int)">;
}

let Features = "vis2" in {
  def edge8n : VISBuiltin<"long int(void *, void *)">;
  def edge8ln : VISBuiltin<"long int(void *, void *)">;
  def edge16n : VISBuiltin<"long int(void *, void *)">;
  def edge16ln : VISBuiltin<"long int(void *, void *)">;
  def edge32n : VISBuiltin<"long int(void *, void *)">;
  def edge32ln : VISBuiltin<"long int(void *, void *)">;
}

let Features = "vis2" in {
  def bmask : VISBuiltin<"long int(long int, long int)", [NoThrow]>;
  def bshuffledi : VISBuiltin<"long long int(long long int, long long int)", [NoThrow]>;
  def bshufflev2si : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)", [NoThrow]>;
  def bshufflev4hi : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)", [NoThrow]>;
  def bshufflev8qi : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)", [NoThrow]>;
}

let Features = "vis3" in {
  def cmask8 : VISBuiltin<"void(long int)", [NoThrow]>;
  def cmask16 : VISBuiltin<"void(long int)", [NoThrow]>;
  def cmask32 : VISBuiltin<"void(long int)", [NoThrow]>;
}

let Features = "vis3" in {
  def fchksm16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fmean16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fsll16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fsll32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fslas16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fslas32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fsrl16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fsrl32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fsra16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fsra32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def pdistn : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpadds16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpadds16s : VISBuiltin<"_Vector<2, short>(_Vector<2, short>, _Vector<2, short>)">;
  def fpadds32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpadds32s : VISBuiltin<"_Vector<1, int>(_Vector<1, int>, _Vector<1, int>)">;
  def fpsubs16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpsubs16s : VISBuiltin<"_Vector<2, short>(_Vector<2, short>, _Vector<2, short>)">;
  def fpsubs32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpsubs32s : VISBuiltin<"_Vector<1, int>(_Vector<1, int>, _Vector<1, int>)">;
  def fhadds : VISBuiltin<"float(float, float)">;
  def fhsubs : VISBuiltin<"float(float, float)">;
  def fnhadds : VISBuiltin<"float(float, float)">;
  def fhaddd : VISBuiltin<"double(double, double)">;
  def fhsubd : VISBuiltin<"double(double, double)">;
  def fnhaddd : VISBuiltin<"double(double, double)">;
  def umulxhi : VISBuiltin<"long long int(long long int, long long int)">;
  def xmulx : VISBuiltin<"long long int(long long int, long long int)">;
  def xmulxhi : VISBuiltin<"long long int(long long int, long long int)">;
}

let Features = "vis3b" in {
  def fpadd64 : VISBuiltin<"long long int(long long int, long long int)">;
  def fpsub64 : VISBuiltin<"long long int(long long int, long long int)">;
  def fucmple8 : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fucmpne8 : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fucmpgt8 : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fucmpeq8 : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
}

let Features = "vis4" in {
  def fpadd8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpadds8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpaddus8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpaddus16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpsub8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpsubs8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpsubus8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpsubus16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpcmple8 : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpcmpgt8 : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpcmpule16 : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>)">;
  def fpcmpugt16 : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>)">;
  def fpcmpule32 : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>)">;
  def fpcmpugt32 : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>)">;
  def fpmax8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpmax16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpmax32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpmaxu8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpmaxu16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpmaxu32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpmin8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpmin16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpmin32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
  def fpminu8 : VISBuiltin<"_Vector<8, unsigned char>(_Vector<8, unsigned char>, _Vector<8, unsigned char>)">;
  def fpminu16 : VISBuiltin<"_Vector<4, short>(_Vector<4, short>, _Vector<4, short>)">;
  def fpminu32 : VISBuiltin<"_Vector<2, int>(_Vector<2, int>, _Vector<2, int>)">;
}

let Features = "dictunp" in {
  def dictunpack8 : VISBuiltin<"_Vector<8, unsigned char>(double, _Constant int)">;
  def dictunpack16 : VISBuiltin<"_Vector<4, short>(double, _Constant int)">;
  def dictunpack32 : VISBuiltin<"_Vector<2, int>(double, _Constant int)">;
}

let Features = "fpcmpshl" in {
  def fpcmpeq8shl : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, _Constant int)">;
  def fpcmpne8shl : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, _Constant int)">;
  def fpcmpule8shl : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, _Constant int)">;
  def fpcmpugt8shl : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, _Constant int)">;
  def fpcmpde8shl : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, _Constant int)">;
  def fpcmpur8shl : VISBuiltin<"long int(_Vector<8, unsigned char>, _Vector<8, unsigned char>, _Constant int)">;
  def fpcmpeq16shl : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>, _Constant int)">;
  def fpcmpne16shl : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>, _Constant int)">;
  def fpcmpule16shl : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>, _Constant int)">;
  def fpcmpugt16shl : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>, _Constant int)">;
  def fpcmpde16shl : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>, _Constant int)">;
  def fpcmpur16shl : VISBuiltin<"long int(_Vector<4, short>, _Vector<4, short>, _Constant int)">;
  def fpcmpeq32shl : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>, _Constant int)">;
  def fpcmpne32shl : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>, _Constant int)">;
  def fpcmpule32shl : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>, _Constant int)">;
  def fpcmpugt32shl : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>, _Constant int)">;
  def fpcmpde32shl : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>, _Constant int)">;
  def fpcmpur32shl : VISBuiltin<"long int(_Vector<2, int>, _Vector<2, int>, _Constant int)">;
}
