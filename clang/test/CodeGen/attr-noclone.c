// RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -O1 -disable-llvm-passes \
// RUN:   -emit-llvm -o - %s | FileCheck %s

// CHECK: define{{.*}} i32 @no_attr({{.*}}) [[NO_ATTR:#[0-9]+]]
int no_attr(int x) { return x + 1; }

// CHECK: define{{.*}} i32 @with_noclone({{.*}}) [[NOCLONE:#[0-9]+]]
__attribute__((noclone)) int with_noclone(int x) { return x + 2; }

// CHECK: define{{.*}} i32 @with_noinline_noclone({{.*}}) [[NOINLINE_NOCLONE:#[0-9]+]]
__attribute__((noinline, noclone)) int with_noinline_noclone(int x) {
  return x + 3;
}

// CHECK: define{{.*}} i32 @redecl({{.*}}) [[NOCLONE]]
int redecl(int x) __attribute__((noclone));
int redecl(int x) { return x + 4; }

// CHECK:      attributes [[NO_ATTR]] = {
// CHECK-NOT:  noclone
// CHECK-SAME: }{{$}}
// CHECK:      attributes [[NOCLONE]] = { {{.*}}noclone
// CHECK-NOT:  noinline
// CHECK-SAME: }{{$}}
// CHECK:      attributes [[NOINLINE_NOCLONE]] = { {{.*}}noclone{{.*}}noinline
