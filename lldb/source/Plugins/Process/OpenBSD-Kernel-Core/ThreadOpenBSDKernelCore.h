//===----------------------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_KERNEL_CORE_THREADOPENBSDKERNELCORE_H
#define LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_KERNEL_CORE_THREADOPENBSDKERNELCORE_H

#include "lldb/Target/Thread.h"

class ThreadOpenBSDKernelCore : public lldb_private::Thread {
public:
  ThreadOpenBSDKernelCore(lldb_private::Process &process, lldb::tid_t tid,
                          lldb::addr_t pcb, std::string thread_name,
                          bool savectx);

  ~ThreadOpenBSDKernelCore() override;

  void RefreshStateAfterStop() override;

  lldb::RegisterContextSP GetRegisterContext() override;

  lldb::RegisterContextSP
  CreateRegisterContextForFrame(lldb_private::StackFrame *frame) override;

  const char *GetName() override {
    if (m_thread_name.empty())
      return nullptr;
    return m_thread_name.c_str();
  }

  /// Mark this as the thread that crashed the kernel. It gets an exception
  /// stop reason with \a reason as its description so that it is selected.
  void SetCrashReason(std::string reason) {
    m_crash_reason = std::move(reason);
  }

  void SetName(const char *name) override {
    if (name && name[0])
      m_thread_name.assign(name);
    else
      m_thread_name.clear();
  }

protected:
  bool CalculateStopInfo() override;

private:
  std::string m_thread_name;
  lldb::RegisterContextSP m_thread_reg_ctx_sp;
  lldb::addr_t m_pcb;
  // The pcb was filled in by savectx() rather than cpu_switchto().
  bool m_savectx;
  std::string m_crash_reason;
};

#endif // LLDB_SOURCE_PLUGINS_PROCESS_OPENBSD_KERNEL_CORE_THREADOPENBSDKERNELCORE_H
