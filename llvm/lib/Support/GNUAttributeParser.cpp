//===-- GNUAttributeParser.cpp - GNU Attribute Parser ---------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "llvm/Support/GNUAttributeParser.h"
#include "llvm/Support/MipsABIFlags.h"
#include "llvm/Support/ScopedPrinter.h"

using namespace llvm;

Error GNUAttributeParser::enumAttribute(unsigned Tag,
                                        ArrayRef<const char *> Values) {
  uint64_t Value = de.getULEB128(cursor);
  StringRef Desc;
  if (Value < Values.size() && Values[Value])
    Desc = Values[Value];
  printAttribute(Tag, Value, Desc);
  return Error::success();
}

Error GNUAttributeParser::compatibility(unsigned Tag) {
  uint64_t Flag = de.getULEB128(cursor);
  StringRef Vendor = de.getCStrRef(cursor);
  if (sw) {
    DictScope Scope(*sw, "Attribute");
    sw->printNumber("Tag", Tag);
    sw->printString("TagName",
                    ELFAttrs::attrTypeAsString(Tag, tagToStringMap,
                                               /*hasTagPrefix=*/false));
    sw->printNumber("Flag", Flag);
    sw->printString("Vendor", Vendor);
  }
  return Error::success();
}

Error GNUAttributeParser::handler(uint64_t Tag, bool &Handled) {
  if (Error E = machineHandler(Tag, Handled))
    return E;
  if (Handled)
    return Error::success();

  Handled = true;
  if (Tag == GNUAttrs::Tag_compatibility)
    return compatibility(Tag);
  // GNU tools give a tag that is not known a string value if it is odd and
  // an integer value if it is even.
  if (Tag % 2)
    return stringAttribute(Tag);
  return integerAttribute(Tag);
}

static constexpr TagNameItem MipsTagNames[] = {
    {Mips::Tag_GNU_MIPS_ABI_FP, "Tag_GNU_MIPS_ABI_FP"},
    {Mips::Tag_GNU_MIPS_ABI_MSA, "Tag_GNU_MIPS_ABI_MSA"},
    {GNUAttrs::Tag_compatibility, "Tag_compatibility"},
};

TagNameMap MipsAttributeParser::getTagNames() { return MipsTagNames; }

Error MipsAttributeParser::machineHandler(uint64_t Tag, bool &Handled) {
  Handled = true;
  switch (Tag) {
  case Mips::Tag_GNU_MIPS_ABI_FP: {
    // The names GNU readelf prints.
    static const char *const Values[] = {
        "Hard or soft float",
        "Hard float (double precision)",
        "Hard float (single precision)",
        "Soft float",
        "Hard float (MIPS32r2 64-bit FPU 12 callee-saved)",
        "Hard float (32-bit CPU, Any FPU)",
        "Hard float (32-bit CPU, 64-bit FPU)",
        "Hard float compat (32-bit CPU, 64-bit FPU)",
        "NaN 2008 compatibility"};
    return enumAttribute(Tag, Values);
  }
  case Mips::Tag_GNU_MIPS_ABI_MSA: {
    static const char *const Values[] = {"Any MSA or not", "128-bit MSA"};
    return enumAttribute(Tag, Values);
  }
  default:
    Handled = false;
    return Error::success();
  }
}
