// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu niagara4 -emit-llvm-only -verify -DVIS4 %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu ultrasparc3 -emit-llvm-only -verify -DVIS3B %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu ultrasparc3 -target-feature +vis3b -emit-llvm-only -verify -DVIS3 %s
// RUN: %clang_cc1 -triple sparcv9-unknown-linux-gnu -target-cpu m8 -target-feature -fpcmpshl -emit-llvm-only -verify -DFPCMPSHL %s

typedef unsigned char v8qi __attribute__((vector_size(8)));
typedef short v4hi __attribute__((vector_size(8)));

#ifdef VIS4
v8qi max(v8qi a, v8qi b) {
  return __builtin_vis_fpmax8(a, b); // expected-error {{'__builtin_vis_fpmax8' needs target feature vis4}}
}
#endif

#ifdef VIS3B
long long add64(long long a, long long b) {
  return __builtin_vis_fpadd64(a, b); // expected-error {{'__builtin_vis_fpadd64' needs target feature vis3b}}
}
#endif

// VIS 3B is a subset of VIS 3, so vis3b does not give the rest of VIS 3.
#ifdef VIS3
v4hi mean(v4hi a, v4hi b) {
  return __builtin_vis_fmean16(a, b); // expected-error {{'__builtin_vis_fmean16' needs target feature vis3}}
}
long long add64(long long a, long long b) { return __builtin_vis_fpadd64(a, b); }
#endif

// dictunp and fpcmpshl are separate features.
#ifdef FPCMPSHL
v8qi unpack(double a) { return __builtin_vis_dictunpack8(a, 2); }
long cmpshl(v8qi a, v8qi b) {
  return __builtin_vis_fpcmpeq8shl(a, b, 1); // expected-error {{'__builtin_vis_fpcmpeq8shl' needs target feature fpcmpshl}}
}
#endif
