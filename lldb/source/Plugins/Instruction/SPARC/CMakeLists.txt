add_lldb_library(lldbPluginInstructionSPARC PLUGIN
  EmulateInstructionSPARC.cpp

  LINK_COMPONENTS
    Support
  LINK_LIBS
    lldbCore
    lldbInterpreter
    lldbSymbol
  )
