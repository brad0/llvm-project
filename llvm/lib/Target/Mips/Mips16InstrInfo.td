//===- Mips16InstrInfo.td - Target Description for Mips16  -*- tablegen -*-=//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file describes Mips16 instructions.
//
//===----------------------------------------------------------------------===//
//
//
// Mips Address
//
def addr16 : ComplexPattern<iPTR, 2, "selectAddr16", [frameindex]>;
def addr16sp : ComplexPattern<iPTR, 2, "selectAddr16SP", [frameindex]>;

//===----------------------------------------------------------------------===//
// Operands
//===----------------------------------------------------------------------===//

// $2-$7, $16 and $17. A subclass of any GPR, so that move ry, r32 is tried
// before move r32, rz.
def CPU16AsmOperand : MipsAsmRegOperand {
  let Name = "CPU16AsmReg";
  let PredicateMethod = "isMM16AsmReg";
  let RenderMethod = "addGPRMM16AsmRegOperands";
  let SuperClasses = [GPR32AsmOperand];
}
def CPU16RegsOpnd : RegisterOperand<CPU16Regs> {
  let ParserMatchClass = CPU16AsmOperand;
}

// The rx of the extended addiu ry, rx, imm. CodeGen may use $sp, which the
// code emitter turns into addiu ry, $sp, imm; the assembler takes the CPU16
// registers only.
def CPU16RegsPlusSPOpnd : RegisterOperand<CPU16RegsPlusSP> {
  let ParserMatchClass = CPU16AsmOperand;
  let DecoderMethod = "DecodeCPU16RegsRegisterClass";
}

// The $sp base of the extended SP-relative lw, sw and addiu. It is not
// encoded. CodeGen may use another base, which the code emitter turns into
// the general form.
def SPBase16Opnd : RegisterOperand<CPU16RegsPlusSP> {
  let ParserMatchClass = MemBaseSPAsmOperand;
  let DecoderMethod = "DecodeFixedPtrRegister<29>";
}

// Immediates. The 16-bit instructions take constants only, so that an
// operand with a symbol selects the extended instruction. The extended
// instructions take a 16-bit immediate (simm16, uimm16) or an expression with
// a relocation operator.

// The immediate of the 16-bit addiu $sp, imm is in doublewords.
def simm11_lsl3_mips16 : Operand<i32> {
  let EncoderMethod = "getMips16SImm8Lsl3Value";
  let DecoderMethod = "DecodeSImmWithOffsetAndScale<8, 0, 8>";
  let ParserMatchClass = ConstantSImm8Lsl3AsmOperandClass;
}

// The word-scaled immediate of the 16-bit addiu rx, $sp/$pc, imm.
def uimm8_lsl2_mips16 : Operand<i32> {
  let EncoderMethod = "getScaledImmOpValue<2>";
  let DecoderMethod = "DecodeUImmWithOffsetAndScale<8, 0, 4>";
  let ParserMatchClass = ConstantUImm8Lsl2AsmOperandClass;
}

// The shift amount of the 16-bit shifts: 1 to 8, with 8 encoded as 0.
def uimm3_shift_mips16 : Operand<i32> {
  let EncoderMethod = "getUImm3Mod8Encoding";
  let DecoderMethod = "DecodePOOL16BEncodedField";
  let ParserMatchClass = ConstantUImm3Plus1AsmOperandClass;
}

// Memory offsets. The extended loads and stores take a 16-bit offset or an
// expression with a relocation operator.
def Mips16SImmOffset16AsmOperand : AsmOperandClass {
  let ParserMethod = "parseMemOffsetOperand";
  let Name = "Mips16SImmOffset16";
  let SuperClasses = [SImmPtrAsmOperand];
  let RenderMethod = "addImmOperands";
  let PredicateMethod = "isSImm<16>";
  let DiagnosticType = "MemSImm16";
}
def mem16_simm16 : Operand<i32> {
  let ParserMatchClass = Mips16SImmOffset16AsmOperand;
  let DecoderMethod = "DecodeSImmWithOffsetAndScale<16>";
  let OperandType = "OPERAND_MEMORY";
}

// The 16-bit loads and stores take an unsigned 5-bit (8-bit for the
// SP-relative forms) offset in units of the access size.
class Mips16UImmOffsetAsmOperand<int Bits, int Shift> : AsmOperandClass {
  let ParserMethod = "parseMemOffsetOperand";
  let Name = "Mips16UImmOffset" # Bits # "_" # Shift;
  let SuperClasses = [Mips16SImmOffset16AsmOperand];
  let RenderMethod = "addImmOperands";
  let PredicateMethod = "isScaledUImm<" # Bits # ", " # Shift # ">";
  let DiagnosticType = !if(!eq(Shift, 0), "MemUImm" # Bits,
                           "MemUImm" # Bits # "Lsl" # Shift);
}
class Mips16UImmOffset<int Bits, int Shift> : Operand<i32> {
  let EncoderMethod = "getScaledImmOpValue<" # Shift # ">";
  let DecoderMethod = "DecodeUImmWithOffsetAndScale<" # Bits # ", 0, " #
                      !shl(1, Shift) # ">";
  let ParserMatchClass = Mips16UImmOffsetAsmOperand<Bits, Shift>;
  let OperandType = "OPERAND_MEMORY";
}
def mem16_uimm5 : Mips16UImmOffset<5, 0>;
def mem16_uimm5_lsl1 : Mips16UImmOffset<5, 1>;
def mem16_uimm5_lsl2 : Mips16UImmOffset<5, 2>;
def mem16_uimm8_lsl2 : Mips16UImmOffset<8, 2>;

// The PC-relative operand of lw rx, sym: an 8-bit word offset in the 16-bit
// instruction and a 16-bit byte offset in the extended one. It is parsed like
// a memory offset since lw rx, offset($pc) is the same instruction. A symbol
// matches the 16-bit form, which is relaxed if needed.
def Mips16PCRel16AsmOperand : AsmOperandClass {
  let ParserMethod = "parseMemOffsetOperand";
  let Name = "Mips16PCRel16";
  let RenderMethod = "addImmOperands";
  let PredicateMethod = "isSImm<16>";
  let DiagnosticType = "SImm16";
}
def Mips16PCRel8S2AsmOperand : AsmOperandClass {
  let ParserMethod = "parseMemOffsetOperand";
  let Name = "Mips16PCRel8S2";
  let SuperClasses = [Mips16PCRel16AsmOperand];
  let RenderMethod = "addImmOperands";
  let PredicateMethod = "isMips16ShortPCRel";
  let DiagnosticType = "UImm8_Lsl2";
}
def pcrel8_s2_mips16 : Operand<i32> {
  let EncoderMethod = "getMips16PCRel8S2OpValue";
  let DecoderMethod = "DecodeUImmWithOffsetAndScale<8, 0, 4>";
  let ParserMatchClass = Mips16PCRel8S2AsmOperand;
}
def pcrel16 : Operand<i32> {
  let EncoderMethod = "getMips16PCRel16OpValue";
  let DecoderMethod = "DecodeSImmWithOffsetAndScale<16>";
  let ParserMatchClass = Mips16PCRel16AsmOperand;
}
// The same for addiu rx, $pc, imm, which is not parsed as a memory offset.
def Mips16PCRel16ImmAsmOperand : AsmOperandClass {
  let Name = "Mips16PCRel16Imm";
  let RenderMethod = "addImmOperands";
  let PredicateMethod = "isSImm<16>";
  let DiagnosticType = "SImm16";
}
def Mips16PCRel8S2ImmAsmOperand : AsmOperandClass {
  let Name = "Mips16PCRel8S2Imm";
  let SuperClasses = [Mips16PCRel16ImmAsmOperand];
  let RenderMethod = "addImmOperands";
  let PredicateMethod = "isMips16ShortPCRel";
  let DiagnosticType = "UImm8_Lsl2";
}
def pcrel8_s2_imm_mips16 : Operand<i32> {
  let EncoderMethod = "getMips16PCRel8S2OpValue";
  let DecoderMethod = "DecodeUImmWithOffsetAndScale<8, 0, 4>";
  let ParserMatchClass = Mips16PCRel8S2ImmAsmOperand;
}
def pcrel16_imm_mips16 : Operand<i32> {
  let EncoderMethod = "getMips16PCRel16OpValue";
  let DecoderMethod = "DecodeSImmWithOffsetAndScale<16>";
  let ParserMatchClass = Mips16PCRel16ImmAsmOperand;
}

// Branch targets: an 11-bit (b) or 8-bit halfword offset from the next
// instruction, or a 16-bit one in the extended branches. An immediate is a
// byte offset. A symbol matches the 16-bit branch, which is relaxed if needed.
class Mips16BrTargetAsmOperand<int Bits, list<AsmOperandClass> Supers>
    : AsmOperandClass {
  let Name = "Mips16BrTarget" # Bits;
  let ParserMethod = "parseJumpTarget";
  let SuperClasses = Supers;
  let RenderMethod = "addImmOperands";
  let PredicateMethod = !if(!eq(Bits, 16), "isScaledSImm<16, 1>",
                            "isMips16ShortBrTarget<" # Bits # ">");
  let DiagnosticType = "Mips16BrTarget" # Bits;
}
def Mips16BrTarget16AsmOperand : Mips16BrTargetAsmOperand<16, []>;
def Mips16BrTarget11AsmOperand
    : Mips16BrTargetAsmOperand<11, [Mips16BrTarget16AsmOperand]>;
def Mips16BrTarget8AsmOperand
    : Mips16BrTargetAsmOperand<8, [Mips16BrTarget16AsmOperand]>;

class BrTargetMips16<int Bits> : Operand<OtherVT> {
  let EncoderMethod = "getMips16BranchTarget" # Bits # "OpValue";
  let DecoderMethod = "DecodeMips16BranchTarget<" # Bits # ">";
  let OperandType = "OPERAND_PCREL";
  let PrintMethod = "printBranchOperand";
  let ParserMatchClass =
      !cast<AsmOperandClass>("Mips16BrTarget" # Bits # "AsmOperand");
}
def brtarget11_mips16 : BrTargetMips16<11>;
def brtarget8_mips16 : BrTargetMips16<8>;
def brtarget16_mips16 : BrTargetMips16<16>;

// The target of jal and jalx.
def jmptarget_mips16 : Operand<OtherVT> {
  let EncoderMethod = "getMips16JumpTargetOpValue";
  let DecoderMethod = "DecodeMips16JumpTarget";
  let OperandNamespace = "MipsII";
  let OperandType = "OPERAND_JUMP_TARGET";
  let ParserMatchClass = MipsJumpTargetAsmOperand;
  let PrintMethod = "printJumpOperand";
}

//
// I-type instruction format
//
// this is only used by bimm. the actual assembly value is a 12 bit signed
// number
//
class FI16_ins<bits<5> op, string asmstr>:
  FI16<op, (outs), (ins brtarget11_mips16:$imm11),
            !strconcat(asmstr, "\t$imm11"), []>;

//
//
// I8 instruction format
//

class FI816_ins<bits<3> _func, string asmstr>:
  FI816<_func, (outs), (ins brtarget8_mips16:$imm8),
        !strconcat(asmstr, "\t$imm8"), []>;

class FI816_SP_ins<bits<3> _func, string asmstr>:
  FI816<_func, (outs), (ins simm11_lsl3_mips16:$imm8),
        !strconcat(asmstr, "\t$$sp, $imm8"), []>;

//
// RI instruction format
//


class FRI16_ins<bits<5> op, string asmstr, Operand Od>:
  FRI16<op, (outs CPU16RegsOpnd:$rx), (ins Od:$imm8),
        !strconcat(asmstr, "\t$rx, $imm8"), []>;

class FRI16_TCP_ins<bits<5> _op, string asmstr>:
  FRI16<_op, (outs CPU16RegsOpnd:$rx), (ins pcrel8_s2_mips16:$imm8),
            !strconcat(asmstr, "\t$rx, $imm8"), []>;

class FRI16R_ins<bits<5> op, string asmstr>:
  FRI16<op, (outs), (ins CPU16RegsOpnd:$rx, uimm8:$imm8),
        !strconcat(asmstr, "\t$rx, $imm8"), []>;

class F2RI16_ins<bits<5> _op, string asmstr>:
  FRI16<_op, (outs CPU16RegsOpnd:$rx),
        (ins CPU16RegsOpnd:$rx_, simm8:$imm8),
        !strconcat(asmstr, "\t$rx, $imm8"), []> {
  let Constraints = "$rx_ = $rx";
}

class FRI16_B_ins<bits<5> _op, string asmstr>:
  FRI16<_op, (outs), (ins CPU16RegsOpnd:$rx, brtarget8_mips16:$imm8),
        !strconcat(asmstr, "\t$rx, $imm8"), []>;
//
// Compare a register and immediate and place result in CC
// Implicit use of T8
//
// EXT-CCRR Instruction format
//
class FEXT_CCRXI16_ins<string asmstr>:
  MipsPseudo16<(outs CPU16Regs:$cc), (ins CPU16Regs:$rx, simm16:$imm),
               !strconcat(asmstr, "\t$rx, $imm\n\tmove\t$cc, $$t8"), []> {
  let isCodeGenOnly=1;
  let usesCustomInserter = 1;
}

// JAL and JALX instruction format
//
class FJAL16_ins<bits<1> _X, string asmstr>:
  FJAL16<_X, (outs), (ins uimm26:$imm26),
         !strconcat(asmstr, "\t$imm26\n\tnop"),[]>  {
  let isCodeGenOnly=1;
  let Size=6;
}

class FJALB16_ins<bits<1> _X, string asmstr>:
  FJAL16<_X, (outs), (ins uimm26:$imm26),
         !strconcat(asmstr, "\t$imm26\t# branch\n\tnop"),[]>  {
  let isCodeGenOnly=1;
  let Size=6;
}

//
// EXT-I instruction format
//
class FEXT_I16_ins<bits<5> eop, string asmstr> :
  FEXT_I16<eop, (outs), (ins brtarget16_mips16:$imm16),
           !strconcat(asmstr, "\t$imm16"),[]>;

//
// EXT-I8 instruction format
//

class FEXT_I816_ins_base<bits<3> _func, string asmstr,
                         string asmstr2>:
  FEXT_I816<_func, (outs), (ins simm16:$imm16),
            !strconcat(asmstr, asmstr2), []>;

class FEXT_I816_ins<bits<3> _func, string asmstr>:
  FEXT_I816<_func, (outs), (ins brtarget16_mips16:$imm16),
            !strconcat(asmstr, "\t$imm16"), []>;

class FEXT_I816_SP_ins<bits<3> _func, string asmstr>:
      FEXT_I816_ins_base<_func, asmstr, "\t$$sp, $imm16">;

//
// Assembler formats in alphabetical order.
// Natural and pseudos are mixed together.
//
// Compare two registers and place result in CC
// Implicit use of T8
//
// CC-RR Instruction format
//
class FCCRR16_ins<string asmstr> :
  MipsPseudo16<(outs CPU16Regs:$cc), (ins CPU16Regs:$rx, CPU16Regs:$ry),
               !strconcat(asmstr, "\t$rx, $ry\n\tmove\t$cc, $$t8"), []> {
  let isCodeGenOnly=1;
  let usesCustomInserter = 1;
}

//
// EXT-RI instruction format
//

class FEXT_RI16_ins<bits<5> _op, string asmstr, Operand Od>:
  FEXT_RI16<_op, (outs CPU16RegsOpnd:$rx), (ins Od:$imm16),
                  !strconcat(asmstr, "\t$rx, $imm16"), []>;

class FEXT_RI16R_ins<bits<5> _op, string asmstr, Operand Od>:
  FEXT_RI16<_op, (outs ), (ins CPU16RegsOpnd:$rx, Od:$imm16),
                  !strconcat(asmstr, "\t$rx, $imm16"), []>;

class FEXT_RI16_PC_ins<bits<5> _op, string asmstr>:
  FEXT_RI16<_op, (outs CPU16RegsOpnd:$rx), (ins pcrel16_imm_mips16:$imm16),
            !strconcat(asmstr, "\t$rx, $$pc, $imm16"), []>;

class FEXT_RI16_B_ins<bits<5> _op, string asmstr>:
  FEXT_RI16<_op, (outs), (ins CPU16RegsOpnd:$rx, brtarget16_mips16:$imm16),
            !strconcat(asmstr, "\t$rx, $imm16"), []>;

class FEXT_RI16_TCP_ins<bits<5> _op, string asmstr>:
  FEXT_RI16<_op, (outs CPU16RegsOpnd:$rx), (ins pcrel16:$imm16),
            !strconcat(asmstr, "\t$rx, $imm16"), []>;

class FEXT_2RI16_ins<bits<5> _op, string asmstr>:
  FEXT_RI16<_op, (outs CPU16RegsOpnd:$rx),
            (ins CPU16RegsOpnd:$rx_, simm16:$imm16),
            !strconcat(asmstr, "\t$rx, $imm16"), []> {
  let Constraints = "$rx_ = $rx";
}

//
// RRI instruction format
//
class FRRI16_mem_ins<bits<5> op, string asmstr, Operand Off>:
  FRRI16<op, (outs CPU16RegsOpnd:$ry), (ins CPU16RegsOpnd:$rx, Off:$imm5),
         !strconcat(asmstr, "\t$ry, ${imm5}(${rx})"), []>;

class FRRI16_mem2_ins<bits<5> op, string asmstr, Operand Off>:
  FRRI16<op, (outs),
         (ins CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx, Off:$imm5),
         !strconcat(asmstr, "\t$ry, ${imm5}(${rx})"), []>;

//
// SHIFT instruction format
//
class FSHIFT16_ins<bits<2> _f, string asmstr>:
  FSHIFT16<_f, (outs CPU16RegsOpnd:$rx),
           (ins CPU16RegsOpnd:$ry, uimm3_shift_mips16:$sa),
           !strconcat(asmstr, "\t$rx, $ry, $sa"), []>;

//
// EXT-RRI instruction format
//

class FEXT_RRI16_mem_ins<bits<5> op, string asmstr>:
  FEXT_RRI16<op, (outs CPU16RegsOpnd:$ry),
            (ins CPU16RegsOpnd:$rx, mem16_simm16:$imm16),
            !strconcat(asmstr, "\t$ry, ${imm16}(${rx})"), []>;

// EXT-RI forms of lw/sw rx, offset(sp) and addiu rx, sp, imm. The base is
// not encoded; the code emitter switches to the EXT-RRI or EXT-RRI-A form
// when the base is not $sp.
class FEXT_RI16_SP_mem_ins<bits<5> op, string asmstr>:
  FEXT_RI16<op, (outs CPU16RegsOpnd:$rx),
            (ins SPBase16Opnd:$base, mem16_simm16:$imm16),
            !strconcat(asmstr, "\t$rx, ${imm16}(${base})"), []> {
  bits<0> base;
}

class FEXT_RI16_SP_mem2_ins<bits<5> op, string asmstr>:
  FEXT_RI16<op, (outs),
            (ins CPU16RegsOpnd:$rx, SPBase16Opnd:$base, mem16_simm16:$imm16),
            !strconcat(asmstr, "\t$rx, ${imm16}(${base})"), []> {
  bits<0> base;
}

class FEXT_RRI16_mem2_ins<bits<5> op, string asmstr>:
  FEXT_RRI16<op, (outs),
            (ins CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx, mem16_simm16:$imm16),
            !strconcat(asmstr, "\t$ry, ${imm16}(${rx})"), []>;

//
//
// EXT-RRI-A instruction format
//

class FEXT_RRI_A16_mem_ins<bits<1> op, string asmstr>:
  FEXT_RRI_A16<op, (outs CPU16RegsOpnd:$ry),
              (ins CPU16RegsPlusSPOpnd:$rx, simm15:$imm15),
              !strconcat(asmstr, "\t$ry, $rx, $imm15"), []>;

//
// EXT-SHIFT instruction format
//
class FEXT_SHIFT16_ins<bits<2> _f, string asmstr>:
  FEXT_SHIFT16<_f, (outs CPU16RegsOpnd:$rx),
               (ins CPU16RegsOpnd:$ry, uimm5:$sa6),
               !strconcat(asmstr, "\t$rx, $ry, $sa6"), []>;

//
// EXT-T8I8
//
class FEXT_T8I816_ins<string asmstr, string asmstr2>:
  MipsPseudo16<(outs),
               (ins CPU16Regs:$rx, CPU16Regs:$ry, brtarget:$imm),
               !strconcat(asmstr2, !strconcat("\t$rx, $ry\n\t",
               !strconcat(asmstr, "\t$imm"))),[]> {
  let isCodeGenOnly=1;
  let usesCustomInserter = 1;
}

//
// EXT-T8I8I
//
class FEXT_T8I8I16_ins<string asmstr, string asmstr2>:
  MipsPseudo16<(outs),
               (ins CPU16Regs:$rx, simm16:$imm, brtarget:$targ),
               !strconcat(asmstr2, !strconcat("\t$rx, $imm\n\t",
               !strconcat(asmstr, "\t$targ"))), []> {
  let isCodeGenOnly=1;
  let usesCustomInserter = 1;
}
//


//
// I8_MOVR32 instruction format (used only by the MOVR32 instructio
//
class FI8_MOVR3216_ins<string asmstr>:
       FI8_MOVR3216<(outs CPU16RegsOpnd:$ry), (ins GPR32Opnd:$r32),
       !strconcat(asmstr,  "\t$ry, $r32"), []>;

//
// I8_MOV32R instruction format (used only by MOV32R instruction)
//

class FI8_MOV32R16_ins<string asmstr>:
  FI8_MOV32R16<(outs GPR32Opnd:$r32), (ins CPU16RegsOpnd:$rz),
               !strconcat(asmstr,  "\t$r32, $rz"), []>;

//
// This are pseudo formats for multiply
// This first one can be changed to non-pseudo now.
//
// MULT
//
class FMULT16_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs), (ins CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry),
        !strconcat(asmstr, "\t$rx, $ry"), []>;

//
// MULT-LO
//
class FMULT16_LO_ins<string asmstr> :
  MipsPseudo16<(outs CPU16Regs:$rz), (ins CPU16Regs:$rx, CPU16Regs:$ry),
               !strconcat(asmstr, "\t$rx, $ry\n\tmflo\t$rz"), []> {
  let isCodeGenOnly=1;
}

//
// RR-type instruction format
//

class FRR16_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs CPU16RegsOpnd:$rx), (ins CPU16RegsOpnd:$ry),
        !strconcat(asmstr, "\t$rx, $ry"), []>;

class FRRBreak16_ins<bits<5> f, string asmstr> :
  FRRBreak16<(outs), (ins uimm6:$Code),
             !strconcat(asmstr, "\t$Code"), []> {
  let funct = f;
}

class FRR16R_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs), (ins CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry),
        !strconcat(asmstr, "\t$rx, $ry"), []>;

class FRRTR16_ins<string asmstr> :
  MipsPseudo16<(outs CPU16Regs:$rz), (ins CPU16Regs:$rx, CPU16Regs:$ry),
               !strconcat(asmstr, "\t$rx, $ry\n\tmove\t$rz, $$t8"), []> ;

//
// maybe refactor but need a $zero as a dummy first parameter
//
class FRR16_div_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs ), (ins CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry),
        !strconcat(asmstr, "\t$$zero, $rx, $ry"), []> ;

class FUnaryRR16_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs CPU16RegsOpnd:$rx), (ins CPU16RegsOpnd:$ry),
        !strconcat(asmstr, "\t$rx, $ry"), []> ;


class FRR16_M_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs CPU16RegsOpnd:$rx), (ins),
        !strconcat(asmstr, "\t$rx"), []>;

class FRxRxRy16_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs CPU16RegsOpnd:$rz),
        (ins CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry),
            !strconcat(asmstr, "\t$rz, $ry"),
            []> {
  let Constraints = "$rx = $rz";
}

// sllv, srav and srlv shift ry by the amount in rx and write ry.
class FRyRyRx16_ins<bits<5> f, string asmstr> :
  FRR16<f, (outs CPU16RegsOpnd:$rz),
        (ins CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx),
            !strconcat(asmstr, "\t$rz, $rx"),
            []> {
  let Constraints = "$ry = $rz";
}

let rx=0 in
class FRR16_JALRC_RA_only_ins<bits<1> nd_, bits<1> l_,
                              string asmstr>:
  FRR16_JALRC<nd_, l_, 1, (outs), (ins), !strconcat(asmstr, "\t$$ra"),
              []> ;


class FRR16_JALRC_ins<bits<1> nd, bits<1> l, bits<1> ra,
                      string asmstr>:
  FRR16_JALRC<nd, l, ra, (outs), (ins CPU16RegsOpnd:$rx),
              !strconcat(asmstr, "\t$rx"), []> ;

class FRR_SF16_ins
  <bits<5> _funct, bits<3> _subfunc,
    string asmstr>:
  FRR_SF16<_funct, _subfunc, (outs CPU16RegsOpnd:$rx),
           (ins CPU16RegsOpnd:$rx_),
           !strconcat(asmstr, "\t$rx"),
           []> {
  let Constraints = "$rx_ = $rx";
  }
//
// RRR-type instruction format
//

class FRRR16_ins<bits<2> _f, string asmstr> :
  FRRR16<_f, (outs CPU16RegsOpnd:$rz),
         (ins CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry),
         !strconcat(asmstr, "\t$rz, $rx, $ry"), []>;

//
// These Sel patterns support the generation of conditional move
// pseudo instructions.
//
// The nomenclature uses the components making up the pseudo and may
// be a bit counter intuitive when compared with the end result we seek.
// For example using a bqez in the example directly below results in the
// conditional move being done if the tested register is not zero.
// I considered in easier to check by keeping the pseudo consistent with
// it's components but it could have been done differently.
//
// The simplest case is when can test and operand directly and do the
// conditional move based on a simple mips16 conditional
//  branch instruction.
// for example:
// if $op == beqz or bnez:
//
// $op1 $rt, .+4
// move $rd, $rs
//
// if $op == beqz, then if $rt != 0, then the conditional assignment
// $rd = $rs is done.

// if $op == bnez, then if $rt == 0, then the conditional assignment
// $rd = $rs is done.
//
// So this pseudo class only has one operand, i.e. op
//
class Sel<string op>:
  MipsPseudo16<(outs CPU16Regs:$rd_), (ins CPU16Regs:$rd, CPU16Regs:$rs,
               CPU16Regs:$rt),
               !strconcat(op, "\t$rt, .+4\n\t\n\tmove $rd, $rs"), []> {
  //let isCodeGenOnly=1;
  let Constraints = "$rd = $rd_";
  let usesCustomInserter = 1;
}

//
// The next two instruction classes allow for an operand which tests
// two operands and returns a value in register T8 and
//then does a conditional branch based on the value of T8
//

// op2 can be cmpi or slti/sltiu
// op1 can bteqz or btnez
// the operands for op2 are a register and a signed constant
//
// $op2 $t, $imm  ;test register t and branch conditionally
// $op1 .+4       ;op1 is a conditional branch
// move $rd, $rs
//
//
class SeliT<string op1, string op2>:
  MipsPseudo16<(outs CPU16Regs:$rd_), (ins CPU16Regs:$rd, CPU16Regs:$rs,
                                       CPU16Regs:$rl, simm16:$imm),
               !strconcat(op2,
               !strconcat("\t$rl, $imm\n\t",
               !strconcat(op1, "\t.+4\n\tmove $rd, $rs"))), []> {
  let isCodeGenOnly=1;
  let Constraints = "$rd = $rd_";
  let usesCustomInserter = 1;
}

//
// op2 can be cmp or slt/sltu
// op1 can be bteqz or btnez
// the operands for op2 are two registers
// op1 is a conditional branch
//
//
// $op2 $rl, $rr  ;test registers rl,rr
// $op1 .+4       ;op2 is a conditional branch
// move $rd, $rs
//
//
class SelT<string op1, string op2>:
  MipsPseudo16<(outs CPU16Regs:$rd_),
               (ins CPU16Regs:$rd, CPU16Regs:$rs,
                CPU16Regs:$rl, CPU16Regs:$rr),
               !strconcat(op2,
               !strconcat("\t$rl, $rr\n\t",
               !strconcat(op1, "\t.+4\n\tmove $rd, $rs"))), []> {
  let isCodeGenOnly=1;
  let Constraints = "$rd = $rd_";
  let usesCustomInserter = 1;
}

//
// 32 bit constant
//

// Placed by the constant islands pass, or emitted by MipsAsmPrinter as
// lw rx, 1f; b 2f; .align 2; 1: .word imm; 2: (up to 10 bytes).
def LwConstant32 :
  MipsPseudo16<(outs CPU16Regs:$rx), (ins simm32:$imm, simm32:$constid),
               "", []> {
  let Size = 10;
}

//
// Some general instruction class info
//
//

class ArithLogic16Defs<bit isCom=0> {
  bits<5> shamt = 0;
  bit isCommutable = isCom;
  bit isReMaterializable = 1;
  bit hasSideEffects = 0;
}

class branch16 {
  bit isBranch = 1;
  bit isTerminator = 1;
  bit isBarrier = 1;
}

class cbranch16 {
  bit isBranch = 1;
  bit isTerminator = 1;
}

class MayLoad {
  bit mayLoad = 1;
}

class MayStore {
  bit mayStore = 1;
}
//


// Format: ADDIU rx, immediate MIPS16e
// Purpose: Add Immediate Unsigned Word (2-Operand, Extended)
// To add a constant to a 32-bit integer.
//
def AddiuRxImmX16: FEXT_RI16_ins<0b01001, "addiu", simm16>;

def AddiuRxRxImm16: F2RI16_ins<0b01001, "addiu">,
  ArithLogic16Defs<0> {
  let AddedComplexity = 5;
}
def AddiuRxRxImmX16: FEXT_2RI16_ins<0b01001, "addiu">,
  ArithLogic16Defs<0> {
  let isCodeGenOnly = 1;
}

let FastISelShouldIgnore = 1 in
def AddiuRxRyOffMemX16:
  FEXT_RRI_A16_mem_ins<0, "addiu">;

// Format: ADDIU ry, rx, immediate MIPS16e
// Purpose: Add Immediate Unsigned Word (3-Operand)
def AddiuRyRxImm16:
  FRRI_A16<0, (outs CPU16RegsOpnd:$ry),
           (ins CPU16RegsOpnd:$rx, simm4:$imm4),
           "addiu\t$ry, $rx, $imm4", []>;

// Format: ADDIU rx, sp, immediate MIPS16e
// The form of AddiuRxRyOffMemX16 used when the base is $sp.
def AddiuRxSpImm16:
  FRI16<0b00000, (outs CPU16RegsOpnd:$rx),
        (ins SPBase16Opnd:$base, uimm8_lsl2_mips16:$imm8),
        "addiu\t$rx, $base, $imm8", []> {
  bits<0> base;
}
def AddiuRxSpImmX16:
  FEXT_RI16<0b00000, (outs CPU16RegsOpnd:$rx),
            (ins SPBase16Opnd:$base, simm16:$imm16),
            "addiu\t$rx, $base, $imm16", []> {
  bits<0> base;
}

//

// Format: ADDIU rx, pc, immediate MIPS16e
// Purpose: Add Immediate Unsigned Word (3-Operand, PC-Relative, Extended)
// To add a constant to the program counter.
//
def AddiuRxPcImm16:
  FRI16<0b00001, (outs CPU16RegsOpnd:$rx), (ins pcrel8_s2_imm_mips16:$imm8),
        "addiu\t$rx, $$pc, $imm8", []>;
def AddiuRxPcImmX16: FEXT_RI16_PC_ins<0b00001, "addiu">;

//
// Format: ADDIU sp, immediate MIPS16e
// Purpose: Add Immediate Unsigned Word (2-Operand, SP-Relative, Extended)
// To add a constant to the stack pointer.
//
def AddiuSpImm16
  : FI816_SP_ins<0b011, "addiu"> {
  let Defs = [R29];
  let Uses = [R29];
  let AddedComplexity = 5;
}

def AddiuSpImmX16
  : FEXT_I816_SP_ins<0b011, "addiu"> {
  let Defs = [R29];
  let Uses = [R29];
}

//
// Format: ADDU rz, rx, ry MIPS16e
// Purpose: Add Unsigned Word (3-Operand)
// To add 32-bit integers.
//

def AdduRxRyRz16: FRRR16_ins<01, "addu">, ArithLogic16Defs<1>;

//
// Format: AND rx, ry MIPS16e
// Purpose: AND
// To do a bitwise logical AND.

def AndRxRxRy16: FRxRxRy16_ins<0b01100, "and">, ArithLogic16Defs<1>;


//
// Format: BEQZ rx, offset MIPS16e
// Purpose: Branch on Equal to Zero
// To test a GPR then do a PC-relative conditional branch.
//
def BeqzRxImm16: FRI16_B_ins<0b00100, "beqz">, cbranch16;


//
// Format: BEQZ rx, offset MIPS16e
// Purpose: Branch on Equal to Zero (Extended)
// To test a GPR then do a PC-relative conditional branch.
//
def BeqzRxImmX16: FEXT_RI16_B_ins<0b00100, "beqz">, cbranch16;

//
// Format: B offset MIPS16e
// Purpose: Unconditional Branch (Extended)
// To do an unconditional PC-relative branch.
//

def Bimm16: FI16_ins<0b00010, "b">, branch16;

// Format: B offset MIPS16e
// Purpose: Unconditional Branch
// To do an unconditional PC-relative branch.
//
def BimmX16: FEXT_I16_ins<0b00010, "b">, branch16;

//
// Format: BNEZ rx, offset MIPS16e
// Purpose: Branch on Not Equal to Zero
// To test a GPR then do a PC-relative conditional branch.
//
def BnezRxImm16: FRI16_B_ins<0b00101, "bnez">, cbranch16;

//
// Format: BNEZ rx, offset MIPS16e
// Purpose: Branch on Not Equal to Zero (Extended)
// To test a GPR then do a PC-relative conditional branch.
//
def BnezRxImmX16: FEXT_RI16_B_ins<0b00101, "bnez">, cbranch16;


//
//Format: BREAK immediate
// Purpose: Breakpoint
// To cause a Breakpoint exception.

def Break16: FRRBreak16_ins<0b00101, "break">;

// Format: SDBBP immediate MIPS16e
// Purpose: Software Debug Breakpoint
def Sdbbp16: FRRBreak16_ins<0b00001, "sdbbp">;
//
// Format: BTEQZ offset MIPS16e
// Purpose: Branch on T Equal to Zero (Extended)
// To test special register T then do a PC-relative conditional branch.
//
def Bteqz16: FI816_ins<0b000, "bteqz">, cbranch16 {
  let Uses = [R24];
}

def BteqzX16: FEXT_I816_ins<0b000, "bteqz">, cbranch16 {
  let Uses = [R24];
}

def BteqzT8CmpX16: FEXT_T8I816_ins<"bteqz", "cmp">, cbranch16;

def BteqzT8CmpiX16: FEXT_T8I8I16_ins<"bteqz", "cmpi">,
  cbranch16;

def BteqzT8SltX16: FEXT_T8I816_ins<"bteqz", "slt">, cbranch16;

def BteqzT8SltuX16: FEXT_T8I816_ins<"bteqz", "sltu">, cbranch16;

def BteqzT8SltiX16: FEXT_T8I8I16_ins<"bteqz", "slti">, cbranch16;

def BteqzT8SltiuX16: FEXT_T8I8I16_ins<"bteqz", "sltiu">,
  cbranch16;

//
// Format: BTNEZ offset MIPS16e
// Purpose: Branch on T Not Equal to Zero (Extended)
// To test special register T then do a PC-relative conditional branch.
//

def Btnez16: FI816_ins<0b001, "btnez">, cbranch16 {
  let Uses = [R24];
}

def BtnezX16: FEXT_I816_ins<0b001, "btnez"> ,cbranch16 {
  let Uses = [R24];
}

def BtnezT8CmpX16: FEXT_T8I816_ins<"btnez", "cmp">, cbranch16;

def BtnezT8CmpiX16: FEXT_T8I8I16_ins<"btnez", "cmpi">, cbranch16;

def BtnezT8SltX16: FEXT_T8I816_ins<"btnez", "slt">, cbranch16;

def BtnezT8SltuX16: FEXT_T8I816_ins<"btnez", "sltu">, cbranch16;

def BtnezT8SltiX16: FEXT_T8I8I16_ins<"btnez", "slti">, cbranch16;

def BtnezT8SltiuX16: FEXT_T8I8I16_ins<"btnez", "sltiu">,
  cbranch16;

//
// Format: CMP rx, ry MIPS16e
// Purpose: Compare
// To compare the contents of two GPRs.
//
def CmpRxRy16: FRR16R_ins<0b01010, "cmp"> {
  let Defs = [R24];
}

//
// Format: CMPI rx, immediate MIPS16e
// Purpose: Compare Immediate
// To compare a constant with the contents of a GPR.
//
def CmpiRxImm16: FRI16R_ins<0b01110, "cmpi"> {
  let Defs = [R24];
}

//
// Format: CMPI rx, immediate MIPS16e
// Purpose: Compare Immediate (Extended)
// To compare a constant with the contents of a GPR.
//
def CmpiRxImmX16: FEXT_RI16R_ins<0b01110, "cmpi", uimm16_relaxed> {
  let Defs = [R24];
}


//
// Format: DIV rx, ry MIPS16e
// Purpose: Divide Word
// To divide 32-bit signed integers.
//
def DivRxRy16: FRR16_div_ins<0b11010, "div"> {
  let Defs = [HI0, LO0];
}

//
// Format: DIVU rx, ry MIPS16e
// Purpose: Divide Unsigned Word
// To divide 32-bit unsigned integers.
//
def DivuRxRy16: FRR16_div_ins<0b11011, "divu"> {
  let Defs = [HI0, LO0];
}
//
// Format: JAL target MIPS16e
// Purpose: Jump and Link
// To execute a procedure call within the current 256 MB-aligned
// region and preserve the current ISA.
//

def Jal16 : FJAL16_ins<0b0, "jal"> {
  let hasDelaySlot = 0;  // not true, but we add the nop for now
  let isCall=1;
  let Defs = [R31];
}

def JalB16 : FJALB16_ins<0b0, "jal">, branch16 {
  let hasDelaySlot = 0;  // not true, but we add the nop for now
  let isBranch=1;
  let Defs = [R31];
}

// The jal that Jal16 and JalB16 are emitted as, followed by a nop.
let isCall = 1, hasDelaySlot = 1, Defs = [R31] in {
def JalImm16 : FJAL16<0b0, (outs), (ins jmptarget_mips16:$imm26),
                      "jal\t$imm26", []>;

// Format: JALX target MIPS16e
// Purpose: Jump and Link Exchange: call a MIPS32 function.
def JalxImm16 : FJAL16<0b1, (outs), (ins jmptarget_mips16:$imm26),
                       "jalx\t$imm26", []>;
}

//
// Format: JR ra MIPS16e
// Purpose: Jump Register Through Register ra
// To execute a branch to the instruction address in the return
// address register.
//

def JrRa16: FRR16_JALRC_RA_only_ins<0, 0, "jr"> {
  let isBranch = 1;
  let isIndirectBranch = 1;
  let hasDelaySlot = 1;
  let isTerminator=1;
  let isBarrier=1;
  let isReturn=1;
}

def JrcRa16: FRR16_JALRC_RA_only_ins<1, 0, "jrc"> {
  let isBranch = 1;
  let isIndirectBranch = 1;
  let isTerminator=1;
  let isBarrier=1;
  let isReturn=1;
}

def JrRx16: FRR16_JALRC_ins<0, 0, 0, "jr"> {
  let isBranch = 1;
  let isIndirectBranch = 1;
  let hasDelaySlot = 1;
  let isTerminator=1;
  let isBarrier=1;
}

let isCall = 1, hasDelaySlot = 1, Defs = [R31] in
def JalrRx16: FRR16_JALRC_ins<0, 1, 0, "jalr">;

def JrcRx16: FRR16_JALRC_ins<1, 0, 0, "jrc"> {
  let isBranch = 1;
  let isIndirectBranch = 1;
  let isTerminator=1;
  let isBarrier=1;
}
//
// Format: LB ry, offset(rx) MIPS16e
// Purpose: Load Byte (Extended)
// To load a byte from memory as a signed value.
//
def LbRxRyOffMem16: FRRI16_mem_ins<0b10000, "lb", mem16_uimm5>, MayLoad;
def LbRxRyOffMemX16: FEXT_RRI16_mem_ins<0b10000, "lb">, MayLoad;

//
// Format: LBU ry, offset(rx) MIPS16e
// Purpose: Load Byte Unsigned (Extended)
// To load a byte from memory as a unsigned value.
//
def LbuRxRyOffMem16: FRRI16_mem_ins<0b10100, "lbu", mem16_uimm5>, MayLoad;
def LbuRxRyOffMemX16: FEXT_RRI16_mem_ins<0b10100, "lbu">, MayLoad;

//
// Format: LH ry, offset(rx) MIPS16e
// Purpose: Load Halfword signed (Extended)
// To load a halfword from memory as a signed value.
//
def LhRxRyOffMem16: FRRI16_mem_ins<0b10001, "lh", mem16_uimm5_lsl1>, MayLoad;
def LhRxRyOffMemX16: FEXT_RRI16_mem_ins<0b10001, "lh">, MayLoad;

//
// Format: LHU ry, offset(rx) MIPS16e
// Purpose: Load Halfword unsigned (Extended)
// To load a halfword from memory as an unsigned value.
//
def LhuRxRyOffMem16: FRRI16_mem_ins<0b10101, "lhu", mem16_uimm5_lsl1>, MayLoad;
def LhuRxRyOffMemX16: FEXT_RRI16_mem_ins<0b10101, "lhu">, MayLoad;

//
// Format: LI rx, immediate MIPS16e
// Purpose: Load Immediate
// To load a constant into a GPR.
//
def LiRxImm16: FRI16_ins<0b01101, "li", uimm8>;

//
// Format: LI rx, immediate MIPS16e
// Purpose: Load Immediate (Extended)
// To load a constant into a GPR.
//
def LiRxImmX16: FEXT_RI16_ins<0b01101, "li", uimm16>;


//
// Format: LW ry, offset(rx) MIPS16e
// Purpose: Load Word (Extended)
// To load a word from memory as a signed value.
//
def LwRxRyOffMem16: FRRI16_mem_ins<0b10011, "lw", mem16_uimm5_lsl2>, MayLoad;
def LwRxRyOffMemX16: FEXT_RRI16_mem_ins<0b10011, "lw">, MayLoad;

// Format: LW rx, offset(sp) MIPS16e
// Purpose: Load Word (SP-Relative, Extended)
// To load an SP-relative word from memory as a signed value.
//
def LwRxSpImm16:
  FRI16<0b10010, (outs CPU16RegsOpnd:$rx),
        (ins SPBase16Opnd:$base, mem16_uimm8_lsl2:$imm8),
        "lw\t$rx, ${imm8}(${base})", []>, MayLoad {
  bits<0> base;
}
def LwRxSpImmX16: FEXT_RI16_SP_mem_ins<0b10010, "lw">, MayLoad;

def LwRxPcTcp16: FRI16_TCP_ins<0b10110, "lw">, MayLoad;

def LwRxPcTcpX16: FEXT_RI16_TCP_ins<0b10110, "lw">, MayLoad;

//
// Format: MOVE r32, rz MIPS16e
// Purpose: Move
// To move the contents of a GPR to a GPR.
//
def Move32R16: FI8_MOV32R16_ins<"move">;

//
// Format: MOVE ry, r32 MIPS16e
//Purpose: Move
// To move the contents of a GPR to a GPR.
//
def MoveR3216: FI8_MOVR3216_ins<"move"> {
  let isMoveReg = 1;
}

//
// Format: MFHI rx MIPS16e
// Purpose: Move From HI Register
// To copy the special purpose HI register to a GPR.
//
def Mfhi16: FRR16_M_ins<0b10000, "mfhi"> {
  let ry = 0b000; // no 'ry' field
  let Uses = [HI0];
  let hasSideEffects = 0;
  let isMoveReg = 1;
}

//
// Format: MFLO rx MIPS16e
// Purpose: Move From LO Register
// To copy the special purpose LO register to a GPR.
//
def Mflo16: FRR16_M_ins<0b10010, "mflo"> {
  let ry = 0b000; // no 'ry' field
  let Uses = [LO0];
  let hasSideEffects = 0;
  let isMoveReg = 0;
}

//
// Pseudo Instruction for mult
//
def MultRxRy16:  FMULT16_ins<0b11000, "mult"> {
  let isCommutable = 1;
  let hasSideEffects = 0;
  let Defs = [HI0, LO0];
}

def MultuRxRy16: FMULT16_ins<0b11001, "multu"> {
  let isCommutable = 1;
  let hasSideEffects = 0;
  let Defs = [HI0, LO0];
}

//
// Format: MULT rx, ry MIPS16e
// Purpose: Multiply Word
// To multiply 32-bit signed integers.
//
def MultRxRyRz16: FMULT16_LO_ins<"mult"> {
  let isCommutable = 1;
  let hasSideEffects = 0;
  let Defs = [HI0, LO0];
}

//
// Format: MULTU rx, ry MIPS16e
// Purpose: Multiply Unsigned Word
// To multiply 32-bit unsigned integers.
//
def MultuRxRyRz16: FMULT16_LO_ins<"multu"> {
  let isCommutable = 1;
  let hasSideEffects = 0;
  let Defs = [HI0, LO0];
}

//
// Format: NEG rx, ry MIPS16e
// Purpose: Negate
// To negate an integer value.
//
def NegRxRy16: FUnaryRR16_ins<0b01011, "neg">;

//
// Format: NOT rx, ry MIPS16e
// Purpose: Not
// To complement an integer value
//
def NotRxRy16: FUnaryRR16_ins<0b01111, "not">;

//
// Format: OR rx, ry MIPS16e
// Purpose: Or
// To do a bitwise logical OR.
//
def OrRxRxRy16: FRxRxRy16_ins<0b01101, "or">, ArithLogic16Defs<1>;

//
// Format: RESTORE {ra,}{s0/s1/s0-1,}{framesize}
// (All args are optional) MIPS16e
// Purpose: Restore Registers and Deallocate Stack Frame
// To deallocate a stack frame before exit from a subroutine,
// restoring return address and static registers, and adjusting
// stack
//

// The register list and frame size of save and restore are encoded by
// MipsMCCodeEmitter::getMips16SaveRestoreEncoding().
def Restore16:
  FI8_SVRS16<0b0, (outs), (ins variable_ops),
             "", [] >, MayLoad {
  let isCodeGenOnly = 1;
  let Defs = [R29];
  let Uses = [R29];
}


def RestoreX16:
  FEXT_I8_SVRS16<0b0, (outs), (ins variable_ops),
             "", [] >, MayLoad {
  let isCodeGenOnly = 1;
  let Defs = [R29];
  let Uses = [R29];
}

//
// Format: SAVE {ra,}{s0/s1/s0-1,}{framesize} (All arguments are optional)
// MIPS16e
// Purpose: Save Registers and Set Up Stack Frame
// To set up a stack frame on entry to a subroutine,
// saving return address and static registers, and adjusting stack
//
def Save16:
  FI8_SVRS16<0b1, (outs), (ins variable_ops),
             "", [] >, MayStore {
  let isCodeGenOnly = 1;
  let Uses = [R29];
  let Defs = [R29];
}

def SaveX16:
  FEXT_I8_SVRS16<0b1, (outs), (ins variable_ops),
             "", [] >, MayStore {
  let isCodeGenOnly = 1;
  let Uses = [R29];
  let Defs = [R29];
}
//
// Format: SB ry, offset(rx) MIPS16e
// Purpose: Store Byte (Extended)
// To store a byte to memory.
//
def SbRxRyOffMemX16:
  FEXT_RRI16_mem2_ins<0b11000, "sb">, MayStore;
def SbRxRyOffMem16: FRRI16_mem2_ins<0b11000, "sb", mem16_uimm5>, MayStore;

//
// Format: SEB rx MIPS16e
// Purpose: Sign-Extend Byte
// Sign-extend least significant byte in register rx.
//
def SebRx16
  : FRR_SF16_ins<0b10001, 0b100, "seb">;

//
// Format: SEH rx MIPS16e
// Purpose: Sign-Extend Halfword
// Sign-extend least significant word in register rx.
//
def SehRx16
  : FRR_SF16_ins<0b10001, 0b101, "seh">;

// Format: ZEB rx, ZEH rx MIPS16e
// Purpose: Zero-Extend Byte, Halfword
def ZebRx16 : FRR_SF16_ins<0b10001, 0b000, "zeb">;
def ZehRx16 : FRR_SF16_ins<0b10001, 0b001, "zeh">;

//
// The Sel(T) instructions are pseudos
// T means that they use T8 implicitly.
//
//
// Format: SelBeqZ rd, rs, rt
// Purpose: if rt==0, do nothing
//          else rs = rt
//
def SelBeqZ: Sel<"beqz">;

//
// Format:  SelTBteqZCmp rd, rs, rl, rr
// Purpose: b = Cmp rl, rr.
//          If b==0 then do nothing.
//          if b!=0 then rd = rs
//
def SelTBteqZCmp: SelT<"bteqz", "cmp">;

//
// Format:  SelTBteqZCmpi rd, rs, rl, rr
// Purpose: b = Cmpi rl, imm.
//          If b==0 then do nothing.
//          if b!=0 then rd = rs
//
def SelTBteqZCmpi: SeliT<"bteqz", "cmpi">;

//
// Format:  SelTBteqZSlt rd, rs, rl, rr
// Purpose: b = Slt rl, rr.
//          If b==0 then do nothing.
//          if b!=0 then rd = rs
//
def SelTBteqZSlt: SelT<"bteqz", "slt">;

//
// Format:  SelTBteqZSlti rd, rs, rl, rr
// Purpose: b = Slti rl, imm.
//          If b==0 then do nothing.
//          if b!=0 then rd = rs
//
def SelTBteqZSlti: SeliT<"bteqz", "slti">;

//
// Format:  SelTBteqZSltu rd, rs, rl, rr
// Purpose: b = Sltu rl, rr.
//          If b==0 then do nothing.
//          if b!=0 then rd = rs
//
def SelTBteqZSltu: SelT<"bteqz", "sltu">;

//
// Format:  SelTBteqZSltiu rd, rs, rl, rr
// Purpose: b = Sltiu rl, imm.
//          If b==0 then do nothing.
//          if b!=0 then rd = rs
//
def SelTBteqZSltiu: SeliT<"bteqz", "sltiu">;

//
// Format: SelBnez rd, rs, rt
// Purpose: if rt!=0, do nothing
//          else rs = rt
//
def SelBneZ: Sel<"bnez">;

//
// Format:  SelTBtneZCmp rd, rs, rl, rr
// Purpose: b = Cmp rl, rr.
//          If b!=0 then do nothing.
//          if b0=0 then rd = rs
//
def SelTBtneZCmp: SelT<"btnez", "cmp">;

//
// Format:  SelTBtnezCmpi rd, rs, rl, rr
// Purpose: b = Cmpi rl, imm.
//          If b!=0 then do nothing.
//          if b==0 then rd = rs
//
def SelTBtneZCmpi: SeliT<"btnez", "cmpi">;

//
// Format:  SelTBtneZSlt rd, rs, rl, rr
// Purpose: b = Slt rl, rr.
//          If b!=0 then do nothing.
//          if b==0 then rd = rs
//
def SelTBtneZSlt: SelT<"btnez", "slt">;

//
// Format:  SelTBtneZSlti rd, rs, rl, rr
// Purpose: b = Slti rl, imm.
//          If b!=0 then do nothing.
//          if b==0 then rd = rs
//
def SelTBtneZSlti: SeliT<"btnez", "slti">;

//
// Format:  SelTBtneZSltu rd, rs, rl, rr
// Purpose: b = Sltu rl, rr.
//          If b!=0 then do nothing.
//          if b==0 then rd = rs
//
def SelTBtneZSltu: SelT<"btnez", "sltu">;

//
// Format:  SelTBtneZSltiu rd, rs, rl, rr
// Purpose: b = Slti rl, imm.
//          If b!=0 then do nothing.
//          if b==0 then rd = rs
//
def SelTBtneZSltiu: SeliT<"btnez", "sltiu">;
//
//
// Format: SH ry, offset(rx) MIPS16e
// Purpose: Store Halfword (Extended)
// To store a halfword to memory.
//
def ShRxRyOffMemX16:
  FEXT_RRI16_mem2_ins<0b11001, "sh">, MayStore;
def ShRxRyOffMem16: FRRI16_mem2_ins<0b11001, "sh", mem16_uimm5_lsl1>, MayStore;

//
// Format: SLL rx, ry, sa MIPS16e
// Purpose: Shift Word Left Logical (Extended)
// To execute a left-shift of a word by a fixed number of bits-0 to 31 bits.
//
def Sll16: FSHIFT16_ins<0b00, "sll">;
def SllX16: FEXT_SHIFT16_ins<0b00, "sll">;

//
// Format: SLLV ry, rx MIPS16e
// Purpose: Shift Word Left Logical Variable
// To execute a left-shift of a word by a variable number of bits.
//
def SllvRxRy16 : FRyRyRx16_ins<0b00100, "sllv">;

// Format: SLTI rx, immediate MIPS16e
// Purpose: Set on Less Than Immediate
// To record the result of a less-than comparison with a constant.
//
//
def SltiRxImm16: FRI16R_ins<0b01010, "slti"> {
  let Defs = [R24];
}

//
// Format: SLTI rx, immediate MIPS16e
// Purpose: Set on Less Than Immediate (Extended)
// To record the result of a less-than comparison with a constant.
//
//
def SltiRxImmX16: FEXT_RI16R_ins<0b01010, "slti", simm16> {
  let Defs = [R24];
}

def SltiCCRxImmX16: FEXT_CCRXI16_ins<"slti">;

// Format: SLTIU rx, immediate MIPS16e
// Purpose: Set on Less Than Immediate Unsigned
// To record the result of a less-than comparison with a constant.
//
//
def SltiuRxImm16: FRI16R_ins<0b01011, "sltiu"> {
  let Defs = [R24];
}

//
// Format: SLTI rx, immediate MIPS16e
// Purpose: Set on Less Than Immediate Unsigned (Extended)
// To record the result of a less-than comparison with a constant.
//
//
def SltiuRxImmX16: FEXT_RI16R_ins<0b01011, "sltiu", simm16> {
  let Defs = [R24];
}
//
// Format: SLTIU rx, immediate MIPS16e
// Purpose: Set on Less Than Immediate Unsigned (Extended)
// To record the result of a less-than comparison with a constant.
//
def SltiuCCRxImmX16: FEXT_CCRXI16_ins<"sltiu">;

//
// Format: SLT rx, ry MIPS16e
// Purpose: Set on Less Than
// To record the result of a less-than comparison.
//
def SltRxRy16: FRR16R_ins<0b00010, "slt">{
  let Defs = [R24];
}

def SltCCRxRy16: FCCRR16_ins<"slt">;

// Format: SLTU rx, ry MIPS16e
// Purpose: Set on Less Than Unsigned
// To record the result of an unsigned less-than comparison.
//
def SltuRxRy16: FRR16R_ins<0b00011, "sltu">{
  let Defs = [R24];
}

def SltuRxRyRz16: FRRTR16_ins<"sltu"> {
  let isCodeGenOnly=1;
  let Defs = [R24];
}


def SltuCCRxRy16: FCCRR16_ins<"sltu">;
//
// Format: SRAV ry, rx MIPS16e
// Purpose: Shift Word Right Arithmetic Variable
// To execute an arithmetic right-shift of a word by a variable
// number of bits.
//
def SravRxRy16: FRyRyRx16_ins<0b00111, "srav">;


//
// Format: SRA rx, ry, sa MIPS16e
// Purpose: Shift Word Right Arithmetic (Extended)
// To execute an arithmetic right-shift of a word by a fixed
// number of bits-1 to 8 bits.
//
def Sra16: FSHIFT16_ins<0b11, "sra">;
def SraX16: FEXT_SHIFT16_ins<0b11, "sra">;


//
// Format: SRLV ry, rx MIPS16e
// Purpose: Shift Word Right Logical Variable
// To execute a logical right-shift of a word by a variable
// number of bits.
//
def SrlvRxRy16: FRyRyRx16_ins<0b00110, "srlv">;


//
// Format: SRL rx, ry, sa MIPS16e
// Purpose: Shift Word Right Logical (Extended)
// To execute a logical right-shift of a word by a fixed
// number of bits-1 to 31 bits.
//
def Srl16: FSHIFT16_ins<0b10, "srl">;
def SrlX16: FEXT_SHIFT16_ins<0b10, "srl">;

//
// Format: SUBU rz, rx, ry MIPS16e
// Purpose: Subtract Unsigned Word
// To subtract 32-bit integers
//
def SubuRxRyRz16: FRRR16_ins<0b11, "subu">, ArithLogic16Defs<0>;

//
// Format: SW ry, offset(rx) MIPS16e
// Purpose: Store Word (Extended)
// To store a word to memory.
//
def SwRxRyOffMemX16:
  FEXT_RRI16_mem2_ins<0b11011, "sw">, MayStore;
def SwRxRyOffMem16: FRRI16_mem2_ins<0b11011, "sw", mem16_uimm5_lsl2>, MayStore;

//
// Format: SW rx, offset(sp) MIPS16e
// Purpose: Store Word rx (SP-Relative)
// To store an SP-relative word to memory.
//
def SwRxSpImmX16: FEXT_RI16_SP_mem2_ins<0b11010, "sw">, MayStore;
def SwRxSpImm16:
  FRI16<0b11010, (outs),
        (ins CPU16RegsOpnd:$rx, SPBase16Opnd:$base, mem16_uimm8_lsl2:$imm8),
        "sw\t$rx, ${imm8}(${base})", []>, MayStore {
  bits<0> base;
}

// Format: SW ra, offset(sp) MIPS16e
// Purpose: Store Word ra (SP-Relative)
let Uses = [R31] in {
def SwRaSpImm16:
  FI816<0b010, (outs), (ins SPBase16Opnd:$base, mem16_uimm8_lsl2:$imm8),
        "sw\t$$ra, ${imm8}(${base})", []>, MayStore {
  bits<0> base;
}
def SwRaSpImmX16:
  FEXT_I816<0b010, (outs), (ins SPBase16Opnd:$base, mem16_simm16:$imm16),
            "sw\t$$ra, ${imm16}(${base})", []>, MayStore {
  bits<0> base;
}
}

//
//
// Format: XOR rx, ry MIPS16e
// Purpose: Xor
// To do a bitwise logical XOR.
//
def XorRxRxRy16: FRxRxRy16_ins<0b01110, "xor">, ArithLogic16Defs<1>;

class Mips16Pat<dag pattern, dag result> : Pat<pattern, result> {
  let Predicates = [InMips16Mode];
}

// Unary Arith/Logic
//
class ArithLogicU_pat<PatFrag OpNode, Instruction I> :
  Mips16Pat<(OpNode CPU16Regs:$r),
            (I CPU16Regs:$r)>;

def: ArithLogicU_pat<not, NotRxRy16>;
def: ArithLogicU_pat<ineg, NegRxRy16>;

class ArithLogic16_pat<SDNode OpNode, Instruction I> :
  Mips16Pat<(OpNode CPU16Regs:$l, CPU16Regs:$r),
            (I CPU16Regs:$l, CPU16Regs:$r)>;

def: ArithLogic16_pat<add, AdduRxRyRz16>;
def: ArithLogic16_pat<and, AndRxRxRy16>;
def: ArithLogic16_pat<mul, MultRxRyRz16>;
def: ArithLogic16_pat<or, OrRxRxRy16>;
def: ArithLogic16_pat<sub, SubuRxRyRz16>;
def: ArithLogic16_pat<xor, XorRxRxRy16>;

// Arithmetic and logical instructions with 2 register operands.

class ArithLogicI16_pat<SDNode OpNode, PatFrag imm_type, Instruction I> :
  Mips16Pat<(OpNode CPU16Regs:$in, imm_type:$imm),
            (I CPU16Regs:$in, imm_type:$imm)>;

def: ArithLogicI16_pat<add, immSExt8, AddiuRxRxImm16>;
def: ArithLogicI16_pat<add, immSExt16, AddiuRxRxImmX16>;
def: ArithLogicI16_pat<shl, immZExt5, SllX16>;
def: ArithLogicI16_pat<srl, immZExt5, SrlX16>;
def: ArithLogicI16_pat<sra, immZExt5, SraX16>;

class shift_rotate_reg16_pat<SDNode OpNode, Instruction I> :
  Mips16Pat<(OpNode CPU16Regs:$r, CPU16Regs:$ra),
            (I CPU16Regs:$r, CPU16Regs:$ra)>;

def: shift_rotate_reg16_pat<shl, SllvRxRy16>;
def: shift_rotate_reg16_pat<sra, SravRxRy16>;
def: shift_rotate_reg16_pat<srl, SrlvRxRy16>;

class LoadM16_pat<PatFrag OpNode, Instruction I, ComplexPattern Addr> :
  Mips16Pat<(OpNode (Addr CPU16RegsPlusSP:$base, iPTR:$offset)),
            (I $base, $offset)>;

def: LoadM16_pat<sextloadi8, LbRxRyOffMemX16, addr16>;
def: LoadM16_pat<zextloadi8, LbuRxRyOffMemX16, addr16>;
def: LoadM16_pat<sextloadi16, LhRxRyOffMemX16, addr16>;
def: LoadM16_pat<zextloadi16, LhuRxRyOffMemX16, addr16>;
def: LoadM16_pat<load, LwRxSpImmX16, addr16sp>;

class StoreM16_pat<PatFrag OpNode, Instruction I, ComplexPattern Addr> :
  Mips16Pat<(OpNode CPU16Regs:$r,
                   (Addr CPU16RegsPlusSP:$base, iPTR:$offset)),
            (I CPU16Regs:$r, $base, $offset)>;

def: StoreM16_pat<truncstorei8, SbRxRyOffMemX16, addr16>;
def: StoreM16_pat<truncstorei16, ShRxRyOffMemX16, addr16>;
def: StoreM16_pat<store, SwRxSpImmX16, addr16sp>;

// Unconditional branch
class UncondBranch16_pat<SDNode OpNode, Instruction I>:
  Mips16Pat<(OpNode bb:$imm16), (I bb:$imm16)> {
    let Predicates = [InMips16Mode];
  }

def : Mips16Pat<(MipsJmpLink (i32 tglobaladdr:$dst)),
                (Jal16 tglobaladdr:$dst)>;

def : Mips16Pat<(MipsJmpLink (i32 texternalsym:$dst)),
                (Jal16 texternalsym:$dst)>;

// Indirect branch
def: Mips16Pat<(brind CPU16Regs:$rs), (JrcRx16 CPU16Regs:$rs)> {
  // Ensure that the addition of MIPS32r6/MIPS64r6 support does not change
  // MIPS16's behaviour.
  let AddedComplexity = 1;
}

// Jump and Link (Call)
let isCall=1, hasDelaySlot=0 in
def JumpLinkReg16:
  FRR16_JALRC<1, 1, 0, (outs), (ins CPU16RegsOpnd:$rx),
              "jalrc\t$rx", [(MipsJmpLink CPU16RegsOpnd:$rx)]> {
  let Defs = [R31];
}

// Mips16 pseudos
let isReturn=1, isTerminator=1, hasDelaySlot=1, isBarrier=1, hasCtrlDep=1,
  hasExtraSrcRegAllocReq = 1 in
def RetRA16 : MipsPseudo16<(outs), (ins), "", [(MipsRet)]>;


// setcc patterns

class SetCC_R16<PatFrag cond_op, Instruction I>:
  Mips16Pat<(cond_op CPU16Regs:$rx, CPU16Regs:$ry),
            (I CPU16Regs:$rx, CPU16Regs:$ry)>;

class SetCC_I16<PatFrag cond_op, PatLeaf imm_type, Instruction I>:
  Mips16Pat<(cond_op CPU16Regs:$rx, imm_type:$imm16),
            (I CPU16Regs:$rx, imm_type:$imm16)>;


def: Mips16Pat<(i32 (addr16sp CPU16RegsPlusSP:$base, iPTR:$offset)),
               (AddiuRxRyOffMemX16 $base, $offset)>;


// The thread pointer. MIPS16 has no rdhwr, so call __mips16_rdhwr, a MIPS32
// function that copies the thread pointer into $3 and changes no other
// register. MipsAsmPrinter expands these and emits __mips16_rdhwr.
let isCall = 1, Defs = [R3, R31], hasSideEffects = 0 in {
// jalx __mips16_rdhwr; nop
def Mips16TlsGetTp : MipsPseudo16<(outs), (ins), "", []> {
  let Size = 6;
}
// lw $3, %got(__mips16_rdhwr)($gp); addiu $3, %lo(__mips16_rdhwr); jalrc $3
def Mips16TlsGetTpPic : MipsPseudo16<(outs), (ins CPU16Regs:$gp), "", []> {
  let Size = 10;
}
}

// Large (>16 bit) immediate loads
def : Mips16Pat<(i32 imm:$imm), (LwConstant32 imm:$imm, -1)>;

//
// Some branch conditional patterns are not generated by llvm at this time.
// Some are for seemingly arbitrary reasons not used: i.e. with signed number
// comparison they are used and for unsigned a different pattern is used.
// I am pushing upstream from the full mips16 port and it seemed that I needed
// these earlier and the mips32 port has these but now I cannot create test
// cases that use these patterns. While I sort this all out I will leave these
// extra patterns commented out and if I can be sure they are really not used,
// I will delete the code. I don't want to check the code in uncommented without
// a valid test case. In some cases, the compiler is generating patterns with
// setcc instead and earlier I had implemented setcc first so may have masked
// the problem. The setcc variants are suboptimal for mips16 so I may wantto
// figure out how to enable the brcond patterns or else possibly new
// combinations of brcond and setcc.
//
//
// bcond-seteq
//
def: Mips16Pat
  <(brcond (i32 (seteq CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
   (BteqzT8CmpX16 CPU16Regs:$rx, CPU16Regs:$ry,  bb:$imm16)
  >;


def: Mips16Pat
  <(brcond (i32 (seteq CPU16Regs:$rx, immZExt16:$imm)), bb:$targ16),
   (BteqzT8CmpiX16 CPU16Regs:$rx, immSExt16:$imm,  bb:$targ16)
  >;

def: Mips16Pat
  <(brcond (i32 (seteq CPU16Regs:$rx, 0)), bb:$targ16),
   (BeqzRxImm16 CPU16Regs:$rx, bb:$targ16)
  >;

//
// bcond-setgt (do we need to have this pair of setlt, setgt??)
//
def: Mips16Pat
  <(brcond (i32 (setgt CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
   (BtnezT8SltX16 CPU16Regs:$ry, CPU16Regs:$rx,  bb:$imm16)
  >;

//
// bcond-setge
//
def: Mips16Pat
  <(brcond (i32 (setge CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
   (BteqzT8SltX16 CPU16Regs:$rx, CPU16Regs:$ry,  bb:$imm16)
  >;

//
// never called because compiler transforms a >= k to a > (k-1)
def: Mips16Pat
  <(brcond (i32 (setge CPU16Regs:$rx, immSExt16:$imm)), bb:$imm16),
   (BteqzT8SltiX16 CPU16Regs:$rx, immSExt16:$imm,  bb:$imm16)
  >;

//
// bcond-setlt
//
def: Mips16Pat
  <(brcond (i32 (setlt CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
   (BtnezT8SltX16 CPU16Regs:$rx, CPU16Regs:$ry,  bb:$imm16)
  >;

def: Mips16Pat
  <(brcond (i32 (setlt CPU16Regs:$rx, immSExt16:$imm)), bb:$imm16),
   (BtnezT8SltiX16 CPU16Regs:$rx, immSExt16:$imm,  bb:$imm16)
  >;

//
// bcond-setle
//
def: Mips16Pat
  <(brcond (i32 (setle CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
   (BteqzT8SltX16 CPU16Regs:$ry, CPU16Regs:$rx,  bb:$imm16)
  >;

//
// bcond-setne
//
def: Mips16Pat
  <(brcond (i32 (setne CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
   (BtnezT8CmpX16 CPU16Regs:$rx, CPU16Regs:$ry,  bb:$imm16)
  >;

def: Mips16Pat
  <(brcond (i32 (setne CPU16Regs:$rx, immZExt16:$imm)), bb:$targ16),
   (BtnezT8CmpiX16 CPU16Regs:$rx, immSExt16:$imm,  bb:$targ16)
  >;

def: Mips16Pat
  <(brcond (i32 (setne CPU16Regs:$rx, 0)), bb:$targ16),
   (BnezRxImm16 CPU16Regs:$rx, bb:$targ16)
  >;

//
// This needs to be there but I forget which code will generate it
//
def: Mips16Pat
  <(brcond CPU16Regs:$rx, bb:$targ16),
   (BnezRxImm16 CPU16Regs:$rx, bb:$targ16)
  >;

//

//
// bcond-setugt
//
//def: Mips16Pat
//  <(brcond (i32 (setugt CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
//   (BtnezT8SltuX16 CPU16Regs:$ry, CPU16Regs:$rx,  bb:$imm16)
//  >;

//
// bcond-setuge
//
//def: Mips16Pat
//  <(brcond (i32 (setuge CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
//   (BteqzT8SltuX16 CPU16Regs:$rx, CPU16Regs:$ry,  bb:$imm16)
//  >;


//
// bcond-setult
//
//def: Mips16Pat
//  <(brcond (i32 (setult CPU16Regs:$rx, CPU16Regs:$ry)), bb:$imm16),
//   (BtnezT8SltuX16 CPU16Regs:$rx, CPU16Regs:$ry,  bb:$imm16)
//  >;

def: UncondBranch16_pat<br, Bimm16>;

// Small immediates
def: Mips16Pat<(i32 immSExt16:$in),
               (AddiuRxRxImmX16 (MoveR3216 R0), immSExt16:$in)>;

def: Mips16Pat<(i32 immZExt16:$in), (LiRxImmX16 immZExt16:$in)>;

//
// MipsDivRem
//
def: Mips16Pat
  <(MipsDivRem16 CPU16Regs:$rx, CPU16Regs:$ry),
   (DivRxRy16 CPU16Regs:$rx, CPU16Regs:$ry)>;

//
// MipsDivRemU
//
def: Mips16Pat
  <(MipsDivRemU16 CPU16Regs:$rx, CPU16Regs:$ry),
   (DivuRxRy16 CPU16Regs:$rx, CPU16Regs:$ry)>;

//  signed a,b
//  x = (a>=b)?x:y
//
//  if !(a < b) x = y
//
def : Mips16Pat<(select (i32 (setge CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBteqZSlt CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$a, CPU16Regs:$b)>;

//  signed a,b
//  x = (a>b)?x:y
//
//  if  (b < a) x = y
//
def : Mips16Pat<(select (i32 (setgt CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBtneZSlt CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$b, CPU16Regs:$a)>;

// unsigned a,b
// x = (a>=b)?x:y
//
// if !(a < b) x = y;
//
def : Mips16Pat<
  (select (i32 (setuge CPU16Regs:$a, CPU16Regs:$b)),
   CPU16Regs:$x, CPU16Regs:$y),
  (SelTBteqZSltu CPU16Regs:$x, CPU16Regs:$y,
   CPU16Regs:$a, CPU16Regs:$b)>;

//  unsigned a,b
//  x = (a>b)?x:y
//
//  if (b < a) x = y
//
def : Mips16Pat<(select (i32 (setugt CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBtneZSltu CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$b, CPU16Regs:$a)>;

// signed
// x = (a >= k)?x:y
// due to an llvm optimization, i don't think that this will ever
// be used. This is transformed into x = (a > k-1)?x:y
//
//

//def : Mips16Pat<
//  (select (i32 (setge CPU16Regs:$lhs, immSExt16:$rhs)),
//   CPU16Regs:$T, CPU16Regs:$F),
//  (SelTBteqZSlti CPU16Regs:$T, CPU16Regs:$F,
//   CPU16Regs:$lhs, immSExt16:$rhs)>;

//def : Mips16Pat<
//  (select (i32 (setuge CPU16Regs:$lhs, immSExt16:$rhs)),
//   CPU16Regs:$T, CPU16Regs:$F),
//  (SelTBteqZSltiu CPU16Regs:$T, CPU16Regs:$F,
//   CPU16Regs:$lhs, immSExt16:$rhs)>;

// signed
// x = (a < k)?x:y
//
// if !(a < k) x = y;
//
def : Mips16Pat<
  (select (i32 (setlt CPU16Regs:$a, immSExt16:$b)),
   CPU16Regs:$x, CPU16Regs:$y),
  (SelTBtneZSlti CPU16Regs:$x, CPU16Regs:$y,
   CPU16Regs:$a, immSExt16:$b)>;


//
//
// signed
// x = (a <= b)? x : y
//
// if  (b < a) x = y
//
def : Mips16Pat<(select (i32 (setle CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBteqZSlt CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$b, CPU16Regs:$a)>;

//
// unsigned
// x = (a <= b)? x : y
//
// if  (b < a) x = y
//
def : Mips16Pat<(select (i32 (setule CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBteqZSltu CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$b, CPU16Regs:$a)>;

//
// signed/unsigned
// x = (a == b)? x : y
//
// if (a != b) x = y
//
def : Mips16Pat<(select (i32 (seteq CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBteqZCmp CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$b, CPU16Regs:$a)>;

//
// signed/unsigned
// x = (a == 0)? x : y
//
// if (a != 0) x = y
//
def : Mips16Pat<(select (i32 (seteq CPU16Regs:$a, 0)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelBeqZ CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$a)>;


//
// signed/unsigned
// x = (a == k)? x : y
//
// if (a != k) x = y
//
def : Mips16Pat<(select (i32 (seteq CPU16Regs:$a, immZExt16:$k)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBteqZCmpi CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$a, immZExt16:$k)>;


//
// signed/unsigned
// x = (a != b)? x : y
//
// if (a == b) x = y
//
//
def : Mips16Pat<(select (i32 (setne CPU16Regs:$a, CPU16Regs:$b)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBtneZCmp CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$b, CPU16Regs:$a)>;

//
// signed/unsigned
// x = (a != 0)? x : y
//
// if (a == 0) x = y
//
def : Mips16Pat<(select (i32 (setne CPU16Regs:$a, 0)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelBneZ CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$a)>;

// signed/unsigned
// x = (a)? x : y
//
// if (!a) x = y
//
def : Mips16Pat<(select  CPU16Regs:$a,
                 CPU16Regs:$x, CPU16Regs:$y),
      (SelBneZ CPU16Regs:$x, CPU16Regs:$y,
       CPU16Regs:$a)>;


//
// signed/unsigned
// x = (a != k)? x : y
//
// if (a == k) x = y
//
def : Mips16Pat<(select (i32 (setne CPU16Regs:$a, immZExt16:$k)),
                 CPU16Regs:$x, CPU16Regs:$y),
                (SelTBtneZCmpi CPU16Regs:$x, CPU16Regs:$y,
                 CPU16Regs:$a, immZExt16:$k)>;

//
// When writing C code to test setxx these patterns,
// some will be transformed into
// other things. So we test using C code but using -O3 and -O0
//
// seteq
//
def : Mips16Pat
  <(seteq CPU16Regs:$lhs,CPU16Regs:$rhs),
   (SltiuCCRxImmX16 (XorRxRxRy16 CPU16Regs:$lhs, CPU16Regs:$rhs), 1)>;

def : Mips16Pat
  <(seteq CPU16Regs:$lhs, 0),
   (SltiuCCRxImmX16 CPU16Regs:$lhs, 1)>;


//
// setge
//

def: Mips16Pat
  <(setge CPU16Regs:$lhs, CPU16Regs:$rhs),
   (XorRxRxRy16 (SltCCRxRy16 CPU16Regs:$lhs, CPU16Regs:$rhs),
   (LiRxImmX16 1))>;

//
// For constants, llvm transforms this to:
// x > (k - 1) and then reverses the operands to use setlt. So this pattern
// is not used now by the compiler. (Presumably checking that k-1 does not
// overflow). The compiler never uses this at the current time, due to
// other optimizations.
//
//def: Mips16Pat
//  <(setge CPU16Regs:$lhs, immSExt16:$rhs),
//   (XorRxRxRy16 (SltiCCRxImmX16 CPU16Regs:$lhs, immSExt16:$rhs),
//   (LiRxImmX16 1))>;

// This catches the x >= -32768 case by transforming it to  x > -32769
//
def: Mips16Pat
  <(setgt CPU16Regs:$lhs, -32769),
   (XorRxRxRy16 (SltiCCRxImmX16 CPU16Regs:$lhs, -32768),
   (LiRxImmX16 1))>;

//
// setgt
//
//

def: Mips16Pat
  <(setgt CPU16Regs:$lhs, CPU16Regs:$rhs),
   (SltCCRxRy16 CPU16Regs:$rhs, CPU16Regs:$lhs)>;

//
// setle
//
def: Mips16Pat
  <(setle CPU16Regs:$lhs, CPU16Regs:$rhs),
   (XorRxRxRy16 (SltCCRxRy16 CPU16Regs:$rhs, CPU16Regs:$lhs), (LiRxImm16 1))>;

//
// setlt
//
def: SetCC_R16<setlt, SltCCRxRy16>;

def: SetCC_I16<setlt, immSExt16, SltiCCRxImmX16>;

//
// setne
//
def : Mips16Pat
  <(setne CPU16Regs:$lhs,CPU16Regs:$rhs),
   (SltuCCRxRy16 (LiRxImmX16 0),
   (XorRxRxRy16 CPU16Regs:$lhs, CPU16Regs:$rhs))>;


//
// setuge
//
def: Mips16Pat
  <(setuge CPU16Regs:$lhs, CPU16Regs:$rhs),
   (XorRxRxRy16 (SltuCCRxRy16 CPU16Regs:$lhs, CPU16Regs:$rhs),
   (LiRxImmX16 1))>;

// this pattern will never be used because the compiler will transform
// x >= k to x > (k - 1) and then use SLT
//
//def: Mips16Pat
//  <(setuge CPU16Regs:$lhs, immZExt16:$rhs),
//   (XorRxRxRy16 (SltiuCCRxImmX16 CPU16Regs:$lhs, immZExt16:$rhs),
//   (LiRxImmX16 1))>;

//
// setugt
//
def: Mips16Pat
  <(setugt CPU16Regs:$lhs, CPU16Regs:$rhs),
   (SltuCCRxRy16 CPU16Regs:$rhs, CPU16Regs:$lhs)>;

//
// setule
//
def: Mips16Pat
  <(setule CPU16Regs:$lhs, CPU16Regs:$rhs),
   (XorRxRxRy16 (SltuCCRxRy16 CPU16Regs:$rhs, CPU16Regs:$lhs), (LiRxImmX16 1))>;

//
// setult
//
def: SetCC_R16<setult, SltuCCRxRy16>;

def: SetCC_I16<setult, immSExt16, SltiuCCRxImmX16>;

def: Mips16Pat<(add CPU16Regs:$hi, (MipsLo tglobaladdr:$lo)),
               (AddiuRxRxImmX16 CPU16Regs:$hi, tglobaladdr:$lo)>;
def: Mips16Pat<(add CPU16Regs:$hi, (MipsLo tglobaltlsaddr:$lo)),
               (AddiuRxRxImmX16 CPU16Regs:$hi, tglobaltlsaddr:$lo)>;

// Small data: $gp, copied into a MIPS16 register, plus %gp_rel.
def: Mips16Pat<(add CPU16Regs:$gp, (MipsGPRel tglobaladdr:$in)),
               (AddiuRxRxImmX16 CPU16Regs:$gp, tglobaladdr:$in)>;

// hi/lo relocs
def : Mips16Pat<(MipsHi tblockaddress:$in),
                (SllX16 (LiRxImmX16 tblockaddress:$in), 16)>;
def : Mips16Pat<(MipsHi tglobaladdr:$in),
                (SllX16 (LiRxImmX16 tglobaladdr:$in), 16)>;
def : Mips16Pat<(MipsHi tjumptable:$in),
                (SllX16 (LiRxImmX16 tjumptable:$in), 16)>;

def : Mips16Pat<(MipsLo tblockaddress:$in), (LiRxImmX16 tblockaddress:$in)>;

def : Mips16Pat<(MipsTlsHi tglobaltlsaddr:$in),
                (SllX16 (LiRxImmX16 tglobaltlsaddr:$in), 16)>;

// wrapper_pic
class Wrapper16Pat<SDNode node, Instruction ADDiuOp, RegisterClass RC>:
  Mips16Pat<(MipsWrapper RC:$gp, node:$in),
            (ADDiuOp RC:$gp, node:$in)>;


def : Wrapper16Pat<tglobaladdr, AddiuRxRxImmX16, CPU16Regs>;
def : Wrapper16Pat<tglobaltlsaddr, AddiuRxRxImmX16, CPU16Regs>;

def : Mips16Pat<(i32 (extloadi8
                      (addr16 CPU16RegsPlusSP:$src_base, iPTR:$src_offset))),
                (LbuRxRyOffMemX16  $src_base, $src_offset)>;
def : Mips16Pat<(i32 (extloadi16
                      (addr16 CPU16RegsPlusSP:$src_base, iPTR:$src_offset))),
                (LhuRxRyOffMemX16  $src_base, $src_offset)>;

def: Mips16Pat<(trap), (Break16 0)>;

def : Mips16Pat<(sext_inreg CPU16Regs:$val, i8),
                (SebRx16 CPU16Regs:$val)>;

def : Mips16Pat<(sext_inreg CPU16Regs:$val, i16),
                (SehRx16 CPU16Regs:$val)>;


// An operand for the CONSTPOOL_ENTRY pseudo-instruction.
def cpinst_operand : Operand<i32> {
  // let PrintMethod = "printCPInstOperand";
}

// CONSTPOOL_ENTRY - This instruction represents a floating constant pool in
// the function.  The first operand is the ID# for this instruction, the second
// is the index into the MachineConstantPool that this is, the third is the
// size in bytes of this constant pool entry.
//
let hasSideEffects = 0, isNotDuplicable = 1 in
def CONSTPOOL_ENTRY :
MipsPseudo16<(outs), (ins cpinst_operand:$instid, cpinst_operand:$cpidx,
                      i32imm:$size), "foo", []>;

// Instruction Aliases

let EncodingPredicates = [InMips16Mode] in {
def : MipsInstAlias<"nop", (Move32R16 R0, R16)>;
def : MipsInstAlias<"break", (Break16 0), 0>;
def : MipsInstAlias<"sdbbp", (Sdbbp16 0), 0>;

def : MipsInstAlias<"addiu $$sp, $$sp, $imm",
                    (AddiuSpImm16 simm11_lsl3_mips16:$imm), 0>;
def : MipsInstAlias<"addiu $$sp, $$sp, $imm",
                    (AddiuSpImmX16 simm16:$imm), 0>;

// addu with an immediate is addiu.
def : MipsInstAlias<"addu $ry, $rx, $imm",
                    (AddiuRyRxImm16 CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx,
                                    simm4:$imm), 0>;
def : MipsInstAlias<"addu $ry, $rx, $imm",
                    (AddiuRxRyOffMemX16 CPU16RegsOpnd:$ry,
                                        CPU16RegsPlusSPOpnd:$rx,
                                        simm15:$imm), 0>;
def : MipsInstAlias<"addu $rx, $imm",
                    (AddiuRxRxImm16 CPU16RegsOpnd:$rx, simm8:$imm),
                    0>;
def : MipsInstAlias<"addu $rx, $imm",
                    (AddiuRxImmX16 CPU16RegsOpnd:$rx, simm16:$imm), 0>;
def : MipsInstAlias<"addu $$sp, $imm",
                    (AddiuSpImm16 simm11_lsl3_mips16:$imm), 0>;
def : MipsInstAlias<"addu $$sp, $imm",
                    (AddiuSpImmX16 simm16:$imm), 0>;
def : MipsInstAlias<"addu $rx, $base, $imm",
                    (AddiuRxSpImm16 CPU16RegsOpnd:$rx, SPBase16Opnd:$base,
                                    uimm8_lsl2_mips16:$imm), 0>;
def : MipsInstAlias<"addu $rx, $base, $imm",
                    (AddiuRxSpImmX16 CPU16RegsOpnd:$rx, SPBase16Opnd:$base,
                                     simm16:$imm), 0>;
def : MipsInstAlias<"addu $rx, $$pc, $imm",
                    (AddiuRxPcImm16 CPU16RegsOpnd:$rx,
                                    pcrel8_s2_imm_mips16:$imm), 0>;
def : MipsInstAlias<"addu $rx, $$pc, $imm",
                    (AddiuRxPcImmX16 CPU16RegsOpnd:$rx,
                                     pcrel16_imm_mips16:$imm), 0>;

// la rx, sym is addiu rx, $pc, sym.
def : MipsInstAlias<"la $rx, $imm",
                    (AddiuRxPcImm16 CPU16RegsOpnd:$rx,
                                    pcrel8_s2_imm_mips16:$imm), 0>;
def : MipsInstAlias<"la $rx, $imm",
                    (AddiuRxPcImmX16 CPU16RegsOpnd:$rx,
                                     pcrel16_imm_mips16:$imm), 0>;

// lw rx, offset($pc) is lw rx, sym with a constant.
def : MipsInstAlias<"lw $rx, ${imm}( $$pc )",
                    (LwRxPcTcp16 CPU16RegsOpnd:$rx, pcrel8_s2_mips16:$imm), 0>;
def : MipsInstAlias<"lw $rx, ${imm}( $$pc )",
                    (LwRxPcTcpX16 CPU16RegsOpnd:$rx, pcrel16:$imm), 0>;

// cmp, slt and sltu with an immediate.
def : MipsInstAlias<"cmp $rx, $imm",
                    (CmpiRxImm16 CPU16RegsOpnd:$rx, uimm8:$imm), 0>;
def : MipsInstAlias<"cmp $rx, $imm",
                    (CmpiRxImmX16 CPU16RegsOpnd:$rx,
                                  uimm16_relaxed:$imm), 0>;
def : MipsInstAlias<"slt $rx, $imm",
                    (SltiRxImm16 CPU16RegsOpnd:$rx, uimm8:$imm), 0>;
def : MipsInstAlias<"slt $rx, $imm",
                    (SltiRxImmX16 CPU16RegsOpnd:$rx, simm16:$imm), 0>;
def : MipsInstAlias<"sltu $rx, $imm",
                    (SltiuRxImm16 CPU16RegsOpnd:$rx, uimm8:$imm), 0>;
def : MipsInstAlias<"sltu $rx, $imm",
                    (SltiuRxImmX16 CPU16RegsOpnd:$rx, simm16:$imm), 0>;

// Shifts by a register.
def : MipsInstAlias<"sll $ry, $rx",
                    (SllvRxRy16 CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"sra $ry, $rx",
                    (SravRxRy16 CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"srl $ry, $rx",
                    (SrlvRxRy16 CPU16RegsOpnd:$ry, CPU16RegsOpnd:$rx), 0>;

// rem and remu are div and divu.
def : MipsInstAlias<"rem $$zero, $rx, $ry",
                    (DivRxRy16 CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry), 0>;
def : MipsInstAlias<"remu $$zero, $rx, $ry",
                    (DivuRxRy16 CPU16RegsOpnd:$rx, CPU16RegsOpnd:$ry), 0>;

// Jumps through a register, with an optional $ra.
def : MipsInstAlias<"jalr $$ra, $rx", (JalrRx16 CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"jalrc $$ra, $rx", (JumpLinkReg16 CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"jal $rx", (JalrRx16 CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"jal $$ra, $rx", (JalrRx16 CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"j $rx", (JrRx16 CPU16RegsOpnd:$rx), 0>;
def : MipsInstAlias<"j $$ra", (JrRa16), 0>;
}
