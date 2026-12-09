// RUN: %clang_cc1 -triple mipsel-unknown-elf -target-abi eabi \
// RUN:   -mrelocation-model static -target-feature +single-float \
// RUN:   -emit-llvm -o - %s | FileCheck %s

// Check C++ classes with the 32-bit EABI, as implemented by GCC's -mabi=eabi.

// Empty bases are ignored when looking for the mode of a class, so this is
// passed like a float.
struct Empty {};
struct Derived : Empty { float f; };
// CHECK-LABEL: define{{.*}} float @_Z9f_derivedi7Derived(i32 noundef signext %x, float %d.coerce)
float f_derived(int x, Derived d) { return d.f; }

// So is a class with a constructor.
struct WithCtor {
  float f;
  WithCtor(float x) : f(x) {}
};
// CHECK-LABEL: define{{.*}} float @_Z10f_withctori8WithCtor(i32 noundef signext %x, float %v.coerce)
float f_withctor(int x, WithCtor v) { return v.f; }

// A class that is not trivially copyable is passed by reference, and the
// caller makes the copy.
struct NonTrivial {
  int a;
  NonTrivial(const NonTrivial &);
  ~NonTrivial();
};
// CHECK-LABEL: define{{.*}} i32 @_Z12f_nontriviali10NonTrivial(i32 noundef signext %x, ptr {{.*}}dereferenceable(4) %n)
int f_nontrivial(int x, NonTrivial n) { return n.a; }

// An empty class takes up an argument slot.
// CHECK-LABEL: define{{.*}} i32 @_Z7f_empty5Emptyi(i8 %e.coerce, i32 noundef signext %b)
int f_empty(Empty e, int b) { return b; }
