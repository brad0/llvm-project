add_lldb_library(lldbPluginABISparc PLUGIN
  ABISparc.cpp
  ABISysV_sparc.cpp
  ABISysV_sparc64.cpp

  LINK_COMPONENTS
    Support
    TargetParser
  LINK_LIBS
    lldbCore
    lldbSymbol
    lldbTarget
    lldbValueObject
  )
