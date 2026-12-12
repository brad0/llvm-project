// RUN: %clang_cc1 -triple mips-unknown-linux-gnu -emit-llvm %s -o - \
// RUN:   | FileCheck %s -DREG=4 -DPTR=4
// RUN: %clang_cc1 -triple mips64-unknown-linux-gnuabin32 -target-abi n32 \
// RUN:   -emit-llvm %s -o - | FileCheck %s -DREG=8 -DPTR=4
// RUN: %clang_cc1 -triple mips64-unknown-linux-gnuabi64 -target-abi n64 \
// RUN:   -emit-llvm %s -o - | FileCheck %s -DREG=8 -DPTR=8

// Like GCC, every register has the size of a GPR, 4 bytes for O32 and 8 bytes
// for N32 and N64. Column 66, the alternate return column for signal frames,
// has the size of a pointer.

static unsigned char dwarf_reg_size_table[182];

int test(void) {
  __builtin_init_dwarf_reg_size_table(dwarf_reg_size_table);

  return __builtin_dwarf_sp_column();
}

// CHECK-LABEL: define{{.*}} i32 @test()
// CHECK:       store i8 [[REG]], ptr @dwarf_reg_size_table, align 1
// CHECK-NEXT:  store i8 [[REG]], ptr getelementptr inbounds nuw (i8, ptr @dwarf_reg_size_table, {{i32|i64}} 1), align 1
// CHECK:       store i8 [[REG]], ptr getelementptr inbounds nuw (i8, ptr @dwarf_reg_size_table, {{i32|i64}} 65), align 1
// CHECK-NEXT:  store i8 [[PTR]], ptr getelementptr inbounds nuw (i8, ptr @dwarf_reg_size_table, {{i32|i64}} 66), align 1
// CHECK-NEXT:  store i8 [[REG]], ptr getelementptr inbounds nuw (i8, ptr @dwarf_reg_size_table, {{i32|i64}} 80), align 1
// CHECK:       store i8 [[REG]], ptr getelementptr inbounds nuw (i8, ptr @dwarf_reg_size_table, {{i32|i64}} 181), align 1
// CHECK-NEXT:  ret i32 29
