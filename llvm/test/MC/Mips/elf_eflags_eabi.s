# Check the ELF header flags for the 32-bit EABI. These *MUST* match the
# output of GNU as -mabi=eabi with the same -march. The EABI does not use
# abicalls, so EF_MIPS_CPIC is not set.

# RUN: llvm-mc -filetype=obj -triple mipsel-unknown-elf -mcpu=mips1 \
# RUN:   -target-abi eabi %s -o - | llvm-readobj -h - \
# RUN:   | FileCheck --check-prefix=MIPS1 %s
# MIPS1:      Flags [ (0x3000)
# MIPS1-NEXT:   EF_MIPS_ABI_EABI32 (0x3000)
# MIPS1-NEXT: ]

# RUN: llvm-mc -filetype=obj -triple mipsel-unknown-elf -mcpu=mips2 \
# RUN:   -target-abi eabi %s -o - | llvm-readobj -h - \
# RUN:   | FileCheck --check-prefix=MIPS2 %s
# MIPS2:      Flags [ (0x10003000)
# MIPS2-NEXT:   EF_MIPS_ABI_EABI32 (0x3000)
# MIPS2-NEXT:   EF_MIPS_ARCH_2 (0x10000000)
# MIPS2-NEXT: ]

# RUN: llvm-mc -filetype=obj -triple mips-unknown-elf -mcpu=mips32r2 \
# RUN:   -target-abi eabi %s -o - | llvm-readobj -h - \
# RUN:   | FileCheck --check-prefix=MIPS32R2 %s
# MIPS32R2:      Flags [ (0x70003000)
# MIPS32R2-NEXT:   EF_MIPS_ABI_EABI32 (0x3000)
# MIPS32R2-NEXT:   EF_MIPS_ARCH_32R2 (0x70000000)
# MIPS32R2-NEXT: ]

  .text
  nop
