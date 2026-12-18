//===-- LinuxSignals.h ------------------------------------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_PROCESS_UTILITY_LINUXSIGNALS_H
#define LLDB_SOURCE_PLUGINS_PROCESS_UTILITY_LINUXSIGNALS_H

#include "lldb/Target/UnixSignals.h"
#include "llvm/TargetParser/Triple.h"

namespace lldb_private {

/// Linux specific set of Unix signals.
class LinuxSignals : public UnixSignals {
public:
  LinuxSignals();

  /// Create the signals of the given target. Some architectures use different
  /// signal numbers.
  explicit LinuxSignals(const llvm::Triple &triple);

private:
  void Reset() override;

  void ResetSPARC();

  bool m_sparc = false;
};

} // namespace lldb_private

#endif // LLDB_SOURCE_PLUGINS_PROCESS_UTILITY_LINUXSIGNALS_H
