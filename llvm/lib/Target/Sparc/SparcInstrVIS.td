//===---- SparcInstrVIS.td - Visual Instruction Set extensions (VIS) -----===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file contains instruction formats, definitions and patterns needed for
// VIS, VIS II, VIS III instructions on SPARC.
//===----------------------------------------------------------------------===//

// VIS Instruction Format.
class VISInstFormat<bits<9> opfval, dag outs, dag ins, string asmstr>
      : F3_3<0b10, 0b110110, opfval, outs, ins, asmstr, []>;

class VISInst<bits<9> opfval, string OpcStr, RegisterClass RC = DFPRegs>
       : VISInstFormat<opfval,
        (outs RC:$rd), (ins RC:$rs1, RC:$rs2),
        !strconcat(OpcStr, " $rs1, $rs2, $rd")>;

// VIS Instruction with integer destination register.
class VISInstID<bits<9> opfval, string OpcStr>
       : VISInstFormat<opfval,
        (outs I64Regs:$rd), (ins DFPRegs:$rs1, DFPRegs:$rs2),
        !strconcat(OpcStr, " $rs1, $rs2, $rd")>;

// For VIS Instructions with no operand.
let rd = 0, rs1 = 0, rs2 = 0 in
class VISInst0<bits<9> opfval, string asmstr>
       : VISInstFormat<opfval, (outs), (ins), asmstr>;

// For VIS Instructions with only rs1, rd operands.
let rs2 = 0 in
class VISInst1<bits<9> opfval, string OpcStr, RegisterClass RC = DFPRegs>
       : VISInstFormat<opfval,
        (outs RC:$rd), (ins RC:$rs1),
        !strconcat(OpcStr, " $rs1, $rd")>;

// For VIS Instructions with only rs2, rd operands.
let rs1 = 0 in
class VISInst2<bits<9> opfval, string OpcStr, RegisterClass RC = DFPRegs>
       : VISInstFormat<opfval,
        (outs RC:$rd), (ins RC:$rs2),
        !strconcat(OpcStr, " $rs2, $rd")>;

// For VIS Instructions with only rd operand.
let rs1 = 0, rs2 = 0 in
class VISInstD<bits<9> opfval, string OpcStr, RegisterClass RC = DFPRegs>
       : VISInstFormat<opfval,
        (outs RC:$rd), (ins),
        !strconcat(OpcStr, " $rd")>;

// VIS 1 Instructions
let Predicates = [HasVIS] in {

def FPADD16     : VISInst<0b001010000, "fpadd16">;
def FPADD16S    : VISInst<0b001010001, "fpadd16s", FPRegs>;
def FPADD32     : VISInst<0b001010010, "fpadd32">;
def FPADD32S    : VISInst<0b001010011, "fpadd32s", FPRegs>;
def FPSUB16     : VISInst<0b001010100, "fpsub16">;
def FPSUB16S    : VISInst<0b001010101, "fpsub16s", FPRegs>;
def FPSUB32     : VISInst<0b001010110, "fpsub32">;
def FPSUB32S    : VISInst<0b001010111, "fpsub32s", FPRegs>;

let rs1 = 0, Uses = [ASR19] in
def FPACK16     : VISInstFormat<0b000111011, (outs FPRegs:$rd),
                  (ins DFPRegs:$rs2), "fpack16 $rs2, $rd">;
let Uses = [ASR19] in
def FPACK32     : VISInst <0b000111010, "fpack32">;
let rs1 = 0, Uses = [ASR19] in
def FPACKFIX    : VISInstFormat<0b000111101,
                  (outs FPRegs:$rd), (ins DFPRegs:$rs2), "fpackfix $rs2, $rd">;
let rs1 = 0 in
def FEXPAND     : VISInstFormat<0b001001101,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs2), "fexpand $rs2, $rd">;
def FPMERGE     : VISInstFormat<0b001001011,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                  "fpmerge $rs1, $rs2, $rd">;

def FMUL8X16    : VISInstFormat<0b000110001,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs1, DFPRegs:$rs2),
                  "fmul8x16 $rs1, $rs2, $rd">;
def FMUL8X16AU  : VISInstFormat<0b000110011,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                  "fmul8x16au $rs1, $rs2, $rd">;
def FMUL8X16AL  : VISInstFormat<0b000110101,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                  "fmul8x16al $rs1, $rs2, $rd">;
def FMUL8SUX16  : VISInst<0b000110110, "fmul8sux16">;
def FMUL8ULX16  : VISInst<0b000110111, "fmul8ulx16">;
def FMULD8SUX16 : VISInstFormat<0b000111000,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                  "fmuld8sux16 $rs1, $rs2, $rd">;
def FMULD8ULX16 : VISInstFormat<0b000111001,
                  (outs DFPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                  "fmuld8ulx16 $rs1, $rs2, $rd">;

let Defs = [ASR19] in {
def ALIGNADDR   : VISInst<0b000011000, "alignaddr", I64Regs>;
def ALIGNADDRL  : VISInst<0b000011010, "alignaddrl", I64Regs>;
}
let Uses = [ASR19] in
def FALIGNADATA : VISInst<0b001001000, "faligndata">;

def FZERO       : VISInstD<0b001100000, "fzero">;
def FZEROS      : VISInstD<0b001100001, "fzeros", FPRegs>;
def FONE        : VISInstD<0b001111110, "fone">;
def FONES       : VISInstD<0b001111111, "fones", FPRegs>;
def FSRC1       : VISInst1<0b001110100, "fsrc1">;
def FSRC1S      : VISInst1<0b001110101, "fsrc1s", FPRegs>;
def FSRC2       : VISInst2<0b001111000, "fsrc2">;
def FSRC2S      : VISInst2<0b001111001, "fsrc2s", FPRegs>;
def FNOT1       : VISInst1<0b001101010, "fnot1">;
def FNOT1S      : VISInst1<0b001101011, "fnot1s", FPRegs>;
def FNOT2       : VISInst2<0b001100110, "fnot2">;
def FNOT2S      : VISInst2<0b001100111, "fnot2s", FPRegs>;
def FOR         : VISInst<0b001111100,  "for">;
def FORS        : VISInst<0b001111101,  "fors",  FPRegs>;
def FNOR        : VISInst<0b001100010,  "fnor">;
def FNORS       : VISInst<0b001100011,  "fnors", FPRegs>;
def FAND        : VISInst<0b001110000,  "fand">;
def FANDS       : VISInst<0b001110001,  "fands", FPRegs>;
def FNAND       : VISInst<0b001101110,  "fnand">;
def FNANDS      : VISInst<0b001101111,  "fnands", FPRegs>;
def FXOR        : VISInst<0b001101100,  "fxor">;
def FXORS       : VISInst<0b001101101,  "fxors", FPRegs>;
def FXNOR       : VISInst<0b001110010,  "fxnor">;
def FXNORS      : VISInst<0b001110011,  "fxnors", FPRegs>;

def FORNOT1     : VISInst<0b001111010,  "fornot1">;
def FORNOT1S    : VISInst<0b001111011,  "fornot1s",  FPRegs>;
def FORNOT2     : VISInst<0b001110110,  "fornot2">;
def FORNOT2S    : VISInst<0b001110111,  "fornot2s",  FPRegs>;
def FANDNOT1    : VISInst<0b001101000,  "fandnot1">;
def FANDNOT1S   : VISInst<0b001101001,  "fandnot1s", FPRegs>;
def FANDNOT2    : VISInst<0b001100100,  "fandnot2">;
def FANDNOT2S   : VISInst<0b001100101,  "fandnot2s", FPRegs>;

def FCMPGT16    : VISInstID<0b000101000,  "fcmpgt16">;
def FCMPGT32    : VISInstID<0b000101100,  "fcmpgt32">;
def FCMPLE16    : VISInstID<0b000100000,  "fcmple16">;
def FCMPLE32    : VISInstID<0b000100100,  "fcmple32">;
def FCMPNE16    : VISInstID<0b000100010,  "fcmpne16">;
def FCMPNE32    : VISInstID<0b000100110,  "fcmpne32">;
def FCMPEQ16    : VISInstID<0b000101010,  "fcmpeq16">;
def FCMPEQ32    : VISInstID<0b000101110,  "fcmpeq32">;


// These also set the condition codes, as subcc does.
let Defs = [ICC] in {
def EDGE8       : VISInst<0b000000000,  "edge8",   I64Regs>;
def EDGE8L      : VISInst<0b000000010,  "edge8l",  I64Regs>;
def EDGE16      : VISInst<0b000000100,  "edge16",  I64Regs>;
def EDGE16L     : VISInst<0b000000110,  "edge16l", I64Regs>;
def EDGE32      : VISInst<0b000001000,  "edge32",  I64Regs>;
def EDGE32L     : VISInst<0b000001010,  "edge32l", I64Regs>;
}

def PDIST       : VISInst<0b000111110, "pdist">;
// pdist adds to rd.
let isCodeGenOnly = 1, Constraints = "$acc = $rd" in
def PDISTacc    : VISInstFormat<0b000111110, (outs DFPRegs:$rd),
                  (ins DFPRegs:$rs1, DFPRegs:$rs2, DFPRegs:$acc),
                  "pdist $rs1, $rs2, $rd">;

def ARRAY8      : VISInst<0b000010000, "array8",  I64Regs>;
def ARRAY16     : VISInst<0b000010010, "array16", I64Regs>;
def ARRAY32     : VISInst<0b000010100, "array32", I64Regs>;

def SHUTDOWN    : VISInst0<0b010000000, "shutdown">;

} // Predicates = [HasVIS]


// VIS 2 Instructions.
let Predicates = [HasVIS2] in {

let Defs = [ASR19] in
def BMASK     : VISInst<0b000011001, "bmask", I64Regs>;
let Uses = [ASR19] in
def BSHUFFLE  : VISInst<0b001001100, "bshuffle">;

let rd = 0, rs1 = 0 in
def SIAM      : F3_3_siam<0b10, 0b110110, 0b010000001, (outs),
                (ins i32imm:$mode), "siam $mode", []>;

def EDGE8N    : VISInst<0b000000001,  "edge8n",   I64Regs>;
def EDGE8LN   : VISInst<0b000000011,  "edge8ln",  I64Regs>;
def EDGE16N   : VISInst<0b000000101,  "edge16n",  I64Regs>;
def EDGE16LN  : VISInst<0b000000111,  "edge16ln", I64Regs>;
def EDGE32N   : VISInst<0b000001001,  "edge32n",  I64Regs>;
def EDGE32LN  : VISInst<0b000001011,  "edge32ln", I64Regs>;
} // Predicates = [HasVIS2]


// VIS 3 Instructions.
let Predicates = [HasVIS3] in {

let Uses = [ICC] in
def ADDXC : VISInst<0b000010001, "addxc", I64Regs>;

let Defs = [ICC], Uses = [ICC] in
def ADDXCCC : VISInst<0b000010011, "addxccc", I64Regs>;

let rd = 0, rs1 = 0, Defs = [ASR19], Uses = [ASR19] in {
def CMASK8  : VISInstFormat<0b000011011, (outs), (ins I64Regs:$rs2),
              "cmask8 $rs2">;
def CMASK16  : VISInstFormat<0b000011101, (outs), (ins I64Regs:$rs2),
              "cmask16 $rs2">;
def CMASK32  : VISInstFormat<0b000011111, (outs), (ins I64Regs:$rs2),
              "cmask32 $rs2">;

}

def FCHKSM16 : VISInst<0b001000100, "fchksm16">;

let Uses = [FSR], mayRaiseFPException = 1 in {
def FHADDS   : F3_3<0b10, 0b110100, 0b001100001,
                    (outs FPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                    "fhadds $rs1, $rs2, $rd", []>;
def FHADDD   : F3_3<0b10, 0b110100, 0b001100010,
                    (outs DFPRegs:$rd), (ins DFPRegs:$rs1, DFPRegs:$rs2),
                    "fhaddd $rs1, $rs2, $rd", []>;
def FHSUBS   : F3_3<0b10, 0b110100, 0b001100101,
                    (outs FPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                    "fhsubs $rs1, $rs2, $rd", []>;
def FHSUBD   : F3_3<0b10, 0b110100, 0b001100110,
                    (outs DFPRegs:$rd), (ins DFPRegs:$rs1, DFPRegs:$rs2),
                    "fhsubd $rs1, $rs2, $rd", []>;
} // Uses = [FSR], mayRaiseFPException = 1

def FLCMPS   : VISInstFormat<0b101010001, (outs FCCRegs:$rd),
                     (ins FPRegs:$rs1, FPRegs:$rs2),
                     "flcmps $rd, $rs1, $rs2">;
def FLCMPD   : VISInstFormat<0b101010010, (outs FCCRegs:$rd),
                     (ins DFPRegs:$rs1, DFPRegs:$rs2),
                     "flcmpd $rd, $rs1, $rs2">;

def FMEAN16  : VISInst<0b001000000, "fmean16">;

let Uses = [FSR], mayRaiseFPException = 1 in {
def FNADDS   : F3_3<0b10, 0b110100, 0b001010001,
                    (outs FPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                    "fnadds $rs1, $rs2, $rd", []>;
def FNADDD   : F3_3<0b10, 0b110100, 0b001010010,
                    (outs DFPRegs:$rd), (ins DFPRegs:$rs1, DFPRegs:$rs2),
                    "fnaddd $rs1, $rs2, $rd", []>;
def FNHADDS  : F3_3<0b10, 0b110100, 0b001110001,
                    (outs FPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                    "fnhadds $rs1, $rs2, $rd", []>;
def FNHADDD  : F3_3<0b10, 0b110100, 0b001110010,
                    (outs DFPRegs:$rd), (ins DFPRegs:$rs1, DFPRegs:$rs2),
                    "fnhaddd $rs1, $rs2, $rd", []>;

def FNMULS   : F3_3<0b10, 0b110100, 0b001011001,
                    (outs FPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                    "fnmuls $rs1, $rs2, $rd", []>;
def FNMULD   : F3_3<0b10, 0b110100, 0b001011010,
                    (outs DFPRegs:$rd), (ins DFPRegs:$rs1, DFPRegs:$rs2),
                    "fnmuld $rs1, $rs2, $rd", []>;
def FNSMULD  : F3_3<0b10, 0b110100, 0b001111001,
                    (outs DFPRegs:$rd), (ins FPRegs:$rs1, FPRegs:$rs2),
                    "fnsmuld $rs1, $rs2, $rd", []>;
} // Uses = [FSR], mayRaiseFPException = 1

let Predicates = [HasVIS3B] in {
def FPADD64   : VISInst<0b001000010, "fpadd64">;
def FPSUB64   : VISInst<0b001000110, "fpsub64">;
}

def FPADDS16  : VISInst<0b001011000, "fpadds16">;
def FPADDS16S : VISInst<0b001011001, "fpadds16s", FPRegs>;
def FPADDS32  : VISInst<0b001011010, "fpadds32">;
def FPADDS32S : VISInst<0b001011011, "fpadds32s", FPRegs>;
def FPSUBS16  : VISInst<0b001011100, "fpsubs16">;
def FPSUBS16S : VISInst<0b001011101, "fpsubs16s", FPRegs>;
def FPSUBS32  : VISInst<0b001011110, "fpsubs32">;
def FPSUBS32S : VISInst<0b001011111, "fpsubs32s", FPRegs>;

let Predicates = [HasVIS3B] in {
def FPCMPULE8 : VISInstID<0b100100000, "fpcmpule8">;
def FPCMPUNE8 : VISInstID<0b100100010, "fpcmpune8">;
def FPCMPUGT8 : VISInstID<0b100101000, "fpcmpugt8">;
def FPCMPUEQ8 : VISInstID<0b100101010, "fpcmpueq8">;
}

def FSLL16    : VISInst<0b000100001, "fsll16">;
def FSRL16    : VISInst<0b000100011, "fsrl16">;
def FSLL32    : VISInst<0b000100101, "fsll32">;
def FSRL32    : VISInst<0b000100111, "fsrl32">;
def FSLAS16   : VISInst<0b000101001, "fslas16">;
def FSRA16    : VISInst<0b000101011, "fsra16">;
def FSLAS32   : VISInst<0b000101101, "fslas32">;
def FSRA32    : VISInst<0b000101111, "fsra32">;

let rs1 = 0 in
def LZCNT     : VISInstFormat<0b000010111, (outs I64Regs:$rd),
                   (ins I64Regs:$rs2), "lzcnt $rs2, $rd">;

let rs1 = 0 in {
def MOVSTOSW : VISInstFormat<0b100010011, (outs IntRegs:$rd),
                   (ins FPRegs:$rs2), "movstosw $rs2, $rd">;
def MOVSTOUW : VISInstFormat<0b100010001, (outs IntRegs:$rd),
                   (ins FPRegs:$rs2), "movstouw $rs2, $rd">;
def MOVDTOX  : VISInstFormat<0b100010000, (outs I64Regs:$rd),
                   (ins DFPRegs:$rs2), "movdtox $rs2, $rd">;
def MOVWTOS  :  VISInstFormat<0b100011001, (outs FPRegs:$rd),
                   (ins IntRegs:$rs2), "movwtos $rs2, $rd">;
def MOVXTOD  :  VISInstFormat<0b100011000, (outs DFPRegs:$rd),
                   (ins I64Regs:$rs2), "movxtod $rs2, $rd">;
}

def PDISTN   : VISInstID<0b000111111, "pdistn">;

def UMULXHI  : VISInst<0b000010110, "umulxhi", I64Regs>;
def XMULX    : VISInst<0b100010101, "xmulx",   I64Regs>;
def XMULXHI  : VISInst<0b100010110, "xmulxhi", I64Regs>;
} // Predicates = [IsVIS3]

// Oracle SPARC Architecture 2015 subtract extended with carry.
let Predicates = [HasSUBXC] in {
let Uses = [ICC] in
def SUBXC : VISInst<0b001000001, "subxc", I64Regs>;

let Defs = [ICC], Uses = [ICC] in
def SUBXCCC : VISInst<0b001000011, "subxccc", I64Regs>;
} // Predicates = [HasSUBXC]

// VIS 4 (Oracle SPARC Architecture 2015) Instructions.
let Predicates = [HasVIS4] in {

// faligndata with the alignment in rs1 instead of %gsr. rd is also a source.
let Constraints = "$rdin = $rd" in
def FALIGNDATAI : VISInstFormat<0b001001001, (outs DFPRegs:$rd),
                    (ins I64Regs:$rs1, DFPRegs:$rdin, DFPRegs:$rs2),
                    "faligndata $rs1, $rd, $rs2, $rdin">;

def FPADD8    : VISInst<0b100100100, "fpadd8">;
def FPADDS8   : VISInst<0b100100110, "fpadds8">;
def FPADDUS8  : VISInst<0b100100111, "fpaddus8">;
def FPADDUS16 : VISInst<0b100100011, "fpaddus16">;
def FPSUB8    : VISInst<0b101010100, "fpsub8">;
def FPSUBS8   : VISInst<0b101010110, "fpsubs8">;
def FPSUBUS8  : VISInst<0b101010111, "fpsubus8">;
def FPSUBUS16 : VISInst<0b101010011, "fpsubus16">;

def FPCMPLE8   : VISInstID<0b000110100, "fpcmple8">;
def FPCMPGT8   : VISInstID<0b000111100, "fpcmpgt8">;
def FPCMPULE16 : VISInstID<0b100101110, "fpcmpule16">;
def FPCMPUGT16 : VISInstID<0b100101011, "fpcmpugt16">;
def FPCMPULE32 : VISInstID<0b100101111, "fpcmpule32">;
def FPCMPUGT32 : VISInstID<0b100101100, "fpcmpugt32">;

def FPMAX8   : VISInst<0b100011101, "fpmax8">;
def FPMAX16  : VISInst<0b100011110, "fpmax16">;
def FPMAX32  : VISInst<0b100011111, "fpmax32">;
def FPMAXU8  : VISInst<0b101011101, "fpmaxu8">;
def FPMAXU16 : VISInst<0b101011110, "fpmaxu16">;
def FPMAXU32 : VISInst<0b101011111, "fpmaxu32">;
def FPMIN8   : VISInst<0b100011010, "fpmin8">;
def FPMIN16  : VISInst<0b100011011, "fpmin16">;
def FPMIN32  : VISInst<0b100011100, "fpmin32">;
def FPMINU8  : VISInst<0b101011010, "fpminu8">;
def FPMINU16 : VISInst<0b101011011, "fpminu16">;
def FPMINU32 : VISInst<0b101011100, "fpminu32">;
} // Predicates = [HasVIS4]

// Integer vectors in the floating-point registers. On 32-bit SPARC v2i32 is
// an integer register pair instead.
multiclass VISVecPats<list<ValueType> VTs, Instruction LdRR, Instruction LdRI,
                      Instruction StRR, Instruction StRI, Instruction Zero,
                      Instruction One, Instruction And, Instruction Or,
                      Instruction Xor, Instruction Not, Instruction AndNot2,
                      Instruction OrNot2, Instruction Nand, Instruction Nor,
                      Instruction Xnor> {
  foreach VT = VTs in {
    def : Pat<(VT (load ADDRrr:$addr)), (LdRR ADDRrr:$addr)>;
    def : Pat<(VT (load ADDRri:$addr)), (LdRI ADDRri:$addr)>;
    def : Pat<(store VT:$v, ADDRrr:$addr), (StRR ADDRrr:$addr, $v)>;
    def : Pat<(store VT:$v, ADDRri:$addr), (StRI ADDRri:$addr, $v)>;

    def : Pat<(VT immAllZerosV), (Zero)>;
    def : Pat<(VT immAllOnesV), (One)>;

    def : Pat<(and VT:$a, VT:$b), (And $a, $b)>;
    def : Pat<(or VT:$a, VT:$b), (Or $a, $b)>;
    def : Pat<(xor VT:$a, VT:$b), (Xor $a, $b)>;
    def : Pat<(not VT:$a), (Not $a)>;
    def : Pat<(and VT:$a, (not VT:$b)), (AndNot2 $a, $b)>;
    def : Pat<(or VT:$a, (not VT:$b)), (OrNot2 $a, $b)>;
    def : Pat<(not (and VT:$a, VT:$b)), (Nand $a, $b)>;
    def : Pat<(not (or VT:$a, VT:$b)), (Nor $a, $b)>;
    def : Pat<(not (xor VT:$a, VT:$b)), (Xnor $a, $b)>;
  }
}

multiclass VISVec64Pats<list<ValueType> VTs>
    : VISVecPats<VTs, LDDFrr, LDDFri, STDFrr, STDFri, FZERO, FONE, FAND, FOR,
                 FXOR, FNOT1, FANDNOT2, FORNOT2, FNAND, FNOR, FXNOR>;
multiclass VISVec32Pats<list<ValueType> VTs>
    : VISVecPats<VTs, LDFrr, LDFri, STFrr, STFri, FZEROS, FONES, FANDS, FORS,
                 FXORS, FNOT1S, FANDNOT2S, FORNOT2S, FNANDS, FNORS, FXNORS>;

// Same-size types in the floating-point registers share the register.
multiclass VISBitconvertPats<list<ValueType> vts, RegisterClass rc> {
  foreach DstVT = vts in
    foreach SrcVT = vts in
      if !ne(DstVT, SrcVT) then
        def : Pat<(DstVT (bitconvert (SrcVT rc:$src))), (DstVT rc:$src)>;
}

// FP immediate patterns.
def fpimm0 : FPImmLeaf<fAny, [{return Imm.isPosZero();}]>;
def fpnegimm0 : FPImmLeaf<fAny, [{return Imm.isNegZero();}]>;
def fpimmhalf : FPImmLeaf<fAny, [{return Imm.isExactlyValue(+0.5);}]>;
def fpnegimmhalf : FPImmLeaf<fAny, [{return Imm.isExactlyValue(-0.5);}]>;

// VIS instruction patterns.
let Predicates = [HasVIS] in {
// Zero immediate.
def : Pat<(f64 fpimm0), (FZERO)>;
def : Pat<(f32 fpimm0), (FZEROS)>;
def : Pat<(f64 fpnegimm0), (FNEGD (FZERO))>;
def : Pat<(f32 fpnegimm0), (FNEGS (FZEROS))>;
} // Predicates = [HasVIS]

// Give these priority over the v2i32 integer register pair patterns.
let AddedComplexity = 10 in {
let Predicates = [HasVIS] in {
defm : VISVec64Pats<[v8i8, v4i16]>;
defm : VISVec32Pats<[v4i8, v2i16]>;
defm : VISBitconvertPats<[f64, v8i8, v4i16], DFPRegs>;
defm : VISBitconvertPats<[f32, v4i8, v2i16], FPRegs>;

def : Pat<(v4i16 (add v4i16:$a, v4i16:$b)), (FPADD16 $a, $b)>;
def : Pat<(v4i16 (sub v4i16:$a, v4i16:$b)), (FPSUB16 $a, $b)>;
def : Pat<(v2i16 (add v2i16:$a, v2i16:$b)), (FPADD16S $a, $b)>;
def : Pat<(v2i16 (sub v2i16:$a, v2i16:$b)), (FPSUB16S $a, $b)>;
} // Predicates = [HasVIS]

let Predicates = [HasVIS, Is64Bit] in {
defm : VISVec64Pats<[v2i32]>;
defm : VISBitconvertPats<[f64, v8i8, v4i16, v2i32], DFPRegs>;

def : Pat<(v2i32 (add v2i32:$a, v2i32:$b)), (FPADD32 $a, $b)>;
def : Pat<(v2i32 (sub v2i32:$a, v2i32:$b)), (FPSUB32 $a, $b)>;
} // Predicates = [HasVIS, Is64Bit]

// Halves of a double register.
foreach P = [[v4i16, v2i16], [v8i8, v4i8]] in {
  defvar VT = P[0];
  defvar HalfVT = P[1];
  def : Pat<(VT (concat_vectors HalfVT:$a, HalfVT:$b)),
            (INSERT_SUBREG (INSERT_SUBREG (VT (IMPLICIT_DEF)), $a, sub_even),
                           $b, sub_odd)>;
  def : Pat<(HalfVT (extract_subvector VT:$v, (iPTR 0))),
            (EXTRACT_SUBREG $v, sub_even)>;
  def : Pat<(HalfVT (extract_subvector VT:$v, (iPTR !srl(VT.nElem, 1)))),
            (EXTRACT_SUBREG $v, sub_odd)>;
}

// Moves between the integer and floating-point registers.
let Predicates = [HasVIS3] in {
foreach VT = [v4i8, v2i16] in {
  def : Pat<(i32 (bitconvert VT:$src)), (MOVSTOUW $src)>;
  def : Pat<(VT (bitconvert i32:$src)), (MOVWTOS $src)>;
}
}
let Predicates = [HasVIS3, Is64Bit] in {
foreach VT = [v8i8, v4i16, v2i32] in {
  def : Pat<(i64 (bitconvert VT:$src)), (MOVDTOX $src)>;
  def : Pat<(VT (bitconvert i64:$src)), (MOVXTOD $src)>;
}
}
} // AddedComplexity = 10

// bshuffle with the mask in an integer register, expanded to bmask and
// bshuffle.
def SDTSPbshuffle : SDTypeProfile<1, 3, [SDTCisVT<0, v8i8>, SDTCisVT<1, v8i8>,
                                         SDTCisVT<2, v8i8>, SDTCisVT<3, i32>]>;
def SPbshuffle : SDNode<"SPISD::BSHUFFLE", SDTSPbshuffle>;

// faligndata with a constant byte offset, expanded to alignaddr and
// faligndata.
def SDTSPfaligndata : SDTypeProfile<1, 3, [SDTCisVT<0, v8i8>, SDTCisVT<1, v8i8>,
                                           SDTCisVT<2, v8i8>, SDTCisVT<3, i32>]>;
def SPfaligndata : SDNode<"SPISD::FALIGNDATA", SDTSPfaligndata>;
def SDTSPfpmerge : SDTypeProfile<1, 2, [SDTCisVT<0, v8i8>, SDTCisVT<1, v4i8>,
                                        SDTCisVT<2, v4i8>]>;
def SPfpmerge : SDNode<"SPISD::FPMERGE", SDTSPfpmerge>;

let Predicates = [HasVIS] in
def : Pat<(SPfpmerge v4i8:$a, v4i8:$b), (FPMERGE $a, $b)>;

let Predicates = [HasVIS], usesCustomInserter = 1, hasNoSchedulingInfo = 1,
    Defs = [ASR19] in
def FALIGNDATA_OFF
    : Pseudo<(outs DFPRegs:$rd),
             (ins DFPRegs:$rs1, DFPRegs:$rs2, i32imm:$off), "",
             [(set v8i8:$rd, (SPfaligndata v8i8:$rs1, v8i8:$rs2,
                                           (i32 timm:$off)))]>;

let Predicates = [HasVIS2], usesCustomInserter = 1, hasNoSchedulingInfo = 1,
    Defs = [ASR19] in
def BSHUFFLE_MASK
    : Pseudo<(outs DFPRegs:$rd),
             (ins DFPRegs:$rs1, DFPRegs:$rs2, IntRegs:$mask), "",
             [(set v8i8:$rd, (SPbshuffle v8i8:$rs1, v8i8:$rs2, i32:$mask))]>;

// A partitioned compare, with one bit per element in an integer register.
def SDTSPvcmp : SDTypeProfile<1, 3, [SDTCisVT<0, i64>, SDTCisVec<1>,
                                     SDTCisSameAs<1, 2>, SDTCisVT<3, OtherVT>]>;
def SPvcmp : SDNode<"SPISD::VCMP", SDTSPvcmp>;

// An 8-byte vector load or store that is not 8-byte aligned.
def SDTSPloadunaligned : SDTypeProfile<1, 1, [SDTCisVT<0, v8i8>,
                                              SDTCisPtrTy<1>]>;
def SPloadunaligned : SDNode<"SPISD::LOAD_UNALIGNED", SDTSPloadunaligned,
                             [SDNPHasChain, SDNPMayLoad, SDNPMemOperand]>;
def SDTSPstoreunaligned : SDTypeProfile<0, 2, [SDTCisVT<0, v8i8>,
                                               SDTCisPtrTy<1>]>;
def SPstoreunaligned : SDNode<"SPISD::STORE_UNALIGNED", SDTSPstoreunaligned,
                              [SDNPHasChain, SDNPMayStore, SDNPMemOperand]>;

// Without the OSA 2017 misaligned loads and stores, a load is the two
// doublewords holding the first and last byte merged with faligndata, and a
// store is the value rotated with faligndata and two partial stores.
let usesCustomInserter = 1, hasNoSchedulingInfo = 1, Defs = [ASR19] in {
let mayLoad = 1 in
def LDUNALIGNED : Pseudo<(outs DFPRegs:$rd), (ins I64Regs:$ptr), "", []>;
let mayStore = 1 in
def STUNALIGNED : Pseudo<(outs), (ins DFPRegs:$val, I64Regs:$ptr), "", []>;
}
let Predicates = [HasVIS, Is64Bit] in {
def : Pat<(v8i8 (SPloadunaligned i64:$ptr)), (LDUNALIGNED $ptr)>;
def : Pat<(SPstoreunaligned v8i8:$val, i64:$ptr), (STUNALIGNED $val, $ptr)>;
}

let Predicates = [HasVIS, Is64Bit] in {
foreach P = [[v4i16, FCMPGT16, FCMPLE16, FCMPEQ16, FCMPNE16],
             [v2i32, FCMPGT32, FCMPLE32, FCMPEQ32, FCMPNE32]] in {
  defvar VT = P[0];
  def : Pat<(SPvcmp VT:$a, VT:$b, SETGT), (P[1] $a, $b)>;
  def : Pat<(SPvcmp VT:$a, VT:$b, SETLE), (P[2] $a, $b)>;
  def : Pat<(SPvcmp VT:$a, VT:$b, SETEQ), (P[3] $a, $b)>;
  def : Pat<(SPvcmp VT:$a, VT:$b, SETNE), (P[4] $a, $b)>;
}
}
let Predicates = [HasVIS3B, Is64Bit] in {
def : Pat<(SPvcmp v8i8:$a, v8i8:$b, SETUGT), (FPCMPUGT8 $a, $b)>;
def : Pat<(SPvcmp v8i8:$a, v8i8:$b, SETULE), (FPCMPULE8 $a, $b)>;
def : Pat<(SPvcmp v8i8:$a, v8i8:$b, SETEQ), (FPCMPUEQ8 $a, $b)>;
def : Pat<(SPvcmp v8i8:$a, v8i8:$b, SETNE), (FPCMPUNE8 $a, $b)>;
}

// Select bytes of two vectors by the bits of a partitioned compare, with
// cmask and bshuffle.
def SDTSPcmaskbshuffle
    : SDTypeProfile<1, 3, [SDTCisVT<0, v8i8>, SDTCisVT<1, i64>,
                           SDTCisVT<2, v8i8>, SDTCisVT<3, v8i8>]>;
def SPcmask8bshuffle : SDNode<"SPISD::CMASK8_BSHUFFLE", SDTSPcmaskbshuffle>;
def SPcmask16bshuffle : SDNode<"SPISD::CMASK16_BSHUFFLE", SDTSPcmaskbshuffle>;
def SPcmask32bshuffle : SDNode<"SPISD::CMASK32_BSHUFFLE", SDTSPcmaskbshuffle>;

let Predicates = [HasVIS3], usesCustomInserter = 1, hasNoSchedulingInfo = 1,
    Defs = [ASR19] in
foreach N = ["8", "16", "32"] in
def CMASK#N#_BSHUFFLE
    : Pseudo<(outs DFPRegs:$rd),
             (ins I64Regs:$mask, DFPRegs:$rs1, DFPRegs:$rs2), "",
             [(set v8i8:$rd, (!cast<SDNode>("SPcmask"#N#"bshuffle")
                                 i64:$mask, v8i8:$rs1, v8i8:$rs2))]>;

// fexpand of a v4i8: each byte zero-extended and shifted left by 4.
def SDTSPfexpand : SDTypeProfile<1, 1, [SDTCisVT<0, v4i16>, SDTCisVT<1, v4i8>]>;
def SPfexpand : SDNode<"SPISD::FEXPAND", SDTSPfexpand>;
let Predicates = [HasVIS] in
def : Pat<(SPfexpand v4i8:$a), (FEXPAND $a)>;

// Shifts by a vector and saturating add and subtract.
let Predicates = [HasVIS3] in {
def : Pat<(v4i16 (shl v4i16:$a, v4i16:$b)), (FSLL16 $a, $b)>;
def : Pat<(v4i16 (srl v4i16:$a, v4i16:$b)), (FSRL16 $a, $b)>;
def : Pat<(v4i16 (sra v4i16:$a, v4i16:$b)), (FSRA16 $a, $b)>;
def : Pat<(v4i16 (saddsat v4i16:$a, v4i16:$b)), (FPADDS16 $a, $b)>;
def : Pat<(v4i16 (ssubsat v4i16:$a, v4i16:$b)), (FPSUBS16 $a, $b)>;
def : Pat<(v2i16 (saddsat v2i16:$a, v2i16:$b)), (FPADDS16S $a, $b)>;
def : Pat<(v2i16 (ssubsat v2i16:$a, v2i16:$b)), (FPSUBS16S $a, $b)>;
}
let Predicates = [HasVIS3, Is64Bit] in {
def : Pat<(v2i32 (shl v2i32:$a, v2i32:$b)), (FSLL32 $a, $b)>;
def : Pat<(v2i32 (srl v2i32:$a, v2i32:$b)), (FSRL32 $a, $b)>;
def : Pat<(v2i32 (sra v2i32:$a, v2i32:$b)), (FSRA32 $a, $b)>;
def : Pat<(v2i32 (saddsat v2i32:$a, v2i32:$b)), (FPADDS32 $a, $b)>;
def : Pat<(v2i32 (ssubsat v2i32:$a, v2i32:$b)), (FPSUBS32 $a, $b)>;
}

// VIS4 arithmetic, minimum and maximum, and compares.
let Predicates = [HasVIS4] in {
def : Pat<(v8i8 (add v8i8:$a, v8i8:$b)), (FPADD8 $a, $b)>;
def : Pat<(v8i8 (sub v8i8:$a, v8i8:$b)), (FPSUB8 $a, $b)>;
def : Pat<(v8i8 (saddsat v8i8:$a, v8i8:$b)), (FPADDS8 $a, $b)>;
def : Pat<(v8i8 (ssubsat v8i8:$a, v8i8:$b)), (FPSUBS8 $a, $b)>;
def : Pat<(v8i8 (uaddsat v8i8:$a, v8i8:$b)), (FPADDUS8 $a, $b)>;
def : Pat<(v8i8 (usubsat v8i8:$a, v8i8:$b)), (FPSUBUS8 $a, $b)>;
def : Pat<(v4i16 (uaddsat v4i16:$a, v4i16:$b)), (FPADDUS16 $a, $b)>;
def : Pat<(v4i16 (usubsat v4i16:$a, v4i16:$b)), (FPSUBUS16 $a, $b)>;
foreach P = [[v8i8, FPMIN8, FPMAX8, FPMINU8, FPMAXU8],
             [v4i16, FPMIN16, FPMAX16, FPMINU16, FPMAXU16]] in {
  defvar VT = P[0];
  def : Pat<(VT (smin VT:$a, VT:$b)), (P[1] $a, $b)>;
  def : Pat<(VT (smax VT:$a, VT:$b)), (P[2] $a, $b)>;
  def : Pat<(VT (umin VT:$a, VT:$b)), (P[3] $a, $b)>;
  def : Pat<(VT (umax VT:$a, VT:$b)), (P[4] $a, $b)>;
}
}
let Predicates = [HasVIS4, Is64Bit] in {
def : Pat<(v2i32 (smin v2i32:$a, v2i32:$b)), (FPMIN32 $a, $b)>;
def : Pat<(v2i32 (smax v2i32:$a, v2i32:$b)), (FPMAX32 $a, $b)>;
def : Pat<(v2i32 (umin v2i32:$a, v2i32:$b)), (FPMINU32 $a, $b)>;
def : Pat<(v2i32 (umax v2i32:$a, v2i32:$b)), (FPMAXU32 $a, $b)>;
def : Pat<(SPvcmp v8i8:$a, v8i8:$b, SETGT), (FPCMPGT8 $a, $b)>;
def : Pat<(SPvcmp v8i8:$a, v8i8:$b, SETLE), (FPCMPLE8 $a, $b)>;
def : Pat<(SPvcmp v4i16:$a, v4i16:$b, SETUGT), (FPCMPUGT16 $a, $b)>;
def : Pat<(SPvcmp v4i16:$a, v4i16:$b, SETULE), (FPCMPULE16 $a, $b)>;
def : Pat<(SPvcmp v2i32:$a, v2i32:$b, SETUGT), (FPCMPUGT32 $a, $b)>;
def : Pat<(SPvcmp v2i32:$a, v2i32:$b, SETULE), (FPCMPULE32 $a, $b)>;
}

// VIS3 instruction patterns.
let Predicates = [HasVIS3] in {
// +/-0.5 immediate.
// This is needed to enable halving instructions.
// FIXME generalize this to arbitrary immediates.
// SET/MOVWTOS or SETX/MOVXTOD pair should let us materialize FP constants
// faster than constant pool loading.
def : Pat<(f32 fpimmhalf), (MOVWTOS (SETHIi 0x0FC000))>;
def : Pat<(f32 fpnegimmhalf), (MOVWTOS (SETHIi 0x2FC000))>;
def : Pat<(f64 fpimmhalf), (MOVXTOD (SLLXri (SETHIi 0x0FF800), 32))>;
def : Pat<(f64 fpnegimmhalf), (MOVXTOD (SLLXri (SETHIi 0x2FF800), 32))>;

def : Pat<(i64 (adde i64:$lhs, i64:$rhs)), (ADDXCCC $lhs, $rhs)>;

def : Pat<(i64 (mulhu i64:$lhs, i64:$rhs)), (UMULXHI $lhs, $rhs)>;
// Signed "MULXHI".
// Based on the formula presented in OSA2011 §7.140, but with bitops to select
// the values to be added.
// TODO: This expansion should probably be moved to DAG legalization phase.
def : Pat<(i64 (mulhs i64:$lhs, i64:$rhs)),
      (SUBrr (UMULXHI $lhs, $rhs),
             (ADDrr (ANDrr (SRAXri $lhs, 63), $rhs),
                    (ANDrr (SRAXri $rhs, 63), $lhs)))>;

def : Pat<(i64 (ctlz i64:$src)), (LZCNT $src)>;
def : Pat<(i64 (ctlz_zero_poison i64:$src)), (LZCNT $src)>;
// 32-bit LZCNT.
// The zero extension will leave us with 32 extra leading zeros,
// so we need to compensate for it.
// FIXME remove this when the codegen supports using 64-bit values directly
// in V8+ mode.
def : Pat<(i32 (ctlz i32:$src)), (ADDri (LZCNT (SRLri $src, 0)), (i32 -32))>;
def : Pat<(i32 (ctlz_zero_poison i32:$src)), (ADDri (LZCNT (SRLri $src, 0)), (i32 -32))>;

def : Pat<(i32 (bitconvert f32:$src)), (MOVSTOUW $src)>;
def : Pat<(i64 (zanyext (i32 (bitconvert f32:$src)))), (MOVSTOUW $src)>;
def : Pat<(i64 (sext (i32 (bitconvert f32:$src)))), (MOVSTOSW $src)>;
def : Pat<(f32 (bitconvert i32:$src)), (MOVWTOS $src)>;
def : Pat<(i64 (bitconvert f64:$src)), (MOVDTOX $src)>;
def : Pat<(f64 (bitconvert i64:$src)), (MOVXTOD $src)>;

// OP-then-neg FP operations.
// TODO handle equivalent patterns like `rs1*-rs2`.
def : Pat<(f32 (fneg (fadd f32:$rs1, f32:$rs2))), (FNADDS $rs1, $rs2)>;
def : Pat<(f64 (fneg (fadd f64:$rs1, f64:$rs2))), (FNADDD $rs1, $rs2)>;
def : Pat<(f32 (fneg (fmul f32:$rs1, f32:$rs2))), (FNMULS $rs1, $rs2)>;
def : Pat<(f64 (fneg (fmul f64:$rs1, f64:$rs2))), (FNMULD $rs1, $rs2)>;
def : Pat<(f64 (fneg (fmul (fpextend f32:$rs1), (fpextend f32:$rs2)))), (FNSMULD $rs1, $rs2)>;

// Op-then-halve FP operations.
def : Pat<(f32 (fmul (fadd f32:$rs1, f32:$rs2), fpimmhalf)), (FHADDS $rs1, $rs2)>;
def : Pat<(f64 (fmul (fadd f64:$rs1, f64:$rs2), fpimmhalf)), (FHADDD $rs1, $rs2)>;
def : Pat<(f32 (fmul (fsub f32:$rs1, f32:$rs2), fpimmhalf)), (FHSUBS $rs1, $rs2)>;
def : Pat<(f64 (fmul (fsub f64:$rs1, f64:$rs2), fpimmhalf)), (FHSUBD $rs1, $rs2)>;
def : Pat<(f32 (fmul (fadd f32:$rs1, f32:$rs2), fpnegimmhalf)), (FNHADDS $rs1, $rs2)>;
def : Pat<(f64 (fmul (fadd f64:$rs1, f64:$rs2), fpnegimmhalf)), (FNHADDD $rs1, $rs2)>;
} // Predicates = [HasVIS3]

// Intrinsics.
let Predicates = [HasVIS, Is64Bit] in {
let usesCustomInserter = 1, hasNoSchedulingInfo = 1, Defs = [ASR19],
    hasSideEffects = 1 in
def WRGSR : Pseudo<(outs), (ins I64Regs:$val), "",
                   [(int_sparc_vis_write_gsr i64:$val)]>;
def : Pat<(i64 (int_sparc_vis_read_gsr)), (RDASR ASR19)>;

def : Pat<(int_sparc_vis_alignaddr iPTR:$p, i64:$o), (ALIGNADDR $p, $o)>;
def : Pat<(int_sparc_vis_alignaddrl iPTR:$p, i64:$o), (ALIGNADDRL $p, $o)>;

foreach N = ["8", "8l", "16", "16l", "32", "32l"] in
def : Pat<(!cast<Intrinsic>("int_sparc_vis_edge" # N) iPTR:$a, iPTR:$b),
          (!cast<Instruction>("EDGE" # !toupper(N)) $a, $b)>;
foreach N = ["8", "16", "32"] in
def : Pat<(!cast<Intrinsic>("int_sparc_vis_array" # N) i64:$a, i64:$b),
          (!cast<Instruction>("ARRAY" # N) $a, $b)>;
foreach C = ["le", "ne", "gt", "eq"] in {
  def : Pat<(!cast<Intrinsic>("int_sparc_vis_fcmp" # C # "16") v4i16:$a, v4i16:$b),
            (!cast<Instruction>("FCMP" # !toupper(C) # "16") $a, $b)>;
  def : Pat<(!cast<Intrinsic>("int_sparc_vis_fcmp" # C # "32") v2i32:$a, v2i32:$b),
            (!cast<Instruction>("FCMP" # !toupper(C) # "32") $a, $b)>;
}
}

let Predicates = [HasVIS] in {
def : Pat<(v8i8 (int_sparc_vis_faligndata v8i8:$a, v8i8:$b)),
          (FALIGNADATA $a, $b)>;
def : Pat<(v4i8 (int_sparc_vis_fpack16 v4i16:$a)), (FPACK16 $a)>;
def : Pat<(v8i8 (int_sparc_vis_fpack32 v2i32:$a, v8i8:$b)), (FPACK32 $a, $b)>;
def : Pat<(v2i16 (int_sparc_vis_fpackfix v2i32:$a)), (FPACKFIX $a)>;
def : Pat<(v4i16 (int_sparc_vis_fmul8x16 v4i8:$a, v4i16:$b)),
          (FMUL8X16 $a, $b)>;
def : Pat<(v4i16 (int_sparc_vis_fmul8x16au v4i8:$a, v2i16:$b)),
          (FMUL8X16AU $a, $b)>;
def : Pat<(v4i16 (int_sparc_vis_fmul8x16al v4i8:$a, v2i16:$b)),
          (FMUL8X16AL $a, $b)>;
def : Pat<(v4i16 (int_sparc_vis_fmul8sux16 v8i8:$a, v4i16:$b)),
          (FMUL8SUX16 $a, $b)>;
def : Pat<(v4i16 (int_sparc_vis_fmul8ulx16 v8i8:$a, v4i16:$b)),
          (FMUL8ULX16 $a, $b)>;
def : Pat<(v2i32 (int_sparc_vis_fmuld8sux16 v4i8:$a, v2i16:$b)),
          (FMULD8SUX16 $a, $b)>;
def : Pat<(v2i32 (int_sparc_vis_fmuld8ulx16 v4i8:$a, v2i16:$b)),
          (FMULD8ULX16 $a, $b)>;
def : Pat<(f64 (int_sparc_vis_pdist v8i8:$a, v8i8:$b, f64:$acc)),
          (PDISTacc $a, $b, $acc)>;
}

let Predicates = [HasVIS2, Is64Bit] in {
def : Pat<(int_sparc_vis_bmask i64:$a, i64:$b), (BMASK $a, $b)>;
foreach N = ["8n", "8ln", "16n", "16ln", "32n", "32ln"] in
def : Pat<(!cast<Intrinsic>("int_sparc_vis_edge" # N) iPTR:$a, iPTR:$b),
          (!cast<Instruction>("EDGE" # !toupper(N)) $a, $b)>;
}
let Predicates = [HasVIS2] in
def : Pat<(v8i8 (int_sparc_vis_bshuffle v8i8:$a, v8i8:$b)), (BSHUFFLE $a, $b)>;

let Predicates = [HasVIS3] in {
def : Pat<(v4i16 (int_sparc_vis_fchksm16 v4i16:$a, v4i16:$b)),
          (FCHKSM16 $a, $b)>;
def : Pat<(v4i16 (int_sparc_vis_fmean16 v4i16:$a, v4i16:$b)), (FMEAN16 $a, $b)>;
foreach S = ["sll", "slas", "srl", "sra"] in {
  def : Pat<(v4i16 (!cast<Intrinsic>("int_sparc_vis_f" # S # "16")
                        v4i16:$a, v4i16:$b)),
            (!cast<Instruction>("F" # !toupper(S) # "16") $a, $b)>;
  def : Pat<(v2i32 (!cast<Intrinsic>("int_sparc_vis_f" # S # "32")
                        v2i32:$a, v2i32:$b)),
            (!cast<Instruction>("F" # !toupper(S) # "32") $a, $b)>;
}
def : Pat<(f32 (int_sparc_vis_fhadds f32:$a, f32:$b)), (FHADDS $a, $b)>;
def : Pat<(f64 (int_sparc_vis_fhaddd f64:$a, f64:$b)), (FHADDD $a, $b)>;
def : Pat<(f32 (int_sparc_vis_fhsubs f32:$a, f32:$b)), (FHSUBS $a, $b)>;
def : Pat<(f64 (int_sparc_vis_fhsubd f64:$a, f64:$b)), (FHSUBD $a, $b)>;
def : Pat<(f32 (int_sparc_vis_fnhadds f32:$a, f32:$b)), (FNHADDS $a, $b)>;
def : Pat<(f64 (int_sparc_vis_fnhaddd f64:$a, f64:$b)), (FNHADDD $a, $b)>;
}
let Predicates = [HasVIS3, Is64Bit] in {
foreach N = ["8", "16", "32"] in
def : Pat<(!cast<Intrinsic>("int_sparc_vis_cmask" # N) i64:$m),
          (!cast<Instruction>("CMASK" # N) $m)>;
def : Pat<(int_sparc_vis_pdistn v8i8:$a, v8i8:$b), (PDISTN $a, $b)>;
def : Pat<(int_sparc_vis_umulxhi i64:$a, i64:$b), (UMULXHI $a, $b)>;
def : Pat<(int_sparc_vis_xmulx i64:$a, i64:$b), (XMULX $a, $b)>;
def : Pat<(int_sparc_vis_xmulxhi i64:$a, i64:$b), (XMULXHI $a, $b)>;
}

let Predicates = [HasVIS3B, Is64Bit] in {
def : Pat<(int_sparc_vis_fucmple8 v8i8:$a, v8i8:$b), (FPCMPULE8 $a, $b)>;
def : Pat<(int_sparc_vis_fucmpne8 v8i8:$a, v8i8:$b), (FPCMPUNE8 $a, $b)>;
def : Pat<(int_sparc_vis_fucmpgt8 v8i8:$a, v8i8:$b), (FPCMPUGT8 $a, $b)>;
def : Pat<(int_sparc_vis_fucmpeq8 v8i8:$a, v8i8:$b), (FPCMPUEQ8 $a, $b)>;
}

let Predicates = [HasVIS4, Is64Bit] in {
def : Pat<(int_sparc_vis_fpcmple8 v8i8:$a, v8i8:$b), (FPCMPLE8 $a, $b)>;
def : Pat<(int_sparc_vis_fpcmpgt8 v8i8:$a, v8i8:$b), (FPCMPGT8 $a, $b)>;
def : Pat<(int_sparc_vis_fpcmpule16 v4i16:$a, v4i16:$b), (FPCMPULE16 $a, $b)>;
def : Pat<(int_sparc_vis_fpcmpugt16 v4i16:$a, v4i16:$b), (FPCMPUGT16 $a, $b)>;
def : Pat<(int_sparc_vis_fpcmpule32 v2i32:$a, v2i32:$b), (FPCMPULE32 $a, $b)>;
def : Pat<(int_sparc_vis_fpcmpugt32 v2i32:$a, v2i32:$b), (FPCMPUGT32 $a, $b)>;
}
