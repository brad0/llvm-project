! RUN: not llvm-mc %s -triple=sparcv9 -show-encoding 2>&1 | FileCheck %s --check-prefixes=NO-HPR --implicit-check-not=error:
! RUN: llvm-mc %s -triple=sparcv9 -mattr=+vis,+sparc5 -show-encoding | FileCheck %s --check-prefixes=HPR
! RUN: not llvm-mc %s -triple=sparcv9 -mattr=+vis -filetype=null 2>&1 | FileCheck %s --check-prefixes=NO-SPARC5 --implicit-check-not=error:

!! Hyperprivileged register instructions.

!! rdhpr.
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hpstate, %g1 ! encoding: [0x83,0x48,0x00,0x00]
rdhpr %hpstate,%g1
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %htstate, %g2 ! encoding: [0x85,0x48,0x40,0x00]
rdhpr %htstate,%g2
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hintp, %g3 ! encoding: [0x87,0x48,0xc0,0x00]
rdhpr %hintp,%g3
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %htba, %g4 ! encoding: [0x89,0x49,0x40,0x00]
rdhpr %htba,%g4
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hver, %g5 ! encoding: [0x8b,0x49,0x80,0x00]
rdhpr %hver,%g5
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hstick_offset, %g6 ! encoding: [0x8d,0x4f,0x00,0x00]
rdhpr %hstick_offset,%g6
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hstick_enable, %g5 ! encoding: [0x8b,0x4f,0x40,0x00]
rdhpr %hstick_enable,%g5
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hstick_cmpr, %g4 ! encoding: [0x89,0x4f,0xc0,0x00]
rdhpr %hstick_cmpr,%g4
! NO-SPARC5: :[[#@LINE+3]]:8: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hmcdper, %g6 ! encoding: [0x8d,0x4d,0xc0,0x00]
rdhpr %hmcdper,%g6
! NO-SPARC5: :[[#@LINE+3]]:8: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hmcddfr, %g5 ! encoding: [0x8b,0x4e,0x00,0x00]
rdhpr %hmcddfr,%g5
! NO-SPARC5: :[[#@LINE+3]]:8: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: rdhpr %hva_mask_nz, %g4 ! encoding: [0x89,0x4e,0xc0,0x00]
rdhpr %hva_mask_nz,%g4

!! wrhpr, with the other forms GNU as accepts.
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hpstate ! encoding: [0x81,0x98,0x40,0x02]
wrhpr %g1, %g2, %hpstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hpstate ! encoding: [0x81,0x98,0x40,0x00]
wrhpr %g1, %hpstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hpstate ! encoding: [0x81,0x98,0x62,0x9a]
wrhpr %g1,666, %hpstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hpstate ! encoding: [0x81,0x98,0x62,0x9a]
wrhpr 666, %g1, %hpstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hpstate ! encoding: [0x81,0x98,0x22,0x9a]
wrhpr 666, %hpstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %htstate ! encoding: [0x83,0x98,0x40,0x02]
wrhpr %g1, %g2, %htstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %htstate ! encoding: [0x83,0x98,0x40,0x00]
wrhpr %g1, %htstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %htstate ! encoding: [0x83,0x98,0x62,0x9a]
wrhpr %g1,666, %htstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %htstate ! encoding: [0x83,0x98,0x62,0x9a]
wrhpr 666, %g1, %htstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %htstate ! encoding: [0x83,0x98,0x22,0x9a]
wrhpr 666, %htstate
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hintp ! encoding: [0x87,0x98,0x40,0x02]
wrhpr %g1, %g2, %hintp
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hintp ! encoding: [0x87,0x98,0x40,0x00]
wrhpr %g1, %hintp
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hintp ! encoding: [0x87,0x98,0x62,0x9a]
wrhpr %g1,666, %hintp
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hintp ! encoding: [0x87,0x98,0x62,0x9a]
wrhpr 666, %g1, %hintp
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hintp ! encoding: [0x87,0x98,0x22,0x9a]
wrhpr 666, %hintp
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %htba ! encoding: [0x8b,0x98,0x40,0x02]
wrhpr %g1, %g2, %htba
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %htba ! encoding: [0x8b,0x98,0x40,0x00]
wrhpr %g1, %htba
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %htba ! encoding: [0x8b,0x98,0x62,0x9a]
wrhpr %g1,666, %htba
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %htba ! encoding: [0x8b,0x98,0x62,0x9a]
wrhpr 666, %g1, %htba
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %htba ! encoding: [0x8b,0x98,0x22,0x9a]
wrhpr 666, %htba
! NO-SPARC5: :[[#@LINE+3]]:18: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hmcdper ! encoding: [0xaf,0x98,0x40,0x02]
wrhpr %g1, %g2, %hmcdper
! NO-SPARC5: :[[#@LINE+3]]:13: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hmcdper ! encoding: [0xaf,0x98,0x40,0x00]
wrhpr %g1, %hmcdper
! NO-SPARC5: :[[#@LINE+3]]:17: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hmcdper ! encoding: [0xaf,0x98,0x62,0x9a]
wrhpr %g1,666, %hmcdper
! NO-SPARC5: :[[#@LINE+3]]:18: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hmcdper ! encoding: [0xaf,0x98,0x62,0x9a]
wrhpr 666, %g1, %hmcdper
! NO-SPARC5: :[[#@LINE+3]]:13: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hmcdper ! encoding: [0xaf,0x98,0x22,0x9a]
wrhpr 666, %hmcdper
! NO-SPARC5: :[[#@LINE+3]]:18: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hmcddfr ! encoding: [0xb1,0x98,0x40,0x02]
wrhpr %g1, %g2, %hmcddfr
! NO-SPARC5: :[[#@LINE+3]]:13: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hmcddfr ! encoding: [0xb1,0x98,0x40,0x00]
wrhpr %g1, %hmcddfr
! NO-SPARC5: :[[#@LINE+3]]:17: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hmcddfr ! encoding: [0xb1,0x98,0x62,0x9a]
wrhpr %g1,666, %hmcddfr
! NO-SPARC5: :[[#@LINE+3]]:18: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hmcddfr ! encoding: [0xb1,0x98,0x62,0x9a]
wrhpr 666, %g1, %hmcddfr
! NO-SPARC5: :[[#@LINE+3]]:13: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hmcddfr ! encoding: [0xb1,0x98,0x22,0x9a]
wrhpr 666, %hmcddfr
! NO-SPARC5: :[[#@LINE+3]]:18: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hva_mask_nz ! encoding: [0xb7,0x98,0x40,0x02]
wrhpr %g1, %g2, %hva_mask_nz
! NO-SPARC5: :[[#@LINE+3]]:13: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hva_mask_nz ! encoding: [0xb7,0x98,0x40,0x00]
wrhpr %g1, %hva_mask_nz
! NO-SPARC5: :[[#@LINE+3]]:17: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hva_mask_nz ! encoding: [0xb7,0x98,0x62,0x9a]
wrhpr %g1,666, %hva_mask_nz
! NO-SPARC5: :[[#@LINE+3]]:18: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hva_mask_nz ! encoding: [0xb7,0x98,0x62,0x9a]
wrhpr 666, %g1, %hva_mask_nz
! NO-SPARC5: :[[#@LINE+3]]:13: error: invalid register name
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hva_mask_nz ! encoding: [0xb7,0x98,0x22,0x9a]
wrhpr 666, %hva_mask_nz
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hstick_offset ! encoding: [0xb9,0x98,0x40,0x02]
wrhpr %g1, %g2, %hstick_offset
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hstick_offset ! encoding: [0xb9,0x98,0x40,0x00]
wrhpr %g1, %hstick_offset
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hstick_offset ! encoding: [0xb9,0x98,0x62,0x9a]
wrhpr %g1,666, %hstick_offset
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hstick_offset ! encoding: [0xb9,0x98,0x62,0x9a]
wrhpr 666, %g1, %hstick_offset
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hstick_offset ! encoding: [0xb9,0x98,0x22,0x9a]
wrhpr 666, %hstick_offset
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hstick_enable ! encoding: [0xbb,0x98,0x40,0x02]
wrhpr %g1, %g2, %hstick_enable
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hstick_enable ! encoding: [0xbb,0x98,0x40,0x00]
wrhpr %g1, %hstick_enable
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hstick_enable ! encoding: [0xbb,0x98,0x62,0x9a]
wrhpr %g1,666, %hstick_enable
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hstick_enable ! encoding: [0xbb,0x98,0x62,0x9a]
wrhpr 666, %g1, %hstick_enable
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hstick_enable ! encoding: [0xbb,0x98,0x22,0x9a]
wrhpr 666, %hstick_enable
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %g2, %hstick_cmpr ! encoding: [0xbf,0x98,0x40,0x02]
wrhpr %g1, %g2, %hstick_cmpr
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, %hstick_cmpr ! encoding: [0xbf,0x98,0x40,0x00]
wrhpr %g1, %hstick_cmpr
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hstick_cmpr ! encoding: [0xbf,0x98,0x62,0x9a]
wrhpr %g1,666, %hstick_cmpr
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr %g1, 666, %hstick_cmpr ! encoding: [0xbf,0x98,0x62,0x9a]
wrhpr 666, %g1, %hstick_cmpr
! NO-HPR: :[[#@LINE+2]]:1: error: instruction requires a CPU feature not currently enabled
! HPR: wrhpr 666, %hstick_cmpr ! encoding: [0xbf,0x98,0x22,0x9a]
wrhpr 666, %hstick_cmpr
