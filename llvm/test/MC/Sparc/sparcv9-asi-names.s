! RUN: llvm-mc %s -triple=sparcv9 -show-encoding | FileCheck %s --check-prefix=V9

!! Short names
! V9: casxa [%i0] #ASI_N, %l6, %o2            ! encoding: [0xd5,0xf6,0x00,0x96]
casxa [%i0] #ASI_N, %l6, %o2
! V9: casxa [%i0] #ASI_N_L, %l6, %o2          ! encoding: [0xd5,0xf6,0x01,0x96]
casxa [%i0] #ASI_N_L, %l6, %o2
! V9: casxa [%i0] #ASI_AIUP, %l6, %o2         ! encoding: [0xd5,0xf6,0x02,0x16]
casxa [%i0] #ASI_AIUP, %l6, %o2
! V9: casxa [%i0] #ASI_AIUS, %l6, %o2         ! encoding: [0xd5,0xf6,0x02,0x36]
casxa [%i0] #ASI_AIUS, %l6, %o2
! V9: casxa [%i0] #ASI_AIUP_L, %l6, %o2       ! encoding: [0xd5,0xf6,0x03,0x16]
casxa [%i0] #ASI_AIUP_L, %l6, %o2
! V9: casxa [%i0] #ASI_AIUS_L, %l6, %o2       ! encoding: [0xd5,0xf6,0x03,0x36]
casxa [%i0] #ASI_AIUS_L, %l6, %o2
! V9: casx [%i0], %l6, %o2                    ! encoding: [0xd5,0xf6,0x10,0x16]
casxa [%i0] #ASI_P, %l6, %o2
! V9: casxa [%i0] #ASI_S, %l6, %o2            ! encoding: [0xd5,0xf6,0x10,0x36]
casxa [%i0] #ASI_S, %l6, %o2
! V9: casxa [%i0] #ASI_PNF, %l6, %o2          ! encoding: [0xd5,0xf6,0x10,0x56]
casxa [%i0] #ASI_PNF, %l6, %o2
! V9: casxa [%i0] #ASI_SNF, %l6, %o2          ! encoding: [0xd5,0xf6,0x10,0x76]
casxa [%i0] #ASI_SNF, %l6, %o2
! V9: casxl [%i0], %l6, %o2                   ! encoding: [0xd5,0xf6,0x11,0x16]
casxa [%i0] #ASI_P_L, %l6, %o2
! V9: casxa [%i0] #ASI_S_L, %l6, %o2          ! encoding: [0xd5,0xf6,0x11,0x36]
casxa [%i0] #ASI_S_L, %l6, %o2
! V9: casxa [%i0] #ASI_PNF_L, %l6, %o2        ! encoding: [0xd5,0xf6,0x11,0x56]
casxa [%i0] #ASI_PNF_L, %l6, %o2
! V9: casxa [%i0] #ASI_SNF_L, %l6, %o2        ! encoding: [0xd5,0xf6,0x11,0x76]
casxa [%i0] #ASI_SNF_L, %l6, %o2

!! Long names
! V9: casxa [%i0] #ASI_N, %l6, %o2            ! encoding: [0xd5,0xf6,0x00,0x96]
casxa [%i0] #ASI_NUCLEUS, %l6, %o2
! V9: casxa [%i0] #ASI_N_L, %l6, %o2          ! encoding: [0xd5,0xf6,0x01,0x96]
casxa [%i0] #ASI_NUCLEUS_LITTLE, %l6, %o2
! V9: casxa [%i0] #ASI_AIUP, %l6, %o2         ! encoding: [0xd5,0xf6,0x02,0x16]
casxa [%i0] #ASI_AS_IF_USER_PRIMARY, %l6, %o2
! V9: casxa [%i0] #ASI_AIUS, %l6, %o2         ! encoding: [0xd5,0xf6,0x02,0x36]
casxa [%i0] #ASI_AS_IF_USER_SECONDARY, %l6, %o2
! V9: casxa [%i0] #ASI_AIUP_L, %l6, %o2       ! encoding: [0xd5,0xf6,0x03,0x16]
casxa [%i0] #ASI_AS_IF_USER_PRIMARY_LITTLE, %l6, %o2
! V9: casxa [%i0] #ASI_AIUS_L, %l6, %o2       ! encoding: [0xd5,0xf6,0x03,0x36]
casxa [%i0] #ASI_AS_IF_USER_SECONDARY_LITTLE, %l6, %o2
! V9: casx [%i0], %l6, %o2                    ! encoding: [0xd5,0xf6,0x10,0x16]
casxa [%i0] #ASI_PRIMARY, %l6, %o2
! V9: casxa [%i0] #ASI_S, %l6, %o2            ! encoding: [0xd5,0xf6,0x10,0x36]
casxa [%i0] #ASI_SECONDARY, %l6, %o2
! V9: casxa [%i0] #ASI_PNF, %l6, %o2          ! encoding: [0xd5,0xf6,0x10,0x56]
casxa [%i0] #ASI_PRIMARY_NOFAULT, %l6, %o2
! V9: casxa [%i0] #ASI_SNF, %l6, %o2          ! encoding: [0xd5,0xf6,0x10,0x76]
casxa [%i0] #ASI_SECONDARY_NOFAULT, %l6, %o2
! V9: casxl [%i0], %l6, %o2                   ! encoding: [0xd5,0xf6,0x11,0x16]
casxa [%i0] #ASI_PRIMARY_LITTLE, %l6, %o2
! V9: casxa [%i0] #ASI_S_L, %l6, %o2          ! encoding: [0xd5,0xf6,0x11,0x36]
casxa [%i0] #ASI_SECONDARY_LITTLE, %l6, %o2
! V9: casxa [%i0] #ASI_PNF_L, %l6, %o2        ! encoding: [0xd5,0xf6,0x11,0x56]
casxa [%i0] #ASI_PRIMARY_NOFAULT_LITTLE, %l6, %o2
! V9: casxa [%i0] #ASI_SNF_L, %l6, %o2        ! encoding: [0xd5,0xf6,0x11,0x76]
casxa [%i0] #ASI_SECONDARY_NOFAULT_LITTLE, %l6, %o2

!! The partial store ASIs
! V9: stda %f2, [%o0+%o1] #ASI_PST8_P ! encoding: [0xc5,0xba,0x18,0x09]
stda %f2, [%o0+%o1] #ASI_PST8_P
! V9: stda %f2, [%o0+%o1] #ASI_PST8_S ! encoding: [0xc5,0xba,0x18,0x29]
stda %f2, [%o0+%o1] #ASI_PST8_S
! V9: stda %f2, [%o0+%o1] #ASI_PST16_P ! encoding: [0xc5,0xba,0x18,0x49]
stda %f2, [%o0+%o1] #ASI_PST16_P
! V9: stda %f2, [%o0+%o1] #ASI_PST16_S ! encoding: [0xc5,0xba,0x18,0x69]
stda %f2, [%o0+%o1] #ASI_PST16_S
! V9: stda %f2, [%o0+%o1] #ASI_PST32_P ! encoding: [0xc5,0xba,0x18,0x89]
stda %f2, [%o0+%o1] #ASI_PST32_P
! V9: stda %f2, [%o0+%o1] #ASI_PST32_S ! encoding: [0xc5,0xba,0x18,0xa9]
stda %f2, [%o0+%o1] #ASI_PST32_S
! V9: stda %f2, [%o0+%o1] #ASI_PST8_PL ! encoding: [0xc5,0xba,0x19,0x09]
stda %f2, [%o0+%o1] #ASI_PST8_PL
! V9: stda %f2, [%o0+%o1] #ASI_PST8_SL ! encoding: [0xc5,0xba,0x19,0x29]
stda %f2, [%o0+%o1] #ASI_PST8_SL
! V9: stda %f2, [%o0+%o1] #ASI_PST16_PL ! encoding: [0xc5,0xba,0x19,0x49]
stda %f2, [%o0+%o1] #ASI_PST16_PL
! V9: stda %f2, [%o0+%o1] #ASI_PST16_SL ! encoding: [0xc5,0xba,0x19,0x69]
stda %f2, [%o0+%o1] #ASI_PST16_SL
! V9: stda %f2, [%o0+%o1] #ASI_PST32_PL ! encoding: [0xc5,0xba,0x19,0x89]
stda %f2, [%o0+%o1] #ASI_PST32_PL
! V9: stda %f2, [%o0+%o1] #ASI_PST32_SL ! encoding: [0xc5,0xba,0x19,0xa9]
stda %f2, [%o0+%o1] #ASI_PST32_SL
