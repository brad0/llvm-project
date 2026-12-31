// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu m8 -fsyntax-only -verify=sparc64 %s
// RUN: %clang_cc1 -triple sparc-unknown-linux-gnu -target-cpu m8 -fsyntax-only -verify=sparc32 %s

typedef unsigned char v8qi __attribute__((vector_size(8)));
typedef short v4hi __attribute__((vector_size(8)));
typedef int v2si __attribute__((vector_size(8)));

long edge(void *a, void *b) {
  return __builtin_vis_edge8(a, b); // sparc32-error {{this builtin is only available on 64-bit targets}}
}

long cmp(v4hi a, v4hi b) {
  return __builtin_vis_fcmpgt16(a, b); // sparc32-error {{this builtin is only available on 64-bit targets}}
}

v2si shift(v2si a, v2si b) {
  return __builtin_vis_fsll32(a, b); // sparc32-error {{this builtin is only available on 64-bit targets}}
}

v4hi add(v4hi a, v4hi b) {
  return __builtin_vis_fpadd16(a, b);
}

v2si add32(v2si a, v2si b) {
  return __builtin_vis_fpadd32(a, b);
}

v8qi unpack(double a, int n) {
  (void)__builtin_vis_dictunpack8(a, 32); // sparc64-error {{argument value 32 is outside the valid range [0, 31]}} \
                                          // sparc32-error {{this builtin is only available on 64-bit targets}}
  return __builtin_vis_dictunpack8(a, n); // sparc64-error {{argument to '__builtin_vis_dictunpack8' must be a constant integer}} \
                                          // sparc32-error {{argument to '__builtin_vis_dictunpack8' must be a constant integer}}
}

long cmpshl(v8qi a, v8qi b) {
  return __builtin_vis_fpcmpeq8shl(a, b, 4); // sparc64-error {{argument value 4 is outside the valid range [0, 3]}} \
                                             // sparc32-error {{this builtin is only available on 64-bit targets}}
}
