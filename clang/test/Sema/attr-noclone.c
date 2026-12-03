// RUN: %clang_cc1 -fsyntax-only -verify %s
// RUN: %clang_cc1 -fsyntax-only -verify -x c++ %s

#if !__has_attribute(noclone)
#error "noclone attribute not supported"
#endif

int var __attribute__((noclone)); // expected-warning {{'noclone' attribute only applies to functions}}

void f1(void) __attribute__((noclone));
__attribute__((noinline, noclone)) void f2(void) {}
void f3(void) __attribute__((noclone(1))); // expected-error {{'noclone' attribute takes no arguments}}

#ifdef __cplusplus
[[gnu::noclone]] void f4();
#endif
