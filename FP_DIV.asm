  ; --------------------------------------------------
  ;
  ; P_MATH_004_410_FP_DIV
  ;
  ; DIVIDE TWO FLOATING POINT VALUES
  ;
  ; PUSH ARGUMENTS
  ;   TOS   = OPERAND A (DIVIDEND, IEEE 754)
  ;   TOS-1 = OPERAND B (DIVISOR, IEEE 754)
  ;
  ; PULL ARGUMENTS
  ;   TOS = RESULT A/B (IEEE 754)
  ;
  ; RESULT SIGN     = SIGN_A XOR SIGN_B
  ; RESULT EXPONENT = EXP_A - EXP_B + 127
  ; RESULT MANTISSA = MANT_A / MANT_B (24-BIT)
  ;
  ; SPECIAL CASES:
  ;   DIVIDE BY ZERO  -> INFINITY
  ;   ZERO / ANYTHING -> ZERO
  ;   OVERFLOW        -> INFINITY
  ;   UNDERFLOW       -> ZERO
  ;
  ; --------------------------------------------------

R_MATH_004_410_MATH             EQU R11
R_MATH_004_410_DATA             EQU R10
R_MATH_004_410_LCV_L            EQU R15

R_MATH_004_410_SIGN_H           EQU R10
R_MATH_004_410_TEMP_L           EQU R12
R_MATH_004_410_BIAS_EXP_H       EQU R12
R_MATH_004_410_MANT_23_16_H     EQU R13
R_MATH_004_410_MANT_15_8_L      EQU R13
R_MATH_004_410_MANT_7_0_H       EQU R14
R_MATH_004_410_GRD_RND_L        EQU R14

P_MATH_004_410_FP_DIV:

  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R10 + MYB_INT_WORK_PG
  BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  BYTE $FF

  SEX R_INTR_PARM_STACK

  ; -----------------------------------------------
  ; STEP 1: UNPACK BOTH OPERANDS INTO FP_A AND FP_B
  ; -----------------------------------------------

  CALL P_MATH_004_375_FP_UNPACK2

  ; -----------------------------------------------
  ; STEP 2: CHECK FOR DIVIDE BY ZERO
  ;         EXP_B = 0 -> RESULT IS INFINITY
  ; -----------------------------------------------

  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_MATH
  LDI MYB_MATH_FP_B+1
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH       ; D = EXP_B
  LBZ L_MATH_004_410_INF        ; EXP_B = 0 -> DIVIDE BY ZERO

  ; -----------------------------------------------
  ; STEP 3: CHECK FOR ZERO DIVIDEND
  ;         EXP_A = 0 -> RESULT IS ZERO
  ; -----------------------------------------------

  LDI MYB_MATH_FP_A+1
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH       ; D = EXP_A
  LBZ L_MATH_004_410_ZERO       ; EXP_A = 0 -> ZERO / ANYTHING = ZERO

  ; -----------------------------------------------
  ; STEP 4: COMPUTE RESULT SIGN = SIGN_A XOR SIGN_B
  ; -----------------------------------------------

  LDI MYB_MATH_FP_A
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH       ; D = SIGN_A
  STR R_INTR_PARM_STACK         ; SAVE TO PARM STACK
  ;--
  LDI MYB_MATH_FP_B
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH       ; D = SIGN_B
  XOR                           ; D = SIGN_A XOR SIGN_B
  STXD                          ; SAVE RESULT SIGN TO PARM STACK

  ; PARM STACK SO FAR
  ; -----------------------
  ;        RESULT SIGN
  ; TOS -> XXX
  
  ; -----------------------------------------------
  ; STEP 5: COMPUTE RESULT EXPONENT
  ;         = EXP_A - EXP_B + 127
  ; -----------------------------------------------
  
  LDI MYB_MATH_FP_B+1
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH       ; D = EXP_B
  STR R_INTR_PARM_STACK         ; SAVE EXP_B TO PARM STACK SCRATCH
  ;--
  LDI MYB_MATH_FP_A+1
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH       ; D = EXP_A
  SM                            ; D = EXP_A - EXP_B (using [R7]=EXP_B)
  ADI $7F                       ; D = EXP_A - EXP_B + 127
  STR R_INTR_CALL_STACK         ; SAVE RESULT TO CALL STACK SCRATCH
  
  LBNF L_MATH_004_410_ZERO      ; BORROW -> UNDERFLOW -> ZERO
  SMI $FF
  LBZ L_MATH_004_410_INF        ; RESULT = 0xFF -> OVERFLOW -> INF
  
  LDN R_INTR_CALL_STACK
  STXD                          ; SAVE RESULT EXPONENT TO PARM STACK

  ; PARM STACK SO FAR
  ; -----------------------
  ;        RESULT SIGN
  ;        RESULT EXPONENT
  ; TOS -> XXX

  ; PARM STACK NOW HOLDS (TOP TO BOTTOM):
  ;   [R7+1] = RESULT EXPONENT
  ;   [R7+2] = RESULT SIGN

  ; -----------------------------------------------
  ; STEP 6: INITIALISE REMAINDER IN FP_M+2..FP_M+5
  ;         32-BIT SPACE: HIGH BYTE ZERO,
  ;         THEN MANT_A[22:16], [15:8], [7:0]
  ; -----------------------------------------------
  
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_MATH
  LDI MYB_MATH_FP_M+2
  PLO R_MATH_004_410_MATH
  ;--
  LDI $00
  STR R_MATH_004_410_MATH       ; FP_M+2 = 0 (HIGH BYTE OF 32-BIT REM)
  INC R_MATH_004_410_MATH       ; -> FP_M+3

  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_DATA
  LDI MYB_MATH_FP_A+2
  PLO R_MATH_004_410_DATA       ; R10 -> MANT_A[22:16]
  ;--
  LDA R_MATH_004_410_DATA       ; D = MANT_A[22:16]; R10++
  STR R_MATH_004_410_MATH       ; FP_M+3 = MANT_A[22:16]
  ;--
  INC R_MATH_004_410_MATH       ; -> FP_M+4
  ;--
  LDA R_MATH_004_410_DATA       ; D = MANT_A[15:8]; R10++
  STR R_MATH_004_410_MATH       ; FP_M+4 = MANT_A[15:8]
  ;--
  INC R_MATH_004_410_MATH       ; -> FP_M+5
  ;--
  LDN R_MATH_004_410_DATA       ; D = MANT_A[7:0]
  STR R_MATH_004_410_MATH       ; FP_M+5 = MANT_A[7:0]

  ; -----------------------------------------------
  ; STEP 7: INITIALISE QUOTIENT IN R13:R14.1 = 0
  ; -----------------------------------------------
  LDI $00
  PHI R_MATH_004_410_MANT_23_16_H   ; QUOTIENT HIGH   = 0
  PLO R_MATH_004_410_MANT_15_8_L    ; QUOTIENT MID    = 0
  PHI R_MATH_004_410_MANT_7_0_H     ; QUOTIENT LOW    = 0

  ; -----------------------------------------------
  ; STEP 8: SET UP LOOP COUNTER = 24
  ; -----------------------------------------------
  LDI $18                       ; 24 ITERATIONS
  PLO R_MATH_004_410_LCV_L

  ; -----------------------------------------------
  ; STEP 9: DIVISION LOOP
  ;
  ; EACH ITERATION:
  ;   COMPARE REMAINDER[23:0] WITH DIVISOR[23:0]
  ;   IF REM >= DIV: SUBTRACT, QBIT=1
  ;   ELSE: QBIT=0
  ;   SHIFT QUOTIENT LEFT, BRING IN QBIT AT BIT 0
  ;   SHIFT REMAINDER LEFT (32-BIT)
  ;
  ; REMAINDER: FP_M+2..FP_M+5 (32-BIT WORKSPACE)
  ; DIVISOR:   FP_B+2..FP_B+4 (24-BIT, READ ONLY)
  ; QUOTIENT:  R13.1, R13.0, R14.1 (24-BIT)
  ;
  ; COMPARISON USES CALL STACK SCRATCH BYTE [R2]
  ; PARM STACK IS NOT TOUCHED DURING LOOP
  ; -----------------------------------------------

L_MATH_004_410_LOOP:

  ; SET UP POINTERS FOR COMPARISON
  ; R10 -> FP_B+2 (DIVISOR HIGH BYTE)
  ; R11 -> FP_M+3 (REMAINDER HIGH BYTE)
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_DATA
  LDI MYB_MATH_FP_B+2
  PLO R_MATH_004_410_DATA
  ;--
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_MATH
  LDI MYB_MATH_FP_M+3
  PLO R_MATH_004_410_MATH

  ; COMPARE HIGH BYTES
  LDN R_MATH_004_410_DATA       ; D = DIV[22:16]
  STR R_INTR_PARM_STACK         ; [R2] = DIV HIGH
  LDN R_MATH_004_410_MATH       ; D = REM[23:16]
  SM                            ; D = REM HIGH - DIV HIGH
  LBNF L_MATH_004_410_LESS      ; DF=0: REM HIGH < DIV HIGH
  LBNZ L_MATH_004_410_GREATER   ; D!=0: REM HIGH > DIV HIGH

  ; HIGH BYTES EQUAL -- CHECK MID BYTES
  INC R_MATH_004_410_DATA       ; R10 -> FP_B+3
  INC R_MATH_004_410_MATH       ; R11 -> FP_M+4
  ;--
  LDN R_MATH_004_410_DATA       ; D = DIV[15:8]
  STR R_INTR_PARM_STACK         ; [R2] = DIV MID
  LDN R_MATH_004_410_MATH       ; D = REM[15:8]
  SM                            ; D = REM MID - DIV MID
  LBNF L_MATH_004_410_LESS      ; DF=0: REM MID < DIV MID
  LBNZ L_MATH_004_410_GREATER   ; D!=0: REM MID > DIV MID

  ; MID BYTES EQUAL -- CHECK LOW BYTES
  INC R_MATH_004_410_DATA       ; R10 -> FP_B+4
  INC R_MATH_004_410_MATH       ; R11 -> FP_M+5
  ;--
  LDN R_MATH_004_410_DATA       ; D = DIV[7:0]
  STR R_INTR_PARM_STACK         ; [R2] = DIV LOW
  LDN R_MATH_004_410_MATH       ; D = REM[7:0]
  SM                            ; D = REM LOW - DIV LOW
  LBNF L_MATH_004_410_LESS      ; DF=0: REM LOW < DIV LOW
                                 ; FALL THROUGH: REM >= DIV

  ; -----------------------------------------------
  ; REMAINDER >= DIVISOR: SUBTRACT AND QBIT=1
  ; -----------------------------------------------
  
L_MATH_004_410_GREATER:
  
  ; SUBTRACT DIVISOR FROM REMAINDER
  ; SEX -> DIVISOR LSB, WALK BOTH POINTERS LSB -> MSB
  LDI MYB_MATH_FP_B+4
  PLO R_MATH_004_410_DATA
  SEX R_MATH_004_410_DATA       ; X -> DIVISOR LSB (FP_B+4)

  LDI MYB_MATH_FP_M+5
  PLO R_MATH_004_410_MATH       ; R11 -> REMAINDER LSB (FP_M+5)

  LDN R_MATH_004_410_MATH       ; D = REM[7:0]
  SD                            ; D = REM[7:0] - [X=DIV[7:0]]
  STR R_MATH_004_410_MATH       ; REM[7:0] = RESULT
  ;--
  DEC R_MATH_004_410_MATH       ; R11 -> FP_M+4
  DEC R_MATH_004_410_DATA       ; R10 -> FP_B+3
  ;--
  LDN R_MATH_004_410_MATH       ; D = REM[15:8]
  SDB                           ; D = REM[15:8] - [X=DIV[15:8]] - BORROW
  STR R_MATH_004_410_MATH       ; REM[15:8] = RESULT
  ;--
  DEC R_MATH_004_410_MATH       ; R11 -> FP_M+3
  DEC R_MATH_004_410_DATA       ; R10 -> FP_B+2
  ;--
  LDN R_MATH_004_410_MATH       ; D = REM[23:16]
  SDB                           ; D = REM[23:16] - [X=DIV[22:16]] - BORROW
  STR R_MATH_004_410_MATH       ; REM[23:16] = RESULT
  ;--
  SEX R_INTR_PARM_STACK         ; RESTORE X TO PARM STACK

  ; SHIFT QUOTIENT LEFT 1, BRING IN QBIT=1
  GHI R_MATH_004_410_MANT_7_0_H
  SHL
  PHI R_MATH_004_410_MANT_7_0_H
  ;--
  GLO R_MATH_004_410_MANT_15_8_L
  SHLC
  PLO R_MATH_004_410_MANT_15_8_L
  ;--
  GHI R_MATH_004_410_MANT_23_16_H
  SHLC
  PHI R_MATH_004_410_MANT_23_16_H
  ;--
  GHI R_MATH_004_410_MANT_7_0_H
  ORI %00000001                 ; SET BIT 0 = QBIT 1
  PHI R_MATH_004_410_MANT_7_0_H

  LBR L_MATH_004_410_SHIFT_REM

  ; -----------------------------------------------
  ; REMAINDER < DIVISOR: QBIT=0
  ; -----------------------------------------------

L_MATH_004_410_LESS:

  ; SHIFT QUOTIENT LEFT 1, BRING IN QBIT=0
  ; BIT 0 IS ALREADY 0 AFTER SHL
  GHI R_MATH_004_410_MANT_7_0_H
  SHL
  PHI R_MATH_004_410_MANT_7_0_H
  ;--
  GLO R_MATH_004_410_MANT_15_8_L
  SHLC
  PLO R_MATH_004_410_MANT_15_8_L
  ;--
  GHI R_MATH_004_410_MANT_23_16_H
  SHLC
  PHI R_MATH_004_410_MANT_23_16_H

  ; -----------------------------------------------
  ; SHIFT REMAINDER LEFT 1 (32-BIT: FP_M+2..FP_M+5)
  ; START AT LSB (FP_M+5), WORK TO MSB (FP_M+2)
  ; -----------------------------------------------
  
L_MATH_004_410_SHIFT_REM:
  LDI MYB_MATH_FP_M+5
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH
  SHL
  STR R_MATH_004_410_MATH
  ;--
  DEC R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH
  SHLC
  STR R_MATH_004_410_MATH
  ;--
  DEC R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH
  SHLC
  STR R_MATH_004_410_MATH
  ;--
  DEC R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH
  SHLC
  STR R_MATH_004_410_MATH

  ; DECREMENT LOOP COUNTER AND REPEAT
  DEC R_MATH_004_410_LCV_L
  GLO R_MATH_004_410_LCV_L
  LBNZ L_MATH_004_410_LOOP

  ; -----------------------------------------------
  ; STEP 10: NORMALISE
  ; IF BIT 23 OF QUOTIENT (BIT 7 OF R13.1) == 0:
  ;   SHIFT QUOTIENT LEFT 1
  ;   DECREMENT RESULT EXPONENT ON PARM STACK
  ; -----------------------------------------------
  
  GHI R_MATH_004_410_MANT_23_16_H
  ANI %10000000                 ; TEST BIT 7
  LBNZ L_MATH_004_410_NORMALISED

  ; SHIFT QUOTIENT LEFT 1
  GHI R_MATH_004_410_MANT_7_0_H
  SHL
  PHI R_MATH_004_410_MANT_7_0_H
  ;--
  GLO R_MATH_004_410_MANT_15_8_L
  SHLC
  PLO R_MATH_004_410_MANT_15_8_L
  ;--
  GHI R_MATH_004_410_MANT_23_16_H
  SHLC
  PHI R_MATH_004_410_MANT_23_16_H

  ; PARM STACK SO FAR
  ; -----------------------
  ;        RESULT SIGN
  ;        RESULT EXPONENT
  ; TOS -> XXX
  
  ; DECREMENT EXPONENT ON PARM STACK
  IRX                           ; R7 -> RESULT EXPONENT
  LDX                           ; D = RESULT EXPONENT
  SMI $01                       ; D = EXPONENT - 1
  STXD                          ; STORE BACK, R7--

L_MATH_004_410_NORMALISED:

  ; -----------------------------------------------
  ; STEP 11: RETRIEVE SIGN AND EXPONENT,
  ;          PACK AND PUSH RESULT
  ; -----------------------------------------------
  
  ; PARM STACK SO FAR
  ; -----------------------
  ;        RESULT SIGN
  ;        RESULT EXPONENT
  ; TOS -> XXX
  
  IRX                           ; R7 -> RESULT EXPONENT
  LDXA                          ; D = RESULT EXPONENT, R7++
  PHI R_MATH_004_410_BIAS_EXP_H ; R12.1 = BIASED EXPONENT
  LDX                           ; D = RESULT SIGN
  PHI R_MATH_004_410_SIGN_H     ; R10.1 = SIGN

  LDI $00
  PLO R_MATH_004_410_GRD_RND_L  ; R14.0 = GUARD BITS (TRUNCATE)

  CALL P_MATH_004_360_FP_PACK
  
  RETN

  ; -----------------------------------------------
  ; SPECIAL CASE: INFINITY
  ; (DIVIDE BY ZERO OR OVERFLOW)
  ; -----------------------------------------------
  
L_MATH_004_410_INF:

  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_MATH
  LDI MYB_MATH_FP_A
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH           ; D = SIGN_A
  STR R_INTR_PARM_STACK
  ;--
  LDI MYB_MATH_FP_B
  PLO R_MATH_004_410_MATH
  ;--
  LDN R_MATH_004_410_MATH           ; D = SIGN_B
  XOR                               ; D = RESULT SIGN
  PHI R_MATH_004_410_SIGN_H
  
  LDI $FF
  PHI R_MATH_004_410_BIAS_EXP_H     ; EXPONENT = 0xFF = INFINITY
  LDI $80
  PHI R_MATH_004_410_MANT_23_16_H   ; MANTISSA HIGH = 0x80
  LDI $00
  PLO R_MATH_004_410_MANT_15_8_L
  PHI R_MATH_004_410_MANT_7_0_H
  PLO R_MATH_004_410_GRD_RND_L
  
  CALL P_MATH_004_360_FP_PACK
  
  RETN

  ; -----------------------------------------------
  ; SPECIAL CASE: ZERO
  ; (ZERO DIVIDEND OR UNDERFLOW)
  ; -----------------------------------------------
L_MATH_004_410_ZERO:

  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_410_MATH
  LDI MYB_MATH_FP_BUF
  PLO R_MATH_004_410_MATH
  
  LDI $00
  STR R_MATH_004_410_MATH
  INC R_MATH_004_410_MATH
  STR R_MATH_004_410_MATH
  INC R_MATH_004_410_MATH
  STR R_MATH_004_410_MATH
  INC R_MATH_004_410_MATH
  STR R_MATH_004_410_MATH
  
  LDI MYB_MATH_FP_BUF
  PLO R_MATH_004_410_MATH
  
  LDI MYB_INT_WORK_PG
  STXD
  GHI R_MATH_004_410_MATH
  STXD
  GLO R_MATH_004_410_MATH
  STXD
  
  CALL P_MATH_004_310_FP_PUSH
  
  RETN