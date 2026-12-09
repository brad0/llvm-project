// RUN: %clang_cc1 -triple mipsel-unknown-elf -target-abi eabi \
// RUN:   -mrelocation-model static -target-feature +single-float \
// RUN:   -emit-llvm -o - %s | FileCheck %s --check-prefixes=CHECK,LE
// RUN: %clang_cc1 -triple mips-unknown-elf -target-abi eabi \
// RUN:   -mrelocation-model static -target-feature +soft-float \
// RUN:   -emit-llvm -o - %s | FileCheck %s --check-prefixes=CHECK,BE

// Test argument passing and return values for the 32-bit EABI, as
// implemented by GCC's -mabi=eabi. GCC decides how to pass a value from its
// machine mode rather than its type:
// - Values with the mode of a float, such as "struct { float f; }", are
//   passed like a float.
// - Values larger than a word are passed by reference, unless they have the
//   mode of a 64-bit integer or double. The callee copies named arguments,
//   and the caller copies variable ones.
// - Values of up to two words are returned in registers.

#include <stdarg.h>

struct SF { float f; };
struct SFF { float a, b; };
struct SFA1 { float f[1]; };
struct SNF { struct SF in; };
struct SPF { float f; } __attribute__((packed));
union UF { float f; };
union UFI { float f; int i; };
struct SC3 { char c[3]; };
struct SC6 { char c[6]; };
struct SCS { char c; short s; };
struct SI { int i; };
struct SD { double d; };
struct SLL { long long l; };
struct SII { int a, b; };
struct SII8 { int a, b; } __attribute__((aligned(8)));
union UD { double d; };
union UDL { double d; long long l; };
struct SC7A8 { char c[7]; } __attribute__((aligned(8)));
struct SC8A8 { char c[8]; } __attribute__((aligned(8)));
struct SIII { int a, b, c; };
struct SCFA8 { _Complex float c; } __attribute__((aligned(8)));
struct SFlex { float f; char d[]; };
struct SE {};
typedef int v2si __attribute__((vector_size(8)));
typedef float v2sf __attribute__((vector_size(8)));
typedef short v4hi __attribute__((vector_size(8)));
typedef char v4qi __attribute__((vector_size(4)));
typedef float v1sf __attribute__((vector_size(4)));
typedef int v4si __attribute__((vector_size(16)));
struct SV2SI { v2si v; };
struct SV2SF { v2sf v; };

// CHECK-LABEL: define{{.*}} void @f_scalars(i8 noundef signext %c, i8 noundef zeroext %uc, i16 noundef signext %s, i16 noundef zeroext %us, i32 noundef signext %i, i32 noundef signext %u, i64 noundef signext %ll, float noundef %f, double noundef %d, double noundef %ld, ptr noundef %p)
void f_scalars(signed char c, unsigned char uc, short s, unsigned short us,
               int i, unsigned u, long long ll, float f, double d,
               long double ld, void *p) {}

// Aggregates with the mode of a float are passed like a float.
// CHECK-LABEL: define{{.*}} void @f_float_mode(float %a.coerce, float %b.coerce, float %c.coerce)
void f_float_mode(struct SF a, struct SFA1 b, struct SNF c) {}

// Other values of up to a word are passed in a GPR. Unions only get integer
// modes, and a packed struct is not aligned enough for the mode of a float.
// CHECK-LABEL: define{{.*}} void @f_word(i32 %a.coerce, i32 %b.coerce, i32 %c.coerce, i24 %d.coerce, i32 %e.coerce, i32 %f.coerce, i32 noundef %g.coerce, i32 noundef %h.coerce, i32 noundef %i.coerce, i16 noundef %j.coerce)
void f_word(struct SPF a, union UF b, union UFI c, struct SC3 d, struct SCS e,
            struct SI f, v4qi g, v1sf h, _Complex short i, _Complex char j) {}

// Values with the mode of a 64-bit integer or double are passed by value.
// An aggregate gets that mode if it is aligned enough and has no member that
// forces BLKmode. A vector of integers gets an integer mode.
// CHECK-LABEL: define{{.*}} void @f_dword(i64 %a.coerce, i64 %b.coerce, i64 %c.coerce, i64 %d.coerce, i64 %e.coerce, i64 %f.coerce, i64 noundef %g.coerce, i64 noundef %h.coerce, i64 %i.coerce)
void f_dword(struct SD a, struct SLL b, struct SII8 c, union UD d, union UDL e,
             struct SC8A8 f, v2si g, v4hi h, struct SV2SI i) {}

// Anything else that is larger than a word is passed by reference, and the
// callee makes the copy.
// CHECK-LABEL: define{{.*}} void @f_byref(ptr noundef byref(%struct.SFF) align 4 %0, ptr noundef byref(%struct.SII) align 4 %1, ptr noundef byref(%struct.SC7A8) align 8 %2, ptr noundef byref(%struct.SIII) align 4 %3, ptr noundef byref(%struct.SCFA8) align 8 %4, ptr noundef byref({ float, float }) align 4 %5, ptr noundef byref({ double, double }) align 8 %6, ptr noundef byref({ i32, i32 }) align 4 %7, ptr noundef byref(<2 x float>) align 8 %8, ptr noundef byref(<4 x i32>) align 16 %9, ptr noundef byref(%struct.SV2SF) align 8 %10, ptr noundef byref(%struct.SC6) align 1 %11)
void f_byref(struct SFF a, struct SII b, struct SC7A8 c, struct SIII d,
             struct SCFA8 e, _Complex float f, _Complex double g,
             _Complex int h, v2sf i, v4si j, struct SV2SF k, struct SC6 l) {}

// A struct with a flexible array member gets BLKmode, and an empty struct is
// not passed.
// CHECK-LABEL: define{{.*}} void @f_misc(i32 %a.coerce, i32 noundef signext %b)
void f_misc(struct SFlex a, struct SE e, int b) {}

// The callee copies an argument passed by reference before using it.
// CHECK-LABEL: define{{.*}} i32 @f_modify(ptr noundef byref(%struct.SIII) align 4 %0)
// CHECK:         %s = alloca %struct.SIII, align 4
// CHECK:         call void @llvm.memcpy.p0.p0.i32(ptr align 4 %s, ptr align 4 %0, i32 12, i1 false)
// CHECK:         %a = getelementptr inbounds nuw %struct.SIII, ptr %s, i32 0, i32 0
// CHECK:         store i32 1, ptr %a, align 4
int f_modify(struct SIII s) {
  s.a = 1;
  return s.b;
}

// The caller passes the address of a named argument without making a copy.
void callee_byref(struct SIII);
// CHECK-LABEL: define{{.*}} void @call_named()
// CHECK:         %s = alloca %struct.SIII, align 4
// CHECK-NOT:     alloca
// CHECK:         call void @callee_byref(ptr noundef byref(%struct.SIII) align 4 %s)
void call_named(void) {
  struct SIII s = {1, 2, 3};
  callee_byref(s);
}

// The caller copies a variable argument that is passed by reference. Variable
// arguments are otherwise passed like named ones.
void callee_va(int, ...);
// CHECK-LABEL: define{{.*}} void @call_va()
// CHECK:         %s = alloca %struct.SIII, align 4
// CHECK:         %[[TMP:.*]] = alloca %struct.SIII, align 4
// CHECK:         call void @llvm.memcpy.p0.p0.i32(ptr align 4 %[[TMP]], ptr align 4 %s, i32 12, i1 false)
// CHECK:         call void (i32, ...) @callee_va(i32 noundef signext 4, ptr {{.*}}dereferenceable(12) %[[TMP]], float %{{.*}}, double noundef 1.000000e+00, i64 noundef signext 2)
void call_va(void) {
  struct SIII s = {1, 2, 3};
  struct SF f = {1.0f};
  callee_va(4, s, f, 1.0, 2LL);
}

// Returns.

// CHECK-LABEL: define{{.*}} float @r_sf()
struct SF r_sf(void) { struct SF x = {0}; return x; }
// CHECK-LABEL: define{{.*}} float @r_snf()
struct SNF r_snf(void) { struct SNF x = {{0}}; return x; }
// CHECK-LABEL: define{{.*}} i32 @r_uf()
union UF r_uf(void) { union UF x = {0}; return x; }
// CHECK-LABEL: define{{.*}} i32 @r_spf()
struct SPF r_spf(void) { struct SPF x = {0}; return x; }
// CHECK-LABEL: define{{.*}} { float, float } @r_cf()
_Complex float r_cf(void) { return 0; }
// CHECK-LABEL: define{{.*}} { float, float } @r_scfa8()
struct SCFA8 r_scfa8(void) { struct SCFA8 x = {0}; return x; }
// CHECK-LABEL: define{{.*}} i64 @r_sff()
struct SFF r_sff(void) { struct SFF x = {0}; return x; }
// CHECK-LABEL: define{{.*}} i64 @r_sd()
struct SD r_sd(void) { struct SD x = {0}; return x; }
// CHECK-LABEL: define{{.*}} double @r_d()
double r_d(void) { return 0; }
// CHECK-LABEL: define{{.*}} i64 @r_ll()
long long r_ll(void) { return 0; }
// CHECK-LABEL: define{{.*}} i24 @r_sc3()
struct SC3 r_sc3(void) { struct SC3 x = {0}; return x; }
// CHECK-LABEL: define{{.*}} i48 @r_sc6()
struct SC6 r_sc6(void) { struct SC6 x = {0}; return x; }
// CHECK-LABEL: define{{.*}} i32 @r_cshort()
_Complex short r_cshort(void) { return 0; }
// CHECK-LABEL: define{{.*}} { i32, i32 } @r_cint()
_Complex int r_cint(void) { return 0; }
// CHECK-LABEL: define{{.*}} i64 @r_v2sf()
v2sf r_v2sf(void) { v2sf x = {0}; return x; }
// CHECK-LABEL: define{{.*}} i32 @r_v1sf()
v1sf r_v1sf(void) { v1sf x = {0}; return x; }
// CHECK-LABEL: define{{.*}} void @r_se()
struct SE r_se(void) { struct SE x; return x; }
// CHECK-LABEL: define{{.*}} signext i8 @r_char()
signed char r_char(void) { return 0; }

// Values larger than two words are returned in memory.
// CHECK-LABEL: define{{.*}} void @r_siii(ptr dead_on_unwind noalias writable sret(%struct.SIII) align 4 %agg.result)
struct SIII r_siii(void) { struct SIII x = {0}; return x; }
// CHECK-LABEL: define{{.*}} void @r_cdouble(ptr dead_on_unwind noalias writable sret({ double, double }) align 8 %agg.result)
_Complex double r_cdouble(void) { return 0; }
// CHECK-LABEL: define{{.*}} void @r_v4si(ptr dead_on_unwind noalias writable sret(<4 x i32>) align 16 %agg.result)
v4si r_v4si(void) { v4si x = {0}; return x; }

// va_arg reads a pointer for a value passed by reference.
// CHECK-LABEL: define{{.*}} void @va_byref(ptr dead_on_unwind noalias writable sret(%struct.SIII) align 4 %agg.result, i32 noundef signext %n, ...)
// CHECK:         %argp.cur = load ptr, ptr %ap, align 4
// CHECK:         %argp.next = getelementptr inbounds i8, ptr %argp.cur, i32 4
// CHECK:         store ptr %argp.next, ptr %ap, align 4
// CHECK:         %[[PTR:.*]] = load ptr, ptr %argp.cur, align 4
// CHECK:         call void @llvm.memcpy.p0.p0.i32(ptr align 4 %agg.result, ptr align 4 %[[PTR]], i32 12, i1 false)
struct SIII va_byref(int n, ...) {
  va_list ap;
  va_start(ap, n);
  struct SIII s = va_arg(ap, struct SIII);
  va_end(ap);
  return s;
}

// A 64-bit value is 8-byte aligned in the argument area.
// CHECK-LABEL: define{{.*}} i64 @va_dword(i32 noundef signext %n, ...)
// CHECK:         %argp.cur = load ptr, ptr %ap, align 4
// CHECK:         %[[ADD:.*]] = getelementptr inbounds i8, ptr %argp.cur, i32 7
// CHECK:         %argp.cur.aligned = call ptr @llvm.ptrmask.p0.i32(ptr %[[ADD]], i32 -8)
// CHECK:         %argp.next = getelementptr inbounds i8, ptr %argp.cur.aligned, i32 8
struct SD va_dword(int n, ...) {
  va_list ap;
  va_start(ap, n);
  struct SD s = va_arg(ap, struct SD);
  va_end(ap);
  return s;
}

// A value smaller than a word is padded downward, so on big-endian targets
// it is at the end of its slot.
// CHECK-LABEL: define{{.*}} i24 @va_small(i32 noundef signext %n, ...)
// CHECK:         %argp.cur = load ptr, ptr %ap, align 4
// CHECK:         %argp.next = getelementptr inbounds i8, ptr %argp.cur, i32 4
// CHECK:         store ptr %argp.next, ptr %ap, align 4
// BE:            getelementptr inbounds i8, ptr %argp.cur, i32 1
// LE-NOT:        getelementptr inbounds i8, ptr %argp.cur, i32 1
struct SC3 va_small(int n, ...) {
  va_list ap;
  va_start(ap, n);
  struct SC3 s = va_arg(ap, struct SC3);
  va_end(ap);
  return s;
}
