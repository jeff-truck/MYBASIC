; --------------------------------------------------
;
; P_MATH_004_390_FP_MUL5
;
; MULTIPLY MYB_MATH_FP_M (48-BIT) BY 5 IN PLACE
;
; MYB_MATH_FP_M = MYB_MATH_FP_M * 5
;
; ALGORITHM:
;   SAVE ORIGINAL M TO FP_T
;   SHIFT M LEFT 1  (M = M * 2)
;   SHIFT M LEFT 1  (M = M * 4)
;   ADD FP_T TO M   (M = M * 4 + M = M * 5)
;
; USES MYB_MATH_FP_T AS TEMPORARY SAVE AREA
;
; PUSH ARGUMENTS
;   NONE
;
; PULL ARGUMENTS
;   NONE
;
; DESTROYS: R11, R15
;
; --------------------------------------------------

R_MATH_004_390_MATH             EQU R11

P_MATH_004_390_FP_MUL5:

  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  BYTE $FF

  SEX R_INTR_PARM_STACK         ; ALL STACK OPS USE R7

  ; -----------------------------------------------
  ; STEP 1: COPY M TO FP_T (SAVE ORIGINAL)
  ; PUSH M+0..M+5 ONTO PARM STACK VIA STXD
  ; THEN POP INTO FP_T+5..FP_T+0 VIA LDXA/LDX
  ; -----------------------------------------------
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_390_MATH
  LDI MYB_MATH_FP_M
  PLO R_MATH_004_390_MATH       ; R11 -> M+0

  LDA R_MATH_004_390_MATH       ; D = M+0
  STXD
  LDA R_MATH_004_390_MATH       ; D = M+1
  STXD
  LDA R_MATH_004_390_MATH       ; D = M+2
  STXD
  LDA R_MATH_004_390_MATH       ; D = M+3
  STXD
  LDA R_MATH_004_390_MATH       ; D = M+4
  STXD
  LDA R_MATH_004_390_MATH       ; D = M+5
  STXD
  
  ; R7 NOW POINTS TO FREE BYTE
  ; STACK HOLDS M+0..M+5 (M+5 AT LOWEST ADDRESS)

  IRX                           ; R7 -> M+5 (LAST PUSHED)

  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_390_MATH
  LDI MYB_MATH_FP_T+5
  PLO R_MATH_004_390_MATH       ; R11 -> T+5

  LDXA                          ; D = M+5, R7++
  STR R_MATH_004_390_MATH       ; T+5 = M+5
  DEC R_MATH_004_390_MATH       ; R11 -> T+4
  LDXA                          ; D = M+4, R7++
  STR R_MATH_004_390_MATH       ; T+4 = M+4
  DEC R_MATH_004_390_MATH       ; R11 -> T+3
  LDXA                          ; D = M+3, R7++
  STR R_MATH_004_390_MATH       ; T+3 = M+3
  DEC R_MATH_004_390_MATH       ; R11 -> T+2
  LDXA                          ; D = M+2, R7++
  STR R_MATH_004_390_MATH       ; T+2 = M+2
  DEC R_MATH_004_390_MATH       ; R11 -> T+1
  LDXA                          ; D = M+1, R7++
  STR R_MATH_004_390_MATH       ; T+1 = M+1
  DEC R_MATH_004_390_MATH       ; R11 -> T+0
  LDX                           ; D = M+0, R7 UNCHANGED
  STR R_MATH_004_390_MATH       ; T+0 = M+0
  
  ; R7 RESTORED TO ORIGINAL VALUE ✓

  ; -----------------------------------------------
  ; STEP 2: SHIFT M LEFT 1 (M = M * 2)
  ; START AT M+5 (LSB), WORK TO M+0 (MSB)
  ; -----------------------------------------------
  
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_390_MATH  
  LDI MYB_MATH_FP_M+5
  PLO R_MATH_004_390_MATH       ; R11 -> M+5

  LDN R_MATH_004_390_MATH
  SHL
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  
  ; R11 NOW POINTS AT M+0

  ; -----------------------------------------------
  ; STEP 3: SHIFT M LEFT 1 AGAIN (M = M * 4)
  ; START AT M+5 (LSB), WORK TO M+0 (MSB)
  ; -----------------------------------------------

  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_390_MATH
  LDI MYB_MATH_FP_M+5
  PLO R_MATH_004_390_MATH       ; R11 -> M+5

  LDN R_MATH_004_390_MATH
  SHL
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  DEC R_MATH_004_390_MATH

  LDN R_MATH_004_390_MATH
  SHLC
  STR R_MATH_004_390_MATH
  
  ; R11 NOW POINTS AT M+0

  ; -----------------------------------------------
  ; STEP 4: ADD FP_T TO M (M = M*5 + ORIGINAL M)
  ; START AT M+5/T+5 (LSB), WORK TO M+0/T+0 (MSB)
  ; PUSH T BYTE ONTO PARM STACK, LOAD M BYTE,
  ; USE ADD/ADC, STORE RESULT, IRX TO RESTORE R7
  ; -----------------------------------------------

  ; SAVE T TO STACK FOR SUBSEQUENT
  ; ADDITIONS
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_390_MATH
  LDI MYB_MATH_FP_T
  PLO R_MATH_004_390_MATH       ; R11 -> T+0
  
  LDA R_MATH_004_390_MATH       ; R11 -> T+0 --> D; R11++
  STXD
  LDA R_MATH_004_390_MATH       ; R11 -> T+1 --> D; R11++
  STXD
  LDA R_MATH_004_390_MATH       ; R11 -> T+2 --> D; R11++
  STXD
  LDA R_MATH_004_390_MATH       ; R11 -> T+3 --> D; R11++
  STXD
  LDA R_MATH_004_390_MATH       ; R11 -> T+4 --> D; R11++
  STXD
  LDA R_MATH_004_390_MATH       ; R11 -> T+5 --> D; R11++
  STXD
  
  IRX                           ; STACK -> T+5 VALUE
  
  ; M+5 = M+5 + T+5 (NO CARRY IN)
  LDI HIGH(MYB_IW_MATH)
  PHI R_MATH_004_390_MATH
  LDI MYB_MATH_FP_M+5
  PLO R_MATH_004_390_MATH
  
  LDN R_MATH_004_390_MATH       ; D = M+5
  ADD                           ; D = M+5 + [R7](=T+5)
  STR R_MATH_004_390_MATH       ; M+5 = RESULT
  
  DEC R_MATH_004_390_MATH       ; R11 -> M+4
  INC R_INTR_PARM_STACK         ; STACK -> T+4 VALUE

  ; M+4 = M+4 + T+4 + CARRY
  LDN R_MATH_004_390_MATH       ; D = M+4
  ADC                           ; D = M+4 + [R7](=T+4)
  STR R_MATH_004_390_MATH       ; M+4 = RESULT
  
  DEC R_MATH_004_390_MATH       ; R11 -> M+3
  INC R_INTR_PARM_STACK         ; STACK -> T+3 VALUE

  ; M+3 = M+3 + T+3 + CARRY
  LDN R_MATH_004_390_MATH       ; D = M+3
  ADC                           ; D = M+3 + [R7](=T+3)
  STR R_MATH_004_390_MATH       ; M+3 = RESULT
  
  DEC R_MATH_004_390_MATH       ; R11 -> M+2
  INC R_INTR_PARM_STACK         ; STACK -> T+2 VALUE

  ; M+2 = M+2 + T+2 + CARRY
  LDN R_MATH_004_390_MATH       ; D = M+2
  ADC                           ; D = M+2 + [R7](=T+2)
  STR R_MATH_004_390_MATH       ; M+2 = RESULT
  
  DEC R_MATH_004_390_MATH       ; R11 -> M+1
  INC R_INTR_PARM_STACK         ; STACK -> T+1 VALUE

  ; M+1 = M+1 + T+1 + CARRY
  LDN R_MATH_004_390_MATH       ; D = M+1
  ADC                           ; D = M+1 + [R7](=T+1)
  STR R_MATH_004_390_MATH       ; M+1 = RESULT
  
  DEC R_MATH_004_390_MATH       ; R11 -> M+0
  INC R_INTR_PARM_STACK         ; STACK -> T+0 VALUE

  ; M+0 = M+0 + T+0 + CARRY
  LDN R_MATH_004_390_MATH       ; D = M+0
  ADC                           ; D = M+0 + [R7](=T+0)
  STR R_MATH_004_390_MATH       ; M+0 = RESULT
  
  RETN