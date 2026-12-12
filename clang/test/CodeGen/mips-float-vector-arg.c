// RUN: %clang_cc1 -triple mips64-unknown-linux-gnu -target-abi n64 -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=ALL,NEW
// RUN: %clang_cc1 -triple mips64-unknown-linux-gnu -target-abi n32 -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=ALL,NEW
// RUN: %clang_cc1 -triple mips64el-unknown-linux-gnu -target-abi n64 -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefixes=ALL,NEW
// RUN: %clang_cc1 -triple mips64-unknown-linux-gnu -target-abi n64 -emit-llvm -o - %s \
// RUN:   -fclang-abi-compat=23 | FileCheck %s --check-prefixes=ALL,COMPAT23
// RUN: %clang_cc1 -triple mips-unknown-linux-gnu -emit-llvm -o - %s \
// RUN:   | FileCheck %s --check-prefix=O32

// On N32/N64, GCC passes a vector of one float in the low bits of a GPR, not
// in the upper bits like other small vectors. On the stack it goes at the start
// of the slot like other vectors. A variadic one stays in the upper bits, where
// va_arg reads it.

typedef float v1sf __attribute__((vector_size(4)));
typedef int v1si __attribute__((vector_size(4)));

// NEW-LABEL: define{{.*}} void @f_v1sf(i32 noundef %x.coerce)
// COMPAT23-LABEL: define{{.*}} void @f_v1sf(i32 inreg noundef %x.coerce)
// O32-LABEL: define{{.*}} void @f_v1sf(i32 inreg noundef %x.coerce)
void f_v1sf(v1sf x) {}

// ALL-LABEL: define{{.*}} void @f_v1si(i32 inreg noundef %x.coerce)
void f_v1si(v1si x) {}

// ALL-LABEL: define{{.*}} void @f_v1sf_stack(
// ALL-SAME:      i64 noundef signext %h, i32 inreg noundef %x.coerce)
void f_v1sf_stack(long long a, long long b, long long c, long long d,
                  long long e, long long f, long long g, long long h,
                  v1sf x) {}

extern void take(v1sf);
extern void takev(int, ...);

// ALL-LABEL: define{{.*}} void @call(
// NEW:         call void @take(i32 noundef %{{.*}})
// COMPAT23:    call void @take(i32 inreg noundef %{{.*}})
// ALL:         call void (i32, ...) @takev(i32 noundef signext 1, i32 inreg noundef %{{.*}})
void call(v1sf x) {
  take(x);
  takev(1, x);
}
