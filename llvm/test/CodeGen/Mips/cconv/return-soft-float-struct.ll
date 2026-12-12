; RUN: llc -mtriple=mips64-linux-gnu -relocation-model=static -target-abi n32 \
; RUN:     -mattr=+soft-float < %s | FileCheck --check-prefix=ALL %s
; RUN: llc -mtriple=mips64el-linux-gnu -relocation-model=static -target-abi n32 \
; RUN:     -mattr=+soft-float < %s | FileCheck --check-prefix=ALL %s
; RUN: llc -mtriple=mips64-linux-gnu -relocation-model=static -target-abi n64 \
; RUN:     -mattr=+soft-float < %s | FileCheck --check-prefix=ALL %s
; RUN: llc -mtriple=mips64el-linux-gnu -relocation-model=static -target-abi n64 \
; RUN:     -mattr=+soft-float < %s | FileCheck --check-prefix=ALL %s

; With soft-float, GCC returns a structure that has one or two floating-point
; fields in $2 and $4, each field as if it was returned on its own, so a float
; is in the low 32 bits of its register on both byte orders. A structure that
; holds a long double is returned in $2 and $3, a plain long double in $2 and
; $4. Clang marks the structure returns inreg.

@ff = global {float, float} zeroinitializer
@dd = global {double, double} zeroinitializer
@fd = global {float, double} zeroinitializer
@df = global {double, float} zeroinitializer
@f = global {float} zeroinitializer
@sq = global {fp128} zeroinitializer
@q = global fp128 zeroinitializer

define inreg {float, float} @ret_ff() nounwind {
; ALL-LABEL: ret_ff:
; ALL-DAG:     lw $2, {{.*}}
; ALL-DAG:     lw $4, {{.*}}
; ALL-DAG:     jr $ra
; ALL:         .end ret_ff
  %v = load {float, float}, ptr @ff
  ret {float, float} %v
}

define inreg {double, double} @ret_dd() nounwind {
; ALL-LABEL: ret_dd:
; ALL-DAG:     ld $2, {{.*}}
; ALL-DAG:     ld $4, {{.*}}
; ALL-DAG:     jr $ra
; ALL:         .end ret_dd
  %v = load {double, double}, ptr @dd
  ret {double, double} %v
}

define inreg {float, double} @ret_fd() nounwind {
; ALL-LABEL: ret_fd:
; ALL-DAG:     lw $2, {{.*}}
; ALL-DAG:     ld $4, {{.*}}
; ALL-DAG:     jr $ra
; ALL:         .end ret_fd
  %v = load {float, double}, ptr @fd
  ret {float, double} %v
}

define inreg {double, float} @ret_df() nounwind {
; ALL-LABEL: ret_df:
; ALL-DAG:     ld $2, {{.*}}
; ALL-DAG:     lw $4, {{.*}}
; ALL-DAG:     jr $ra
; ALL:         .end ret_df
  %v = load {double, float}, ptr @df
  ret {double, float} %v
}

define inreg {float} @ret_f() nounwind {
; ALL-LABEL: ret_f:
; ALL:         lw $2, {{.*}}
; ALL-NOT:     dsll $2
; ALL:         .end ret_f
  %v = load {float}, ptr @f
  ret {float} %v
}

define inreg {fp128} @ret_sq() nounwind {
; ALL-LABEL: ret_sq:
; ALL-DAG:     ld $2, {{.*}}
; ALL-DAG:     ld $3, {{.*}}
; ALL-DAG:     jr $ra
; ALL:         .end ret_sq
  %v = load {fp128}, ptr @sq
  ret {fp128} %v
}

define fp128 @ret_q() nounwind {
; ALL-LABEL: ret_q:
; ALL-DAG:     ld $2, {{.*}}
; ALL-DAG:     ld $4, {{.*}}
; ALL-DAG:     jr $ra
; ALL:         .end ret_q
  %v = load fp128, ptr @q
  ret fp128 %v
}

declare inreg {float, float} @ext_ff()

define void @call_ff() nounwind {
; ALL-LABEL: call_ff:
; ALL:         jal ext_ff
; ALL-DAG:     sw $2, {{.*}}
; ALL-DAG:     sw $4, {{.*}}
; ALL:         .end call_ff
  %v = call inreg {float, float} @ext_ff()
  store {float, float} %v, ptr @ff
  ret void
}
