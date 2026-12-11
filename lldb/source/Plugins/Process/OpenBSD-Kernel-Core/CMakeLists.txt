if (CMAKE_SYSTEM_NAME MATCHES "OpenBSD")
  add_lldb_library(lldbPluginProcessOpenBSDKernelCore PLUGIN
    ProcessOpenBSDKernelCore.cpp
    RegisterContextOpenBSDKernelCore_arm.cpp
    RegisterContextOpenBSDKernelCore_arm64.cpp
    RegisterContextOpenBSDKernelCore_i386.cpp
    RegisterContextOpenBSDKernelCore_x86_64.cpp
    ThreadOpenBSDKernelCore.cpp

    LINK_COMPONENTS
      Support
    LINK_LIBS
      lldbCore
      lldbHost
      lldbTarget
      lldbPluginRegisterCore
      kvm
    )
endif()
