// Check the handling of the 32-bit EABI (-mabi=eabi).

// RUN: %clang --target=mipsel-unknown-elf -mabi=eabi -msingle-float \
// RUN:   -### -c %s 2>&1 | FileCheck %s --check-prefixes=CC1,CC1-MIPS32R2
// RUN: %clang --target=mipsel-unknown-elf -mabi=eabi -march=mips2 \
// RUN:   -msoft-float -### -c %s 2>&1 \
// RUN:   | FileCheck %s --check-prefixes=CC1,CC1-MIPS2
// CC1:           "-cc1"
// CC1-MIPS32R2-SAME: "-target-cpu" "mips32r2"
// CC1-MIPS2-SAME: "-target-cpu" "mips2"
// CC1-NOT:       "-target-feature" "+fpxx"
// CC1-NOT:       "-target-feature" "+nooddspreg"
// CC1-SAME:      "-target-feature" "+noabicalls"
// CC1-SAME:      "-target-abi" "eabi"
// CC1-SAME:      "-mllvm" "-mgpopt"

// RUN: %clang --target=mipsel-unknown-elf -mabi=eabi -msingle-float -E -dM \
// RUN:   -x c /dev/null | FileCheck %s --check-prefix=MACROS
// MACROS-NOT: #define _MIPS_SIM
// MACROS-NOT: #define __mips_abicalls
// MACROS:     #define __mips_eabi 1

// The EABI does not use abicalls, so GNU as is not given -call_nonpic.
// RUN: %clang --target=mipsel-unknown-elf -mabi=eabi -march=mips2 \
// RUN:   -msingle-float -fno-integrated-as -### -c %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=AS
// AS:     as{{(.exe)?}}" "-march" "mips2" "-mabi" "eabi" "-mno-shared"
// AS-NOT: "-call_nonpic"
// AS-NOT: "-mfpxx"

// -mabicalls and position-independent code are not supported.
// RUN: not %clang --target=mipsel-unknown-elf -mabi=eabi -msingle-float \
// RUN:   -mabicalls -### -c %s 2>&1 | FileCheck %s --check-prefix=ABICALLS
// ABICALLS: error: invalid argument '-mabicalls' not allowed with '-mabi=eabi'
// RUN: not %clang --target=mipsel-unknown-elf -mabi=eabi -msingle-float \
// RUN:   -fpic -### -c %s 2>&1 | FileCheck %s --check-prefix=PIC
// PIC: error: invalid argument '-fpic' not allowed with '-mabi=eabi'
// PIC-NOT: error:

// Only the 32-bit EABI with single-float or soft-float is supported.
// RUN: not %clang --target=mipsel-unknown-elf -mabi=eabi -fsyntax-only %s \
// RUN:   2>&1 | FileCheck %s --check-prefix=DOUBLE
// DOUBLE: error: the EABI requires '-msingle-float' or '-msoft-float'
// RUN: not %clang --target=mipsel-unknown-elf -mabi=eabi -march=mips3 \
// RUN:   -msingle-float -fsyntax-only %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=CPU64
// CPU64: error: ABI 'eabi' is not supported on CPU 'mips3'
// RUN: not %clang --target=mips64el-unknown-elf -mabi=eabi -march=mips2 \
// RUN:   -msingle-float -fsyntax-only %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=TRIPLE64
// TRIPLE64: error: ABI 'eabi' is not supported for 'mips64el-{{.*}}'
// RUN: not %clang --target=mipsel-unknown-elf -mabi=eabi -msingle-float \
// RUN:   -mfpxx -fsyntax-only %s 2>&1 | FileCheck %s --check-prefix=FPXX
// FPXX: error: '-mfpxx' can only be used with the 'o32' ABI
