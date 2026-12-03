// REQUIRES: aarch64-registered-target
/// cc1 -enable-tlsdesc (due to -mtls-dialect=desc or the default) enables
/// TLSDESC. Without it, the traditional general dynamic sequence is used.
// RUN: %clang_cc1 -triple aarch64-linux-gnu -S -mrelocation-model pic -pic-level 1 -enable-tlsdesc %s -o - | FileCheck %s --check-prefix=DESC
// RUN: %clang_cc1 -triple aarch64-linux-gnu -S -mrelocation-model pic -pic-level 1 %s -o - | FileCheck %s --check-prefix=NODESC

__thread int x;

// DESC:       :tlsdesc:x
// DESC-NOT:   :tlsgd:x
// NODESC:     :tlsgd:x
// NODESC:     bl __tls_get_addr
// NODESC-NOT: :tlsdesc:x
int use() {
  return x;
}
