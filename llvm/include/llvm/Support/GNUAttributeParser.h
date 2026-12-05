//===-- GNUAttributeParser.h - GNU Attribute Parser -------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
///
/// \file
/// This file contains support routines for parsing the "gnu" vendor
/// attributes of SHT_GNU_ATTRIBUTES (.gnu.attributes) sections, which GNU
/// tools emit for several machines.
///
//===----------------------------------------------------------------------===//

#ifndef LLVM_SUPPORT_GNUATTRIBUTEPARSER_H
#define LLVM_SUPPORT_GNUATTRIBUTEPARSER_H

#include "llvm/Support/Compiler.h"
#include "llvm/Support/ELFAttrParserCompact.h"

namespace llvm {
namespace GNUAttrs {
// The tags that are the same for all machines.
enum AttrType : unsigned {
  Tag_compatibility = 32,
};
} // namespace GNUAttrs

namespace SparcAttrs {
enum AttrType : unsigned {
  Tag_GNU_Sparc_HWCAPS = 4,
  Tag_GNU_Sparc_HWCAPS2 = 8,
};
} // namespace SparcAttrs

/// Parses the "gnu" vendor attributes. Like GNU readelf, a tag that is not
/// known has a string value if it is odd and an integer value if it is even.
class LLVM_ABI GNUAttributeParser : public ELFCompactAttrParser {
  Error handler(uint64_t Tag, bool &Handled) override;
  Error compatibility(unsigned Tag);

  /// Parses the tags that are specific to a machine.
  virtual Error machineHandler(uint64_t Tag, bool &Handled) = 0;

protected:
  /// Parses an integer value and prints the name of the value from Values,
  /// if there is one.
  Error enumAttribute(unsigned Tag, ArrayRef<const char *> Values);

  GNUAttributeParser(ScopedPrinter *SW, TagNameMap TagNames)
      : ELFCompactAttrParser(SW, TagNames, "gnu") {}
  GNUAttributeParser(TagNameMap TagNames)
      : ELFCompactAttrParser(TagNames, "gnu") {}
};

/// Parses the MIPS "gnu" vendor attributes.
class LLVM_ABI MipsAttributeParser : public GNUAttributeParser {
  Error machineHandler(uint64_t Tag, bool &Handled) override;

public:
  static TagNameMap getTagNames();

  MipsAttributeParser(ScopedPrinter *SW)
      : GNUAttributeParser(SW, getTagNames()) {}
  MipsAttributeParser() : GNUAttributeParser(getTagNames()) {}
};

/// Parses the SPARC "gnu" vendor attributes.
class LLVM_ABI SparcAttributeParser : public GNUAttributeParser {
  Error machineHandler(uint64_t Tag, bool &Handled) override;
  Error hwcapsAttribute(unsigned Tag,
                        ArrayRef<std::pair<unsigned, const char *>> Bits);

public:
  static TagNameMap getTagNames();

  SparcAttributeParser(ScopedPrinter *SW)
      : GNUAttributeParser(SW, getTagNames()) {}
  SparcAttributeParser() : GNUAttributeParser(getTagNames()) {}
};
} // namespace llvm

#endif
