; =============================================================================
; FP_TEST_HARNESS.ASM
; Table-driven regression harness for the FP library -- Shape A:
; binary op (ADD/SUB/MUL/DIV), result checked on the parm stack.
; =============================================================================
;
; Report format follows your existing debug convention (TEST NNN ANS: ...)
; extended with an expected value and PASS/FAIL rather than inventing a
; new one.
; =============================================================================

FPT_VERBOSE                     EQU 1   ; 1 = PRINT EVERY TEST

; -----------------------------------------------------------------------
; FPT_RUN_ALL -- walks FPT_SUITE_TABLE, runs each suite, prints a total.
; -----------------------------------------------------------------------

R_TEST_999_200_SUITE            EQU R10
R_TEST_999_200_VECT_TAB         EQU R11
R_TEST_999_200_OP_ENTRY         EQU R12
R_TEST_999_200_PRG_DT1          EQU R13
R_TEST_999_200_PASS_L           EQU R14
R_TEST_999_200_FAIL_H           EQU R14

FPT_RUN_ALL:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_REGS
  BYTE MMU_ARG_R10
  BYTE MMU_ARG_R11
  BYTE MMU_ARG_R12
  BYTE MMU_ARG_R13
  BYTE MMU_ARG_R14
  BYTE MMU_END_ARG
  
  CALL P_UTIL_003_921_SET_PAGES
  BYTE MMU_ARG_R10 + MYB_INT_CODE_PG  ; SUITE
  BYTE MMU_ARG_R11 + MYB_INT_CODE_PG  ; VECT_TAB
  BYTE MMU_ARG_R13 + MYB_INT_CODE_PG  ; PRG_DT1
  BYTE $FF
  
  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT '** TA ** TEST AUTO STARTED.'
  WORD UART_CRLF
  TEXT '** TA ** RUNNING ALL TESTS.'
  WORD UART_CRLF
  BYTE UART_NUL

  ; ZERO PASS AND FAIL COUNTERS (4 BYTES)
  LDI HIGH(FPT_PASS_COUNT)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_PASS_COUNT)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDI $00
  STR R_TEST_999_200_PRG_DT1
  INC R_TEST_999_200_PRG_DT1
  STR R_TEST_999_200_PRG_DT1
  INC R_TEST_999_200_PRG_DT1
  STR R_TEST_999_200_PRG_DT1
  INC R_TEST_999_200_PRG_DT1
  STR R_TEST_999_200_PRG_DT1
      
  LDI HIGH(FPT_SUITE_TABLE)
  PHI R_TEST_999_200_SUITE
  LDI LOW(FPT_SUITE_TABLE)
  PLO R_TEST_999_200_SUITE

L_FPT_SUITE_LOOP:

  LDN R_TEST_999_200_SUITE
  XRI $FF
  LBZ L_FPT_SUITE_DONE

  ; SET UP VECTOR TABLE OF VALUES
  LDA R_TEST_999_200_SUITE
  PHI R_TEST_999_200_VECT_TAB
  LDA R_TEST_999_200_SUITE
  PLO R_TEST_999_200_VECT_TAB

  ; SET UP ADDRESS OF ROUTINE TO CALL
  ; THAT IS BEING TESTED
  LDA R_TEST_999_200_SUITE
  PHI R_TEST_999_200_OP_ENTRY
  LDA R_TEST_999_200_SUITE
  PLO R_TEST_999_200_OP_ENTRY

  ; SET UP ADDRESS TO RECEIVE
  ; THE ADDRESS OF STRING
  ; DESCRIPTION WHICH FOLLOWS
  LDI HIGH(FPT_TEST_NAME_ADDR)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_TEST_NAME_ADDR)
  PLO R_TEST_999_200_PRG_DT1
  
  ; SET UP ADDRESS OF STRING
  ; DESCRIPTION OF THE TEST
  LDA R_TEST_999_200_SUITE
  STR R_TEST_999_200_PRG_DT1
  INC R_TEST_999_200_PRG_DT1
  LDA R_TEST_999_200_SUITE
  STR R_TEST_999_200_PRG_DT1

  ; SET UP NUMBER OF VECTOR
  ; VALUES - NUMBER OF TESTS
  LDI HIGH(FPT_VECTOR_COUNT)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_VECTOR_COUNT)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDA R_TEST_999_200_SUITE
  STR R_TEST_999_200_PRG_DT1

  ; SETTING UP INDIRECT CALL TO SHAPE A
  
  CALL P_UTIL_003_921_SET_PAGES
  BYTE MMU_ARG_R13 + MYB_INT_CODE_PG  ; PRG_DT1
  BYTE $FF
  
  LDI HIGH(L_FPT_DISPATCH_A_ADDR)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(L_FPT_DISPATCH_A_ADDR)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDI HIGH(FPT_RUN_SHAPE_A)
  STR R_TEST_999_200_PRG_DT1
  INC R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_RUN_SHAPE_A)
  STR R_TEST_999_200_PRG_DT1

L_FPT_DISPATCH_A:

  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; TEXT '** TA ** DISPATCH A'
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R10
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R14
 
  SEP R_SCRT_CALL
L_FPT_DISPATCH_A_ADDR:
  WORD $0000

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R14
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R10
  
  LBR L_FPT_SUITE_LOOP

L_FPT_SUITE_DONE:

  LDI HIGH(FPT_PASS_COUNT)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_PASS_COUNT)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDA R_TEST_999_200_PRG_DT1    ; PASS HIGH
  STXD
  LDA R_TEST_999_200_PRG_DT1    ; PASS LOW
  STXD
  LDA R_TEST_999_200_PRG_DT1    ; FAIL HIGH
  STXD
  LDN R_TEST_999_200_PRG_DT1    ; FAIL LOW
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $04
  WORD UART_CRLF
  TEXT '** TA ** PASS COUNT: '
  BYTE UART_ESC_WORD
  TEXT ' FAIL COUNT: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  WORD UART_CRLF
  WORD UART_CRLF
  BYTE UART_NUL         

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_REGS
  BYTE MMU_ARG_R14
  BYTE MMU_ARG_R13
  BYTE MMU_ARG_R12
  BYTE MMU_ARG_R11
  BYTE MMU_ARG_R10
  BYTE MMU_END_ARG
  
  RETN


; -----------------------------------------------------------------------
; FPT_SUITE_TABLE
;   DW  vectorTable, opEntry, nameStr
;   DB  recordCount
; terminated by a single $FF byte
; -----------------------------------------------------------------------

FPT_SUITE_TABLE:

  WORD M_TEST_ADD_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_NAME
  BYTE N_TEST_ADD
  WORD M_TEST_SUB_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_NAME
  BYTE N_TEST_SUB
  WORD M_TEST_MUL_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_NAME
  BYTE N_TEST_MUL
  WORD M_TEST_DIV_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_NAME
  BYTE N_TEST_DIV
  ; FP ROUNDING VECTORS
  WORD M_TEST_ADD_RND_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_RND_NAME
  BYTE N_TEST_ADD_RND
  WORD M_TEST_SUB_RND_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_RND_NAME
  BYTE N_TEST_SUB_RND
  WORD M_TEST_MUL_RND_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_RND_NAME
  BYTE N_TEST_MUL_RND
  WORD M_TEST_DIV_RND_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_RND_NAME
  BYTE N_TEST_DIV_RND
  ; FP BOUNDARY AND GAP VECTORS
  WORD M_TEST_ADD_BND_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_BND_NAME
  BYTE N_TEST_ADD_BND
  WORD M_TEST_SUB_BND_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_BND_NAME
  BYTE N_TEST_SUB_BND
  WORD M_TEST_MUL_BND_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_BND_NAME
  BYTE N_TEST_MUL_BND
  WORD M_TEST_DIV_BND_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_BND_NAME
  BYTE N_TEST_DIV_BND
  
  IF FP_TESTS
  ; FP MDAS RANDOM VECTORS
  WORD M_TEST_ADD_RAND_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_RAND_NAME
  BYTE N_TEST_ADD_RAND
  WORD M_TEST_SUB_RAND_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_RAND_NAME
  BYTE N_TEST_SUB_RAND
  WORD M_TEST_MUL_RAND_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_RAND_NAME
  BYTE N_TEST_MUL_RAND
  WORD M_TEST_DIV_RAND_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_RAND_NAME
  BYTE N_TEST_DIV_RAND
  ENDI

  BYTE $FF                    ; end of suites


; -----------------------------------------------------------------------
; FPT_RUN_SHAPE_A -- binary op, parm-stack-result runner.
; Entry: R9 = vector table ptr, R13 = op entry, R14 = name string,
;        R15 = record count, R11.0/R12.0 = running pass/fail counters
; Record layout: A(4 bytes) B(4 bytes) expected(4 bytes), Option A order
; -----------------------------------------------------------------------

FPT_RUN_SHAPE_A:

  LDI HIGH(FPT_TEST_NAME_ADDR)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_TEST_NAME_ADDR)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDI MYB_INT_CODE_PG
  STXD
  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDN R_TEST_999_200_PRG_DT1
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $03
  WORD UART_CRLF
  TEXT '** TA ** -------------------'
  WORD UART_CRLF
  TEXT '** TA ** TEST: '
  BYTE UART_ESC_NTSTRING
  WORD UART_CRLF
  TEXT '** TA ** -------------------'
  WORD UART_CRLF
  BYTE UART_NUL  
  
L_FPT_A_LOOP:

  ; GHI R_TEST_999_200_VECT_TAB
  ; STXD
  ; GLO R_TEST_999_200_VECT_TAB
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT '** TA ** SHAPE A VECT_TAB: '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; PUSH OPERAND A
  LDI MYB_INT_CODE_PG
  STXD
  GHI R_TEST_999_200_VECT_TAB
  STXD
  GLO R_TEST_999_200_VECT_TAB
  STXD
  ;--
  CALL P_MATH_004_300_FP_PUSH

  ; BUMP VECTOR TO OPERAND B ADDRESS
  GLO R_TEST_999_200_VECT_TAB
  ADI $04
  PLO R_TEST_999_200_PRG_DT1
  GHI R_TEST_999_200_VECT_TAB
  ADCI $00
  PHI R_TEST_999_200_PRG_DT1

  ; PUSH OPERAND B
  LDI MYB_INT_CODE_PG
  STXD
  GHI R_TEST_999_200_PRG_DT1
  STXD
  GLO R_TEST_999_200_PRG_DT1
  STXD
  CALL P_MATH_004_300_FP_PUSH

  ; CALL OPERATION
  LDI HIGH(L_FPT_A_DISPATCH_OP_ADDR)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(L_FPT_A_DISPATCH_OP_ADDR)
  PLO R_TEST_999_200_PRG_DT1
  
  GHI R_TEST_999_200_OP_ENTRY
  STR R_TEST_999_200_PRG_DT1
  INC R_TEST_999_200_PRG_DT1
  GLO R_TEST_999_200_OP_ENTRY
  STR R_TEST_999_200_PRG_DT1

L_FPT_A_DISPATCH_OP:

  IF FPT_VERBOSE
  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT '** TA ** CALLING TEST PROCEDURE.'
  WORD UART_CRLF
  BYTE UART_NUL
  ENDI

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_REGS
  BYTE MMU_ARG_R10
  BYTE MMU_ARG_R11
  BYTE MMU_ARG_R12
  BYTE MMU_ARG_R13
  BYTE MMU_ARG_R14
  BYTE MMU_END_ARG  
  
  SEP R_SCRT_CALL
L_FPT_A_DISPATCH_OP_ADDR:  
  WORD $0000

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_REGS
  BYTE MMU_ARG_R14
  BYTE MMU_ARG_R13
  BYTE MMU_ARG_R12
  BYTE MMU_ARG_R11
  BYTE MMU_ARG_R10
  BYTE MMU_END_ARG

  IF FPT_VERBOSE
  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT '** TA ** TEST PROCEDURE FINISHED.'
  WORD UART_CRLF
  BYTE UART_NUL
  ENDI
  
  ; POP RESULT OF OPERATION TO
  ; SCRATCH BUFFER FOR 
  ; COMPARISON OF EXPECTED
  ; VALUE
  LDI MYB_INT_CODE_PG
  STXD
  LDI HIGH(FPT_RESULT_BUF)
  STXD
  LDI LOW(FPT_RESULT_BUF)
  STXD
  ;--
  CALL P_MATH_004_310_FP_POP

  CALL P_UTIL_003_921_SET_PAGES
  BYTE MMU_ARG_R13 + MYB_INT_CODE_PG  ; PRG_DT1
  BYTE $FF  
  
  ; LOAD R_TEST_999_200_PRG_DT1, FPT_RESULT_BUF
  ; LDA R_TEST_999_200_PRG_DT1
  ; STXD
  ; LDA R_TEST_999_200_PRG_DT1
  ; STXD
  ; LDA R_TEST_999_200_PRG_DT1
  ; STXD
  ; LDA R_TEST_999_200_PRG_DT1
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $04
  ; TEXT '** TA ** SHAPE A RESULT BUF: '
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  

  ; BUMP VECTOR TO EXPECTED VALUE 
  GLO R_TEST_999_200_VECT_TAB
  ADI $08
  PLO R_TEST_999_200_PRG_DT1
  GHI R_TEST_999_200_VECT_TAB
  ADCI $00
  PHI R_TEST_999_200_PRG_DT1

  CALL FPT_COMPARE4            ; RESULT 1 match, RESULT 0 mismatch
  ;--
  IRX
  LDX
  LBNZ L_FPT_A_PASS

  ; INCREMENT FAIL COUNT (16-BIT, LOW BYTE AT +1)
  LDI HIGH(FPT_FAIL_COUNT+1)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_FAIL_COUNT+1)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDN R_TEST_999_200_PRG_DT1
  ADI $01
  STR R_TEST_999_200_PRG_DT1
  DEC R_TEST_999_200_PRG_DT1
  LDN R_TEST_999_200_PRG_DT1
  ADCI $00
  STR R_TEST_999_200_PRG_DT1
  
  CALL FPT_REPORT               ; PRINT FAIL LINE
  
  LBR L_FPT_A_NEXT

L_FPT_A_PASS:

  ; INCREMENT PASS COUNT (16-BIT, LOW BYTE AT +1)
  LDI HIGH(FPT_PASS_COUNT+1)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_PASS_COUNT+1)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDN R_TEST_999_200_PRG_DT1
  ADI $01
  STR R_TEST_999_200_PRG_DT1
  DEC R_TEST_999_200_PRG_DT1
  LDN R_TEST_999_200_PRG_DT1
  ADCI $00
  STR R_TEST_999_200_PRG_DT1

  CALL FPT_REPORT               ; PRINT PASS LINE

L_FPT_A_NEXT:

  LDI HIGH(FPT_VECTOR_COUNT)
  PHI R_TEST_999_200_PRG_DT1
  LDI LOW(FPT_VECTOR_COUNT)
  PLO R_TEST_999_200_PRG_DT1
  ;--
  LDN R_TEST_999_200_PRG_DT1
  SMI $01
  STR R_TEST_999_200_PRG_DT1
  ;--
  LBZ L_FPT_A_DONE

  GLO R_TEST_999_200_VECT_TAB   ; ADVANCE TO NEXT ENTRY
  ADI N_ADD_VECTOR_SIZE
  PLO R_TEST_999_200_VECT_TAB
  GHI R_TEST_999_200_VECT_TAB
  ADCI $00
  PHI R_TEST_999_200_VECT_TAB

  LBR L_FPT_A_LOOP
  
L_FPT_A_DONE:

  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT '** TA ** -------------------'
  WORD UART_CRLF
  TEXT '** TA ** TEST COMPLETED'
  WORD UART_CRLF
  TEXT '** TA ** -------------------'
  WORD UART_CRLF
  BYTE UART_NUL  

  RETN


; -----------------------------------------------------------------------
; FPT_COMPARE4 -- compare FPT_RESULT_BUF (4 bytes) against the 4 bytes
; at R6 (expected). Returns 1 on match, 0 on first mismatch.
; -----------------------------------------------------------------------

R_TEST_999_200_CMP_RES_BUF      EQU R10
R_TEST_999_200_LCV1_L           EQU R11

FPT_COMPARE4:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_REGS
  BYTE MMU_ARG_R10
  BYTE MMU_ARG_R11
  BYTE MMU_END_ARG

  CALL P_UTIL_003_921_SET_PAGES
  BYTE MMU_ARG_R10 + MYB_INT_CODE_PG  ; CMP_RES_BUF
  BYTE $FF

  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT '** TA ** COMPARE4 STARTED'
  ; WORD UART_CRLF
  ; BYTE UART_NUL

  LDI HIGH(FPT_RESULT_BUF)
  PHI R_TEST_999_200_CMP_RES_BUF
  LDI LOW(FPT_RESULT_BUF)
  PLO R_TEST_999_200_CMP_RES_BUF

  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDA R_TEST_999_200_PRG_DT1
  STXD
  DEC R_TEST_999_200_PRG_DT1
  DEC R_TEST_999_200_PRG_DT1
  DEC R_TEST_999_200_PRG_DT1
  DEC R_TEST_999_200_PRG_DT1
  ;--
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  ;--  
  CALL P_UART_002_200_PRINTF
  BYTE $08
  TEXT '** TA ** EXPECTED: '
  BYTE UART_ESC_WORD
  BYTE UART_ESC_WORD
  TEXT ' RECEIVED: '
  BYTE UART_ESC_WORD
  BYTE UART_ESC_WORD  
  WORD UART_CRLF
  BYTE UART_NUL
    
  LDI HIGH(FPT_RESULT_BUF)
  PHI R_TEST_999_200_CMP_RES_BUF
  LDI LOW(FPT_RESULT_BUF)
  PLO R_TEST_999_200_CMP_RES_BUF
      
  LDI $04
  PLO R_TEST_999_200_LCV1_L

L_FPT_CMP_LOOP:

  SEX R_INTR_PARM_STACK
  
  ; GLO R_TEST_999_200_LCV1_L
  ; STXD
  ; LDN R_TEST_999_200_PRG_DT1
  ; STXD
  ; LDN R_TEST_999_200_CMP_RES_BUF
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $03
  ; TEXT '** TA ** COMPARE 4 LCV: '
  ; BYTE UART_ESC_BYTE
  ; TEXT ' EXPT: '
  ; BYTE UART_ESC_BYTE
  ; TEXT ' RECV: '
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; BYTE UART_NUL

  SEX R_TEST_999_200_PRG_DT1    ; EXPECTED BYTE
  
  ADI $00                       ; CLEAR DF
  LDN R_TEST_999_200_CMP_RES_BUF
  SM                            ; RESULT - EXPECTED
  LBNZ L_FPT_CMP_FAIL
      
  INC R_TEST_999_200_CMP_RES_BUF
  INC R_TEST_999_200_PRG_DT1
      
  DEC R_TEST_999_200_LCV1_L
  ;--
  GLO R_TEST_999_200_LCV1_L
  LBNZ L_FPT_CMP_LOOP

  IF FPT_VERBOSE
  CALL P_UART_002_200_PRINTF
  BYTE $00
  BYTE $1B, $5B, '1;32m'        ; BOLD GREEN
  TEXT '** TA ** TEST RESULT: PASS'
  BYTE $1B, $5B, '0;32m'        ; NORMAL GREEN
  WORD UART_CRLF
  BYTE UART_NUL
  ENDI
      
  SEX R_INTR_PARM_STACK
  
  LDI $01                       ; RETURN 1: MATCH
  STXD
  
  LBR L_FPT_CMP_EXIT

L_FPT_CMP_FAIL:

L_FPT_CMP_FAIL:

  SEX R_INTR_PARM_STACK

  ; BACK UP EXPECTED POINTER TO ITS FIRST BYTE
  ; (THE LOOP STOPPED PART WAY THROUGH)
  GLO R_TEST_999_200_LCV1_L
  SDI $04                       ; D = BYTES ALREADY MATCHED
  STR R_INTR_PARM_STACK
  GLO R_TEST_999_200_PRG_DT1
  SM
  PLO R_TEST_999_200_PRG_DT1
  GHI R_TEST_999_200_PRG_DT1
  SMBI $00
  PHI R_TEST_999_200_PRG_DT1

  LDI HIGH(FPT_RESULT_BUF)
  PHI R_TEST_999_200_CMP_RES_BUF
  LDI LOW(FPT_RESULT_BUF)
  PLO R_TEST_999_200_CMP_RES_BUF

  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDA R_TEST_999_200_PRG_DT1
  STXD
  LDN R_TEST_999_200_PRG_DT1
  STXD
  ;--
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  LDA R_TEST_999_200_CMP_RES_BUF
  STXD
  LDN R_TEST_999_200_CMP_RES_BUF
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $08
  TEXT '** TA ** EXPECTED: '
  BYTE UART_ESC_WORD
  BYTE UART_ESC_WORD
  TEXT ' RECEIVED: '
  BYTE UART_ESC_WORD
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  CALL P_UART_002_200_PRINTF
  BYTE $00
  BYTE $1B, $5B, '1;31m'        ; BOLD REVERSE RED
  TEXT '** TA ** TEST RESULT: FAIL'
  BYTE $1B, $5B, '0;32m'        ; NORMAL GREEN
  WORD UART_CRLF
  BYTE UART_NUL

  SEX R_INTR_PARM_STACK

  LDI $00                       ; RETURN 0: NO MATCH
  STXD

L_FPT_CMP_EXIT:

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_REGS
  BYTE MMU_ARG_R11
  BYTE MMU_ARG_R10
  BYTE MMU_END_ARG
  
  RETN
  
; -----------------------------------------------------------------------
; FPT_REPORT -- prints "TEST NNN ANS: <hex> EXP: <hex> PASS/FAIL" using
; PRINTF. ADAPT-ME: fill in the real argument-passing
; sequence -- sketched here as push-and-call to match your STXD-based
; convention elsewhere.
; -----------------------------------------------------------------------

FPT_REPORT:

        ; suite name (R14), local index (R10.0), FPT_RESULT_BUF, and the
        ; expected bytes at R6 are all still live here -- wire whichever
        ; PRINTF expects.

        RETN


; -----------------------------------------------------------------------
; Scratch data
; -----------------------------------------------------------------------

FPT_VECTOR_COUNT:   BYTE $00
FPT_RESULT_BUF:     BYTE $00,$00,$00,$00
FPT_TEST_NAME_ADDR: WORD $0000
FPT_PASS_COUNT:     WORD $0000
FPT_FAIL_COUNT:     WORD $0000      ; MUST FOLLOW FPT_PASS_COUNT

; -----------------------------------------------------------------------
; Sample vector table -- ADD, three records, Option A byte order.
; Naming follows your M_TEST_<suite>_<field> pattern.
; -----------------------------------------------------------------------

M_TEST_ADD_VECTORS:

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $40,$40,$00,$00          ; expected = 3.0
                                
  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $3F,$80,$00,$00          ; expected = 1.0
                                
  BYTE $BF,$80,$00,$00          ; A = -1.0
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $00,$00,$00,$00          ; expected = 0.0

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $40,$40,$00,$00          ; expected = 3.0

  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $40,$A0,$00,$00          ; expected = 5.0

  BYTE $40,$A0,$00,$00          ; A = 5.0
  BYTE $00,$00,$00,$00          ; B = 0.0
  BYTE $40,$A0,$00,$00          ; expected = 5.0

  BYTE $C0,$A0,$00,$00          ; A = -5.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $00,$00,$00,$00          ; expected = 0.0  (cancellation)

  BYTE $C0,$40,$00,$00          ; A = -3.0
  BYTE $C0,$80,$00,$00          ; B = -4.0
  BYTE $C0,$E0,$00,$00          ; expected = -7.0

  BYTE $50,$15,$02,$F9          ; A = 1e10
  BYTE $2E,$DB,$E6,$FF          ; B = 1e-10
  BYTE $50,$15,$02,$F9          ; expected = 1e10 (B vanishes -- big exponent gap,
                                ; exercises the align/shift path from your earlier trace)

  BYTE $4B,$80,$00,$00          ; A = 16777216.0 (2^24)
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $4B,$80,$00,$00          ; expected = 16777216.0 -- ASSUMES round-half-to-even;
                                ; confirm your rounding policy before trusting this one

  BYTE $3F,$00,$00,$00          ; A = 0.5
  BYTE $BF,$00,$00,$00          ; B = -0.5
  BYTE $00,$00,$00,$00          ; expected = 0.0
  
  BYTE $BF,$80,$00,$00          ; A = -1
  BYTE $C0,$84,$87,$ED          ; B = -4.14159250259
  BYTE $C0,$49,$0F,$DA          ; expected = 

N_TEST_ADD        EQU 11       ; VECTOR COUNT ABOVE
N_ADD_VECTOR_SIZE EQU $0C       ; SIZE OF EACH VECTOR

M_TEST_SUB_VECTORS:

  BYTE $42,$76,$00,$00          ; A = 61.5
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $42,$72,$00,$00          ; expected = 60.5

  BYTE $40,$A0,$00,$00          ; A = 5.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $00,$00,$00,$00          ; expected = 0.0

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $BF,$80,$00,$00          ; expected = -1.0

  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $BF,$80,$00,$00          ; expected = -1.0

  BYTE $42,$76,$00,$00          ; A = 61.5
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $42,$72,$00,$00          ; expected = 60.5

  BYTE $40,$A0,$00,$00          ; A = 5.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $00,$00,$00,$00          ; expected = 0.0

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $BF,$80,$00,$00          ; expected = -1.0

  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $BF,$80,$00,$00          ; expected = -1.0

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $00,$00,$00,$00          ; B = 0.0
  BYTE $3F,$80,$00,$00          ; expected = 1.0

  BYTE $BF,$80,$00,$00          ; A = -1.0
  BYTE $BF,$80,$00,$00          ; B = -1.0
  BYTE $00,$00,$00,$00          ; expected = 0.0

  BYTE $C0,$A0,$00,$00          ; A = -5.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $C1,$00,$00,$00          ; expected = -8.0

  BYTE $47,$C3,$50,$00          ; A = 1e5
  BYTE $37,$27,$C5,$AC          ; B = 1e-5
  BYTE $47,$C3,$50,$00          ; expected = 1e5 (B vanishes)

N_TEST_SUB        EQU 12
N_SUB_VECTOR_SIZE EQU $0C       ; SIZE OF EACH VECTOR

M_TEST_MUL_VECTORS:

  BYTE $40,$00,$00,$00          ; A = 2.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $40,$C0,$00,$00          ; expected = 6.0

  BYTE $3F,$C0,$00,$00          ; A = 1.5
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $40,$40,$00,$00          ; expected = 3.0

  BYTE $C0,$00,$00,$00          ; A = -2.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $C0,$C0,$00,$00          ; expected = -6.0

  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $00,$00,$00,$00          ; expected = 0.0

  BYTE $40,$00,$00,$00          ; A = 2.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $40,$C0,$00,$00          ; expected = 6.0

  BYTE $3F,$C0,$00,$00          ; A = 1.5
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $40,$40,$00,$00          ; expected = 3.0

  BYTE $C0,$00,$00,$00          ; A = -2.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $C0,$C0,$00,$00          ; expected = -6.0

  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $00,$00,$00,$00          ; expected = 0.0

  BYTE $40,$A0,$00,$00          ; A = 5.0
  BYTE $00,$00,$00,$00          ; B = 0.0
  BYTE $00,$00,$00,$00          ; expected = 0.0  (the OTHER zero direction --
                                 ; confirms your fix checks both A and B)

  BYTE $C0,$00,$00,$00          ; A = -2.0
  BYTE $C0,$40,$00,$00          ; B = -3.0
  BYTE $40,$C0,$00,$00          ; expected = 6.0  (neg * neg -> pos)

  BYTE $7F,$7F,$FF,$FF          ; A = FLT_MAX (~3.4028235e38)
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $7F,$80,$00,$00          ; expected = +infinity IF you use standard IEEE
                                ; encoding for overflow -- confirm what your
                                ; BIGEXP/INF path actually produces before trusting this

  BYTE $1C,$80,$00,$00          ; A = 2^-70
  BYTE $1C,$80,$00,$00          ; B = 2^-70
  BYTE $00,$00,$00,$00          ; expected = 0.0 (true product is 2^-140,
                                ; below denormal range -> flush to zero)

N_TEST_MUL        EQU 12  
N_MUL_VECTOR_SIZE EQU $0C       ; SIZE OF EACH VECTOR

M_TEST_DIV_VECTORS:

  BYTE $42,$76,$00,$00          ; A = 61.5
  BYTE $41,$20,$00,$00          ; B = 10.0
  BYTE $40,$C4,$CC,$CD          ; expected = 6.15  (matches your earlier trace)

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $3F,$00,$00,$00          ; expected = 0.5

  BYTE $41,$20,$00,$00          ; A = 10.0
  BYTE $40,$80,$00,$00          ; B = 4.0
  BYTE $40,$20,$00,$00          ; expected = 2.5

  BYTE $00,$80,$00,$00          ; A = 2^-126 (smallest normal)
  BYTE $4E,$80,$00,$00          ; B = 2^30
  BYTE $00,$00,$00,$00          ; expected = 0.0 (true quotient is 2^-156,
                                ; far below denormal range — should flush
                                ; to zero under your simplified spec)

  BYTE $42,$76,$00,$00          ; A = 61.5
  BYTE $41,$20,$00,$00          ; B = 10.0
  BYTE $40,$C4,$CC,$CD          ; expected = 6.15

  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $3F,$00,$00,$00          ; expected = 0.5

  BYTE $41,$20,$00,$00          ; A = 10.0
  BYTE $40,$80,$00,$00          ; B = 4.0
  BYTE $40,$20,$00,$00          ; expected = 2.5

  BYTE $00,$80,$00,$00          ; A = 2^-126
  BYTE $4E,$80,$00,$00          ; B = 2^30
  BYTE $00,$00,$00,$00          ; expected = 0.0 (underflow, flush to zero)

  BYTE $00,$00,$00,$00          ; A = 0.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $00,$00,$00,$00          ; expected = 0.0 -- worth checking DIV has the
                                ; same explicit zero-dividend check MUL needed;
                                ; the same missing-check bug could exist here too

  BYTE $40,$A0,$00,$00          ; A = 5.0
  BYTE $40,$A0,$00,$00          ; B = 5.0
  BYTE $3F,$80,$00,$00          ; expected = 1.0

  BYTE $C0,$C0,$00,$00          ; A = -6.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $C0,$00,$00,$00          ; expected = -2.0

  BYTE $C0,$C0,$00,$00          ; A = -6.0
  BYTE $C0,$40,$00,$00          ; B = -3.0
  BYTE $40,$00,$00,$00          ; expected = 2.0  (neg / neg -> pos)

  BYTE $7F,$7F,$FF,$FF          ; A = FLT_MAX
  BYTE $3F,$00,$00,$00          ; B = 0.5
  BYTE $7F,$80,$00,$00          ; expected = +infinity IF standard IEEE encoding --
                                ; same caveat as the MUL overflow case above
                                 
N_TEST_DIV        EQU 12  
N_DIV_VECTOR_SIZE EQU $0C       ; SIZE OF EACH VECTOR

M_TEST_ADD_NAME: BYTE '420_FP_ADD', UART_NUL
M_TEST_SUB_NAME: BYTE '430_FP_SUB', UART_NUL
M_TEST_MUL_NAME: BYTE '400_FP_MUL', UART_NUL
M_TEST_DIV_NAME: BYTE '410_FP_DIV', UART_NUL

  ; M_TEST_SUB_VECTORS / M_TEST_MUL_VECTORS / M_TEST_DIV_VECTORS and their
  ; N_TEST_* counts follow the same 12-byte-per-record layout -- copy the
  ; pattern above, including your DIV underflow edge case, and point the
  ; matching FPT_SUITE_TABLE entry at FP_SUB / FP_MUL / FP_DIV.



; =============================================================================
; FP ROUNDING VECTORS -- GOLDEN VALUES FROM IEEE 754 SINGLE PRECISION
; (ROUND TO NEAREST, TIES TO EVEN), GENERATED WITH PYTHON/NUMPY FLOAT32.
; SAME 12-BYTE RECORD LAYOUT AS THE EXISTING SUITES: A, B, EXPECTED.
; =============================================================================
;
; ADD THESE FOUR LINES TO FPT_SUITE_TABLE, BEFORE THE BYTE $FF:
;
;  WORD M_TEST_ADD_RND_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_RND_NAME
;  BYTE N_TEST_ADD_RND
;  WORD M_TEST_SUB_RND_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_RND_NAME
;  BYTE N_TEST_SUB_RND
;  WORD M_TEST_MUL_RND_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_RND_NAME
;  BYTE N_TEST_MUL_RND
;  WORD M_TEST_DIV_RND_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_RND_NAME
;  BYTE N_TEST_DIV_RND
;
; =============================================================================

M_TEST_ADD_RND_NAME: BYTE '420_FP_ADD ROUNDING', UART_NUL
M_TEST_SUB_RND_NAME: BYTE '430_FP_SUB ROUNDING', UART_NUL
M_TEST_MUL_RND_NAME: BYTE '400_FP_MUL ROUNDING', UART_NUL
M_TEST_DIV_RND_NAME: BYTE '410_FP_DIV ROUNDING', UART_NUL

M_TEST_ADD_RND_VECTORS:

  ; 0.1 + 0.2
  BYTE $3D,$CC,$CC,$CD          ; A = 0.1
  BYTE $3E,$4C,$CC,$CD          ; B = 0.2
  BYTE $3E,$99,$99,$9A          ; EXPECTED = 0.3

  ; 1 + 2^-24: EXACT TIE, LSB EVEN -> STAYS 1.0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$80,$00,$00          ; B = 5.9604645e-08
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; (1+2^-23) + 2^-24: EXACT TIE, LSB ODD -> ROUNDS UP
  BYTE $3F,$80,$00,$01          ; A = 1.0000001
  BYTE $33,$80,$00,$00          ; B = 5.9604645e-08
  BYTE $3F,$80,$00,$02          ; EXPECTED = 1.0000002

  ; 1 + JUST OVER 2^-24: STICKY -> ROUNDS UP
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$80,$00,$01          ; B = 5.960465e-08
  BYTE $3F,$80,$00,$01          ; EXPECTED = 1.0000001

  ; 1 + JUST UNDER 2^-24: -> STAYS 1.0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$7F,$FF,$FF          ; B = 5.960464e-08
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; 2^24 + 1: TIE, EVEN -> 2^24
  BYTE $4B,$80,$00,$00          ; A = 1.6777216e+07
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $4B,$80,$00,$00          ; EXPECTED = 1.6777216e+07

  ; (2^24+2) + 1: TIE, ODD -> 2^24+4
  BYTE $4B,$80,$00,$01          ; A = 1.6777218e+07
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $4B,$80,$00,$02          ; EXPECTED = 1.677722e+07

  ; 1.99999988 + 2^-23: CARRY OUT OF MANTISSA -> 2.0
  BYTE $3F,$FF,$FF,$FF          ; A = 1.9999999
  BYTE $34,$00,$00,$00          ; B = 1.1920929e-07
  BYTE $40,$00,$00,$00          ; EXPECTED = 2.0

  ; 1E8 + 1: LOST BELOW HALF
  BYTE $4C,$BE,$BC,$20          ; A = 1e+08
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $4C,$BE,$BC,$20          ; EXPECTED = 1e+08

  ; PI + E
  BYTE $40,$49,$0F,$DB          ; A = 3.1415927
  BYTE $40,$2D,$F8,$54          ; B = 2.7182817
  BYTE $40,$BB,$84,$18          ; EXPECTED = 5.8598747

  ; 1 + 0.01
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $3C,$23,$D7,$0A          ; B = 0.01
  BYTE $3F,$81,$47,$AE          ; EXPECTED = 1.01

  ; -0.1 + 0.3
  BYTE $BD,$CC,$CC,$CD          ; A = -0.1
  BYTE $3E,$99,$99,$9A          ; B = 0.3
  BYTE $3E,$4C,$CC,$CE          ; EXPECTED = 0.20000002

N_TEST_ADD_RND        EQU 12

M_TEST_SUB_RND_VECTORS:

  ; 1 - 2^-25: TIE BETWEEN 1-2^-24 (ODD) AND 1.0 (EVEN) -> 1.0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$00,$00,$00          ; B = 2.9802322e-08
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; 1 - 0.99999994: EXACT SMALL RESULT, RENORMALISE
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $3F,$7F,$FF,$FF          ; B = 0.99999994
  BYTE $33,$80,$00,$00          ; EXPECTED = 5.9604645e-08

  ; 1 - JUST OVER 2^-24: BORROW + STICKY
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$80,$00,$01          ; B = 5.960465e-08
  BYTE $3F,$7F,$FF,$FF          ; EXPECTED = 0.99999994

  ; PI - 3: CANCELLATION
  BYTE $40,$49,$0F,$DB          ; A = 3.1415927
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $3E,$10,$FD,$B0          ; EXPECTED = 0.14159274

  ; 0.3 - 0.1
  BYTE $3E,$99,$99,$9A          ; A = 0.3
  BYTE $3D,$CC,$CC,$CD          ; B = 0.1
  BYTE $3E,$4C,$CC,$CE          ; EXPECTED = 0.20000002

  ; 1 - 0.9
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $3F,$66,$66,$66          ; B = 0.9
  BYTE $3D,$CC,$CC,$D0          ; EXPECTED = 0.100000024

  ; 10 - 0.1
  BYTE $41,$20,$00,$00          ; A = 10.0
  BYTE $3D,$CC,$CC,$CD          ; B = 0.1
  BYTE $41,$1E,$66,$66          ; EXPECTED = 9.9

  ; 2^24 - 1: EXACT
  BYTE $4B,$80,$00,$00          ; A = 1.6777216e+07
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $4B,$7F,$FF,$FF          ; EXPECTED = 1.6777215e+07

  ; (2^24+2) - 0.5: BELOW HALF -> STAYS 2^24+2
  BYTE $4B,$80,$00,$01          ; A = 1.6777218e+07
  BYTE $3F,$00,$00,$00          ; B = 0.5
  BYTE $4B,$80,$00,$01          ; EXPECTED = 1.6777218e+07

  ; 1 - 1.00000012: NEGATIVE TINY
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $3F,$80,$00,$01          ; B = 1.0000001
  BYTE $B4,$00,$00,$00          ; EXPECTED = -1.1920929e-07

N_TEST_SUB_RND        EQU 10

M_TEST_MUL_RND_VECTORS:

  ; 0.000001 * 1E7: THE PRINT CASE -> 10.0
  BYTE $35,$86,$37,$BD          ; A = 1e-06
  BYTE $4B,$18,$96,$80          ; B = 1e+07
  BYTE $41,$20,$00,$00          ; EXPECTED = 10.0

  ; 0.1 * 3
  BYTE $3D,$CC,$CC,$CD          ; A = 0.1
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $3E,$99,$99,$9A          ; EXPECTED = 0.3

  ; 1.1 * 1.1
  BYTE $3F,$8C,$CC,$CD          ; A = 1.1
  BYTE $3F,$8C,$CC,$CD          ; B = 1.1
  BYTE $3F,$9A,$E1,$48          ; EXPECTED = 1.21

  ; (1/3) * 3
  BYTE $3E,$AA,$AA,$AB          ; A = 0.33333334
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; 0.1 * 0.1
  BYTE $3D,$CC,$CC,$CD          ; A = 0.1
  BYTE $3D,$CC,$CC,$CD          ; B = 0.1
  BYTE $3C,$23,$D7,$0B          ; EXPECTED = 0.010000001

  ; PI * PI
  BYTE $40,$49,$0F,$DB          ; A = 3.1415927
  BYTE $40,$49,$0F,$DB          ; B = 3.1415927
  BYTE $41,$1D,$E9,$E7          ; EXPECTED = 9.869605

  ; 1E6 * 1E6
  BYTE $49,$74,$24,$00          ; A = 1e+06
  BYTE $49,$74,$24,$00          ; B = 1e+06
  BYTE $53,$68,$D4,$A5          ; EXPECTED = 1e+12

  ; EXACT TIE, LSB EVEN -> TRUNCATE
  BYTE $3F,$C0,$00,$00          ; A = 1.5
  BYTE $3F,$80,$00,$03          ; B = 1.0000004
  BYTE $3F,$C0,$00,$04          ; EXPECTED = 1.5000005

  ; EXACT TIE, LSB ODD -> ROUND UP
  BYTE $3F,$C0,$00,$00          ; A = 1.5
  BYTE $3F,$80,$00,$01          ; B = 1.0000001
  BYTE $3F,$C0,$00,$02          ; EXPECTED = 1.5000002

  ; GUARD = $80 + STICKY BITS -> ROUND UP
  BYTE $3F,$B2,$C3,$24          ; A = 1.3965802
  BYTE $3F,$93,$D5,$31          ; B = 1.1549436
  BYTE $3F,$CE,$75,$D9          ; EXPECTED = 1.6129714

  ; (1+2^-23)^2
  BYTE $3F,$80,$00,$01          ; A = 1.0000001
  BYTE $3F,$80,$00,$01          ; B = 1.0000001
  BYTE $3F,$80,$00,$02          ; EXPECTED = 1.0000002

  ; 1.99999988^2: ROUND WITH NORMALISE
  BYTE $3F,$FF,$FF,$FF          ; A = 1.9999999
  BYTE $3F,$FF,$FF,$FF          ; B = 1.9999999
  BYTE $40,$7F,$FF,$FE          ; EXPECTED = 3.9999995

  ; 0.7 * 0.7
  BYTE $3F,$33,$33,$33          ; A = 0.7
  BYTE $3F,$33,$33,$33          ; B = 0.7
  BYTE $3E,$FA,$E1,$47          ; EXPECTED = 0.48999998

  ; 123.456 * 0.001
  BYTE $42,$F6,$E9,$79          ; A = 123.456
  BYTE $3A,$83,$12,$6F          ; B = 0.001
  BYTE $3D,$FC,$D6,$81          ; EXPECTED = 0.12345601

N_TEST_MUL_RND        EQU 14

M_TEST_DIV_RND_VECTORS:

  ; 2 / 3: PRE-SHIFT PATH
  BYTE $40,$00,$00,$00          ; A = 2.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $3F,$2A,$AA,$AB          ; EXPECTED = 0.6666667

  ; 1 / 3: PRE-SHIFT PATH
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $3E,$AA,$AA,$AB          ; EXPECTED = 0.33333334

  ; 1 / 7
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $40,$E0,$00,$00          ; B = 7.0
  BYTE $3E,$12,$49,$25          ; EXPECTED = 0.14285715

  ; 100 / 7
  BYTE $42,$C8,$00,$00          ; A = 100.0
  BYTE $40,$E0,$00,$00          ; B = 7.0
  BYTE $41,$64,$92,$49          ; EXPECTED = 14.285714

  ; 7 / 9
  BYTE $40,$E0,$00,$00          ; A = 7.0
  BYTE $41,$10,$00,$00          ; B = 9.0
  BYTE $3F,$47,$1C,$72          ; EXPECTED = 0.7777778

  ; 1 / 1.5
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $3F,$C0,$00,$00          ; B = 1.5
  BYTE $3F,$2A,$AA,$AB          ; EXPECTED = 0.6666667

  ; 1 / 10 -> 0.1
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $41,$20,$00,$00          ; B = 10.0
  BYTE $3D,$CC,$CC,$CD          ; EXPECTED = 0.1

  ; 3 / 10 -> 0.3
  BYTE $40,$40,$00,$00          ; A = 3.0
  BYTE $41,$20,$00,$00          ; B = 10.0
  BYTE $3E,$99,$99,$9A          ; EXPECTED = 0.3

  ; 1 / 30
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $41,$F0,$00,$00          ; B = 30.0
  BYTE $3D,$08,$88,$89          ; EXPECTED = 0.033333335

  ; 2 / 7
  BYTE $40,$00,$00,$00          ; A = 2.0
  BYTE $40,$E0,$00,$00          ; B = 7.0
  BYTE $3E,$92,$49,$25          ; EXPECTED = 0.2857143

  ; 5 / 3: NO PRE-SHIFT
  BYTE $40,$A0,$00,$00          ; A = 5.0
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $3F,$D5,$55,$55          ; EXPECTED = 1.6666666

  ; 9 / 7: NO PRE-SHIFT
  BYTE $41,$10,$00,$00          ; A = 9.0
  BYTE $40,$E0,$00,$00          ; B = 7.0
  BYTE $3F,$A4,$92,$49          ; EXPECTED = 1.2857143

  ; 0.99999994 / 1.00000012
  BYTE $3F,$7F,$FF,$FF          ; A = 0.99999994
  BYTE $3F,$80,$00,$01          ; B = 1.0000001
  BYTE $3F,$7F,$FF,$FD          ; EXPECTED = 0.9999998

  ; 1E6 / 3
  BYTE $49,$74,$24,$00          ; A = 1e+06
  BYTE $40,$40,$00,$00          ; B = 3.0
  BYTE $48,$A2,$C2,$AB          ; EXPECTED = 333333.34

N_TEST_DIV_RND        EQU 14


; =============================================================================
; FP BOUNDARY AND GAP VECTORS
; EXPECTED = IEEE 754 SINGLE, ROUND TO NEAREST EVEN, WITH THIS LIBRARY'S RULES:
;   DENORMAL INPUTS ARE TREATED AS ZERO
;   RESULTS BELOW 2^-126 FLUSH TO +0.0 (00000000)
;   OVERFLOW GIVES +/-INFINITY (7F800000 / FF800000)
; =============================================================================
;
; ADD THESE LINES TO FPT_SUITE_TABLE, BEFORE THE BYTE $FF:
;
;  WORD M_TEST_ADD_BND_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_BND_NAME
;  BYTE N_TEST_ADD_BND
;  WORD M_TEST_SUB_BND_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_BND_NAME
;  BYTE N_TEST_SUB_BND
;  WORD M_TEST_MUL_BND_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_BND_NAME
;  BYTE N_TEST_MUL_BND
;  WORD M_TEST_DIV_BND_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_BND_NAME
;  BYTE N_TEST_DIV_BND
;
; =============================================================================

M_TEST_ADD_BND_NAME: BYTE '420_FP_ADD BOUNDARY', UART_NUL
M_TEST_SUB_BND_NAME: BYTE '430_FP_SUB BOUNDARY', UART_NUL
M_TEST_MUL_BND_NAME: BYTE '400_FP_MUL BOUNDARY', UART_NUL
M_TEST_DIV_BND_NAME: BYTE '410_FP_DIV BOUNDARY', UART_NUL

M_TEST_ADD_BND_VECTORS:

  ; GAP 23: 1 + (2^-23+) -> ROUNDS ON GUARD
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $34,$00,$00,$01          ; B = 1.192093e-07
  BYTE $3F,$80,$00,$01          ; EXPECTED = 1.0000001

  ; GAP 24: TIE ODD -> UP
  BYTE $3F,$80,$00,$01          ; A = 1.0000001
  BYTE $33,$80,$00,$00          ; B = 5.9604645e-08
  BYTE $3F,$80,$00,$02          ; EXPECTED = 1.0000002

  ; GAP 25: QUARTER ULP -> STAYS
  BYTE $3F,$80,$00,$01          ; A = 1.0000001
  BYTE $33,$00,$00,$00          ; B = 2.9802322e-08
  BYTE $3F,$80,$00,$01          ; EXPECTED = 1.0000001

  ; GAP 25: 3/8 ULP -> STAYS
  BYTE $3F,$80,$00,$01          ; A = 1.0000001
  BYTE $33,$40,$00,$00          ; B = 4.4703484e-08
  BYTE $3F,$80,$00,$01          ; EXPECTED = 1.0000001

  ; GAP 26: VANISHES -> 1.0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $32,$FF,$FF,$FF          ; B = 2.980232e-08
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; GAP 27: VANISHES -> 1.0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $32,$80,$00,$00          ; B = 1.4901161e-08
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; GAP 24 TIE ON ALL-ONES -> CARRY TO 2.0
  BYTE $3F,$FF,$FF,$FF          ; A = 1.9999999
  BYTE $33,$80,$00,$00          ; B = 5.9604645e-08
  BYTE $40,$00,$00,$00          ; EXPECTED = 2.0

  ; MAX + HALF ULP: TIE, ODD -> OVERFLOW TO INF
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $73,$00,$00,$00          ; B = 1.0141205e+31
  BYTE $7F,$80,$00,$00          ; EXPECTED = inf

  ; MAX + JUST UNDER HALF ULP -> STAYS MAX
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $72,$FF,$FF,$FF          ; B = 1.0141204e+31
  BYTE $7F,$7F,$FF,$FF          ; EXPECTED = 3.4028235e+38

  ; MAX + MAX -> INF
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $7F,$7F,$FF,$FF          ; B = 3.4028235e+38
  BYTE $7F,$80,$00,$00          ; EXPECTED = inf

  ; MIN NORMAL + MIN NORMAL -> 2^-125
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $01,$00,$00,$00          ; EXPECTED = 2.3509887e-38

  ; MIN NORMAL + 1 -> 1
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; DENORMAL INPUT (= ZERO) + 1 -> 1
  BYTE $00,$40,$00,$00          ; A = 5.877472e-39
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

N_TEST_ADD_BND        EQU 13

M_TEST_SUB_BND_VECTORS:

  ; GAP 24 BELOW POWER OF 2: STICKY -> 0.99999994
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$80,$00,$01          ; B = 5.960465e-08
  BYTE $3F,$7F,$FF,$FF          ; EXPECTED = 0.99999994

  ; GAP 25 JUST OVER QUARTER: -> 0.99999994
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $33,$00,$00,$01          ; B = 2.9802326e-08
  BYTE $3F,$7F,$FF,$FF          ; EXPECTED = 0.99999994

  ; GAP 26: VANISHES -> 1.0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $32,$FF,$FF,$FF          ; B = 2.980232e-08
  BYTE $3F,$80,$00,$00          ; EXPECTED = 1.0

  ; 2 - 2^-23: GAP 24, EXACT RESULT -> 1.9999999
  BYTE $40,$00,$00,$00          ; A = 2.0
  BYTE $34,$00,$00,$00          ; B = 1.1920929e-07
  BYTE $3F,$FF,$FF,$FF          ; EXPECTED = 1.9999999

  ; 2 - JUST OVER 2^-23 -> 1.9999999
  BYTE $40,$00,$00,$00          ; A = 2.0
  BYTE $34,$00,$00,$01          ; B = 1.192093e-07
  BYTE $3F,$FF,$FF,$FF          ; EXPECTED = 1.9999999

  ; MIN+1ULP - MIN: DENORMAL RESULT -> FLUSH 0
  BYTE $00,$80,$00,$01          ; A = 1.1754945e-38
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; 2^-125 - 2^-126 -> 2^-126 (MIN NORMAL)
  BYTE $01,$00,$00,$00          ; A = 2.3509887e-38
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $00,$80,$00,$00          ; EXPECTED = 1.1754944e-38

  ; 1.5*2^-126 - 2^-126: DENORMAL -> FLUSH 0
  BYTE $00,$C0,$00,$00          ; A = 1.7632415e-38
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; MAX - MAX -> 0
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $7F,$7F,$FF,$FF          ; B = 3.4028235e+38
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; -MAX - MAX -> -INF
  BYTE $FF,$7F,$FF,$FF          ; A = -3.4028235e+38
  BYTE $7F,$7F,$FF,$FF          ; B = 3.4028235e+38
  BYTE $FF,$80,$00,$00          ; EXPECTED = -inf

N_TEST_SUB_BND        EQU 10

M_TEST_MUL_BND_VECTORS:

  ; 2^-64 * 2^-63 = 2^-127: DENORMAL -> FLUSH 0
  BYTE $1F,$80,$00,$00          ; A = 5.421011e-20
  BYTE $20,$00,$00,$00          ; B = 1.0842022e-19
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; 2^-64 * 1.5*2^-63: DENORMAL -> FLUSH 0
  BYTE $1F,$80,$00,$00          ; A = 5.421011e-20
  BYTE $20,$40,$00,$00          ; B = 1.6263033e-19
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; 2^-63 * 2^-63 = 2^-126: MIN NORMAL EXACTLY
  BYTE $20,$00,$00,$00          ; A = 1.0842022e-19
  BYTE $20,$00,$00,$00          ; B = 1.0842022e-19
  BYTE $00,$80,$00,$00          ; EXPECTED = 1.1754944e-38

  ; 2^-63 * 1.5*2^-63 -> 1.5*2^-126
  BYTE $20,$00,$00,$00          ; A = 1.0842022e-19
  BYTE $20,$40,$00,$00          ; B = 1.6263033e-19
  BYTE $00,$C0,$00,$00          ; EXPECTED = 1.7632415e-38

  ; MIN NORMAL * 1
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $00,$80,$00,$00          ; EXPECTED = 1.1754944e-38

  ; MIN NORMAL * 0.5: DENORMAL -> FLUSH 0
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $3F,$00,$00,$00          ; B = 0.5
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; MAX * 1
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $7F,$7F,$FF,$FF          ; EXPECTED = 3.4028235e+38

  ; MAX * (1+2^-23) -> INF
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $3F,$80,$00,$01          ; B = 1.0000001
  BYTE $7F,$80,$00,$00          ; EXPECTED = inf

  ; 2^64 * 2^64 = 2^128 -> INF
  BYTE $5F,$80,$00,$00          ; A = 1.8446744e+19
  BYTE $5F,$80,$00,$00          ; B = 1.8446744e+19
  BYTE $7F,$80,$00,$00          ; EXPECTED = inf

  ; (2^64-) * 2^64 -> JUST BELOW MAX
  BYTE $5F,$7F,$FF,$FF          ; A = 1.8446743e+19
  BYTE $5F,$80,$00,$00          ; B = 1.8446744e+19
  BYTE $7F,$7F,$FF,$FF          ; EXPECTED = 3.4028235e+38

  ; DENORMAL INPUT (= ZERO) * 2^127 -> 0
  BYTE $00,$40,$00,$00          ; A = 5.877472e-39
  BYTE $7F,$00,$00,$00          ; B = 1.7014118e+38
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; -1 * MIN NORMAL -> -MIN NORMAL
  BYTE $BF,$80,$00,$00          ; A = -1.0
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $80,$80,$00,$00          ; EXPECTED = -1.1754944e-38

N_TEST_MUL_BND        EQU 12

M_TEST_DIV_BND_VECTORS:

  ; 1 / MIN NORMAL -> 2^126
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $7E,$80,$00,$00          ; EXPECTED = 8.507059e+37

  ; MIN NORMAL / 1
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $00,$80,$00,$00          ; EXPECTED = 1.1754944e-38

  ; 1.5*2^-126 / 1.5 -> MIN NORMAL (NO PRE-SHIFT)
  BYTE $00,$C0,$00,$00          ; A = 1.7632415e-38
  BYTE $3F,$C0,$00,$00          ; B = 1.5
  BYTE $00,$80,$00,$00          ; EXPECTED = 1.1754944e-38

  ; MIN NORMAL / 1.5: PRE-SHIFT -> DENORMAL -> FLUSH 0
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $3F,$C0,$00,$00          ; B = 1.5
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; MIN NORMAL / 4: DENORMAL -> FLUSH 0
  BYTE $00,$80,$00,$00          ; A = 1.1754944e-38
  BYTE $40,$80,$00,$00          ; B = 4.0
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; 2^-125 / 2 -> MIN NORMAL
  BYTE $01,$00,$00,$00          ; A = 2.3509887e-38
  BYTE $40,$00,$00,$00          ; B = 2.0
  BYTE $00,$80,$00,$00          ; EXPECTED = 1.1754944e-38

  ; MAX / 1
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $7F,$7F,$FF,$FF          ; EXPECTED = 3.4028235e+38

  ; MAX / 0.99999994 -> INF
  BYTE $7F,$7F,$FF,$FF          ; A = 3.4028235e+38
  BYTE $3F,$7F,$FF,$FF          ; B = 0.99999994
  BYTE $7F,$80,$00,$00          ; EXPECTED = inf

  ; 2^127 / 0.5 = 2^128 -> INF
  BYTE $7F,$00,$00,$00          ; A = 1.7014118e+38
  BYTE $3F,$00,$00,$00          ; B = 0.5
  BYTE $7F,$80,$00,$00          ; EXPECTED = inf

  ; 1 / MAX -> ~2^-128: DENORMAL -> FLUSH 0
  BYTE $3F,$80,$00,$00          ; A = 1.0
  BYTE $7F,$7F,$FF,$FF          ; B = 3.4028235e+38
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; DENORMAL INPUT (= ZERO) / 1 -> 0
  BYTE $00,$40,$00,$00          ; A = 5.877472e-39
  BYTE $3F,$80,$00,$00          ; B = 1.0
  BYTE $00,$00,$00,$00          ; EXPECTED = 0.0

  ; -2 / MIN NORMAL -> -2^127
  BYTE $C0,$00,$00,$00          ; A = -2.0
  BYTE $00,$80,$00,$00          ; B = 1.1754944e-38
  BYTE $FF,$00,$00,$00          ; EXPECTED = -1.7014118e+38

  ; 2^127 / 0.75: EXPONENT 255 BEFORE PRE-SHIFT, 254 AFTER
  BYTE $7F,$00,$00,$00          ; A = 1.7014118e+38
  BYTE $3F,$40,$00,$00          ; B = 0.75
  BYTE $7F,$2A,$AA,$AB          ; EXPECTED = 2.2685491e+38
  
N_TEST_DIV_BND        EQU 13



; =============================================================================
; FP RANDOM VECTORS -- 200 PER OPERATION, NORMAL RANGE ONLY
; EXPECTED = IEEE 754 SINGLE, ROUND TO NEAREST EVEN (PYTHON/NUMPY FLOAT32)
; GENERATOR SEED 1802 -- THE SAME SEED ALWAYS GIVES THE SAME TABLE
; ADD/SUB: EXPONENT GAPS 0..30 (WEIGHTED TOWARD SMALL GAPS), MIXED SIGNS
; MUL/DIV: EXPONENTS 80..174, MIXED SIGNS
; NO DENORMAL OR OVERFLOW RESULTS; EXACT CANCELLATION EXPECTS +0.0
; =============================================================================
;
; ADD THESE LINES TO FPT_SUITE_TABLE, BEFORE THE BYTE $FF:
;
;  WORD M_TEST_ADD_RAND_VECTORS, P_MATH_004_420_FP_ADD, M_TEST_ADD_RAND_NAME
;  BYTE N_TEST_ADD_RAND
;  WORD M_TEST_SUB_RAND_VECTORS, P_MATH_004_430_FP_SUB, M_TEST_SUB_RAND_NAME
;  BYTE N_TEST_SUB_RAND
;  WORD M_TEST_MUL_RAND_VECTORS, P_MATH_004_400_FP_MUL, M_TEST_MUL_RAND_NAME
;  BYTE N_TEST_MUL_RAND
;  WORD M_TEST_DIV_RAND_VECTORS, P_MATH_004_410_FP_DIV, M_TEST_DIV_RAND_NAME
;  BYTE N_TEST_DIV_RAND
;
; =============================================================================

M_TEST_ADD_RAND_NAME: BYTE '420_FP_ADD RANDOM', UART_NUL
M_TEST_SUB_RAND_NAME: BYTE '430_FP_SUB RANDOM', UART_NUL
M_TEST_MUL_RAND_NAME: BYTE '400_FP_MUL RANDOM', UART_NUL
M_TEST_DIV_RAND_NAME: BYTE '410_FP_DIV RANDOM', UART_NUL

  IF FP_TESTS 
  
M_TEST_ADD_RAND_VECTORS:

  BYTE $C7,$40,$96,$6E, $C3,$23,$E5,$97, $C7,$41,$3A,$54   ; ADD   1
  BYTE $42,$45,$69,$05, $42,$91,$49,$23, $42,$F3,$FD,$A6   ; ADD   2
  BYTE $BF,$3A,$04,$7A, $49,$44,$06,$6A, $49,$44,$06,$5E   ; ADD   3
  BYTE $C6,$09,$39,$3C, $39,$39,$89,$5F, $C6,$09,$39,$3C   ; ADD   4
  BYTE $43,$D0,$D4,$3A, $C1,$4B,$80,$5C, $43,$CA,$78,$37   ; ADD   5
  BYTE $46,$64,$30,$23, $C4,$8B,$17,$46, $46,$52,$CD,$3A   ; ADD   6
  BYTE $36,$F8,$E5,$82, $B6,$DA,$41,$F8, $35,$75,$1C,$50   ; ADD   7
  BYTE $C4,$88,$00,$5D, $44,$1B,$FC,$2B, $C3,$E8,$09,$1E   ; ADD   8
  BYTE $34,$F3,$11,$8E, $A9,$10,$82,$41, $34,$F3,$11,$8D   ; ADD   9
  BYTE $3B,$8C,$E4,$C3, $BC,$70,$D0,$D1, $BC,$2A,$5E,$70   ; ADD  10
  BYTE $BA,$5B,$45,$DB, $3A,$DC,$DB,$1B, $3A,$5E,$70,$5B   ; ADD  11
  BYTE $C7,$79,$5B,$E1, $48,$68,$9E,$99, $48,$2A,$47,$A1   ; ADD  12
  BYTE $C1,$FE,$42,$0A, $40,$08,$73,$F2, $C1,$ED,$33,$8C   ; ADD  13
  BYTE $42,$02,$E8,$E4, $46,$57,$23,$1E, $46,$57,$A6,$07   ; ADD  14
  BYTE $49,$76,$2D,$68, $C8,$D6,$62,$2E, $49,$0A,$FC,$51   ; ADD  15
  BYTE $3E,$15,$3C,$F3, $BE,$27,$FA,$08, $BC,$95,$E8,$A8   ; ADD  16
  BYTE $43,$D8,$5D,$AC, $42,$A2,$04,$44, $44,$00,$6F,$5E   ; ADD  17
  BYTE $B2,$3D,$22,$DD, $B2,$B5,$8D,$A2, $B3,$0A,$0F,$88   ; ADD  18
  BYTE $B6,$10,$47,$6A, $B5,$9C,$D1,$0E, $B6,$5E,$AF,$F1   ; ADD  19
  BYTE $BE,$52,$BF,$3E, $BC,$CF,$75,$6D, $BE,$6C,$AD,$EC   ; ADD  20
  BYTE $2C,$AA,$59,$E1, $37,$72,$9A,$9B, $37,$72,$9A,$A0   ; ADD  21
  BYTE $38,$22,$32,$F9, $39,$5C,$F8,$CA, $39,$82,$C2,$C4   ; ADD  22
  BYTE $33,$F3,$E8,$02, $34,$39,$FE,$43, $34,$99,$F9,$22   ; ADD  23
  BYTE $39,$68,$B4,$C5, $39,$45,$A1,$3D, $39,$D7,$2B,$01   ; ADD  24
  BYTE $C5,$6A,$97,$4A, $45,$5A,$A6,$8A, $C3,$7F,$0C,$00   ; ADD  25
  BYTE $C3,$1B,$42,$A9, $C4,$05,$90,$84, $C4,$2C,$61,$2E   ; ADD  26
  BYTE $B8,$C5,$CB,$C0, $38,$E0,$EF,$ED, $37,$59,$21,$68   ; ADD  27
  BYTE $3E,$EC,$C2,$80, $3F,$63,$BD,$42, $3F,$AD,$0F,$41   ; ADD  28
  BYTE $BD,$D3,$25,$84, $38,$42,$14,$4C, $BD,$D3,$0D,$41   ; ADD  29
  BYTE $3A,$45,$1A,$CF, $C8,$2D,$19,$7C, $C8,$2D,$19,$7C   ; ADD  30
  BYTE $C2,$B6,$22,$C1, $C3,$92,$5E,$4F, $C3,$BF,$E6,$FF   ; ADD  31
  BYTE $4C,$5B,$87,$05, $4B,$B8,$13,$AF, $4C,$9B,$C8,$6E   ; ADD  32
  BYTE $32,$A8,$80,$96, $33,$86,$96,$CC, $33,$B0,$B6,$F2   ; ADD  33
  BYTE $42,$97,$A6,$8F, $42,$DF,$5D,$37, $43,$3B,$81,$E3   ; ADD  34
  BYTE $C9,$45,$D3,$A0, $49,$19,$32,$42, $C8,$32,$85,$78   ; ADD  35
  BYTE $BE,$35,$A8,$F4, $3E,$E1,$53,$32, $3E,$86,$7E,$B8   ; ADD  36
  BYTE $C5,$FE,$74,$21, $44,$CB,$BB,$76, $C5,$CB,$85,$44   ; ADD  37
  BYTE $32,$60,$33,$79, $BC,$EC,$93,$04, $BC,$EC,$92,$FD   ; ADD  38
  BYTE $42,$D1,$1E,$1D, $C2,$35,$11,$7C, $42,$6D,$2A,$BE   ; ADD  39
  BYTE $C7,$34,$44,$F9, $C7,$55,$54,$81, $C7,$C4,$CC,$BD   ; ADD  40
  BYTE $C1,$84,$AE,$C2, $42,$C4,$E1,$1C, $42,$A3,$B5,$6C   ; ADD  41
  BYTE $B3,$3B,$26,$AB, $B1,$C2,$AA,$E8, $B3,$53,$7C,$08   ; ADD  42
  BYTE $39,$1C,$F5,$46, $B9,$23,$47,$56, $B6,$CA,$42,$00   ; ADD  43
  BYTE $4B,$49,$B2,$C3, $4C,$04,$9E,$DE, $4C,$37,$0B,$8F   ; ADD  44
  BYTE $BA,$18,$88,$89, $38,$23,$F6,$CB, $BA,$0E,$49,$1C   ; ADD  45
  BYTE $BF,$7E,$94,$95, $C8,$87,$11,$8F, $C8,$87,$11,$AF   ; ADD  46
  BYTE $34,$ED,$04,$CA, $AA,$86,$B0,$B3, $34,$ED,$04,$C2   ; ADD  47
  BYTE $CA,$75,$56,$DF, $4A,$89,$10,$FF, $48,$E6,$58,$F8   ; ADD  48
  BYTE $39,$B8,$DA,$90, $48,$CC,$0B,$52, $48,$CC,$0B,$52   ; ADD  49
  BYTE $B6,$06,$7E,$4D, $36,$11,$77,$5B, $34,$2F,$90,$E0   ; ADD  50
  BYTE $B1,$98,$0F,$02, $32,$70,$2B,$95, $32,$24,$24,$14   ; ADD  51
  BYTE $C5,$C3,$B8,$CE, $C6,$52,$6D,$80, $C6,$9A,$24,$F4   ; ADD  52
  BYTE $33,$F9,$5E,$9A, $32,$17,$0D,$75, $34,$06,$20,$24   ; ADD  53
  BYTE $B5,$FB,$55,$A6, $B4,$0C,$B7,$9C, $B6,$06,$76,$4D   ; ADD  54
  BYTE $C3,$E5,$5E,$37, $43,$F7,$FE,$81, $42,$15,$02,$50   ; ADD  55
  BYTE $B4,$79,$5B,$54, $B4,$2C,$CA,$E3, $B4,$D3,$13,$1C   ; ADD  56
  BYTE $28,$AE,$CF,$11, $34,$1B,$E1,$A8, $34,$1B,$E1,$A9   ; ADD  57
  BYTE $BB,$7A,$DB,$B5, $BB,$3D,$8F,$6B, $BB,$DC,$35,$90   ; ADD  58
  BYTE $4A,$25,$E8,$8C, $3D,$9D,$36,$C7, $4A,$25,$E8,$8C   ; ADD  59
  BYTE $37,$1F,$0A,$0B, $37,$0A,$3E,$7C, $37,$94,$A4,$44   ; ADD  60
  BYTE $37,$96,$C4,$3E, $A9,$C6,$F1,$AB, $37,$96,$C4,$3E   ; ADD  61
  BYTE $A4,$7D,$EF,$8F, $33,$41,$07,$D8, $33,$41,$07,$D8   ; ADD  62
  BYTE $4B,$18,$44,$06, $4B,$78,$7F,$C1, $4B,$C8,$61,$E4   ; ADD  63
  BYTE $44,$5E,$0B,$2C, $37,$55,$AE,$B3, $44,$5E,$0B,$2C   ; ADD  64
  BYTE $45,$0F,$A3,$29, $44,$BD,$42,$BE, $45,$6E,$44,$88   ; ADD  65
  BYTE $4A,$3E,$18,$58, $CA,$AF,$BC,$28, $CA,$21,$5F,$F8   ; ADD  66
  BYTE $C5,$D9,$24,$D5, $C5,$8D,$E5,$1F, $C6,$33,$84,$FA   ; ADD  67
  BYTE $CB,$18,$9C,$9C, $CB,$2F,$F5,$1F, $CB,$A4,$48,$DE   ; ADD  68
  BYTE $BA,$CC,$89,$6F, $2F,$22,$A6,$A6, $BA,$CC,$89,$6E   ; ADD  69
  BYTE $35,$70,$49,$EA, $B7,$45,$BE,$CA, $B7,$36,$BA,$2B   ; ADD  70
  BYTE $4C,$2A,$B2,$47, $4C,$26,$1E,$47, $4C,$A8,$68,$47   ; ADD  71
  BYTE $BC,$A5,$FB,$88, $BB,$CB,$0C,$39, $BC,$D8,$BE,$96   ; ADD  72
  BYTE $3D,$FE,$16,$73, $BC,$C1,$CB,$9B, $3D,$CD,$A3,$8C   ; ADD  73
  BYTE $47,$A5,$CC,$80, $C7,$05,$68,$01, $47,$46,$30,$FF   ; ADD  74
  BYTE $3A,$49,$31,$EC, $3A,$38,$42,$FC, $3A,$C0,$BA,$74   ; ADD  75
  BYTE $3B,$8F,$E4,$72, $3C,$BA,$09,$25, $3C,$DE,$02,$42   ; ADD  76
  BYTE $46,$B9,$C9,$A0, $45,$A1,$1B,$05, $46,$E2,$10,$61   ; ADD  77
  BYTE $CB,$49,$DF,$15, $CC,$29,$7B,$6E, $CC,$5B,$F3,$33   ; ADD  78
  BYTE $46,$3D,$03,$D1, $46,$44,$F1,$F9, $46,$C0,$FA,$E5   ; ADD  79
  BYTE $BF,$AA,$7C,$0B, $40,$A1,$CD,$14, $40,$6E,$5C,$22   ; ADD  80
  BYTE $33,$A3,$9B,$DC, $B0,$83,$9B,$BC, $33,$A1,$8D,$6D   ; ADD  81
  BYTE $BF,$1F,$86,$F7, $3F,$7D,$C5,$78, $3E,$BC,$7D,$02   ; ADD  82
  BYTE $B8,$70,$41,$D2, $A9,$98,$06,$C1, $B8,$70,$41,$D2   ; ADD  83
  BYTE $35,$11,$B3,$7D, $35,$1F,$E1,$95, $35,$98,$CA,$89   ; ADD  84
  BYTE $BE,$98,$D3,$05, $3D,$9E,$0A,$75, $BE,$62,$A0,$D0   ; ADD  85
  BYTE $40,$A8,$E5,$0F, $BE,$A8,$DA,$A6, $40,$9E,$57,$65   ; ADD  86
  BYTE $33,$F8,$23,$E0, $32,$21,$E6,$0C, $34,$06,$30,$51   ; ADD  87
  BYTE $C1,$C7,$CE,$34, $40,$82,$F2,$78, $C1,$A7,$11,$96   ; ADD  88
  BYTE $B9,$20,$B2,$8A, $31,$E9,$BB,$D9, $B9,$20,$B0,$B7   ; ADD  89
  BYTE $2C,$78,$B6,$12, $3A,$CF,$EF,$29, $3A,$CF,$EF,$29   ; ADD  90
  BYTE $3B,$03,$0F,$E9, $3C,$A7,$40,$6B, $3C,$B7,$A2,$68   ; ADD  91
  BYTE $B4,$B2,$39,$33, $26,$E8,$88,$52, $B4,$B2,$39,$33   ; ADD  92
  BYTE $CA,$EA,$E5,$C8, $CA,$26,$8C,$C6, $CB,$1F,$16,$16   ; ADD  93
  BYTE $B4,$FD,$BF,$65, $B4,$9C,$71,$ED, $B5,$4D,$18,$A9   ; ADD  94
  BYTE $3A,$5E,$A4,$55, $B9,$E5,$20,$B3, $39,$D8,$27,$F7   ; ADD  95
  BYTE $BC,$FF,$CC,$81, $40,$DB,$B8,$82, $40,$DA,$B8,$B5   ; ADD  96
  BYTE $B3,$ED,$D1,$E7, $33,$9C,$AC,$08, $B3,$22,$4B,$BE   ; ADD  97
  BYTE $4A,$00,$2D,$3F, $BC,$88,$78,$96, $4A,$00,$2D,$3F   ; ADD  98
  BYTE $C7,$ED,$79,$8F, $46,$99,$1A,$72, $C7,$C7,$32,$F2   ; ADD  99
  BYTE $30,$6E,$C9,$C9, $B2,$B1,$98,$76, $B2,$AA,$22,$28   ; ADD 100
  BYTE $C0,$A8,$54,$27, $C1,$12,$18,$BA, $C1,$66,$42,$CE   ; ADD 101
  BYTE $B8,$16,$DC,$72, $B7,$D1,$7B,$4A, $B8,$7F,$9A,$17   ; ADD 102
  BYTE $4A,$90,$8D,$8B, $4B,$77,$CA,$62, $4B,$A0,$08,$94   ; ADD 103
  BYTE $C1,$31,$15,$D0, $49,$16,$FF,$48, $49,$16,$FE,$97   ; ADD 104
  BYTE $39,$C2,$BD,$C8, $39,$D9,$1E,$F2, $3A,$4D,$EE,$5D   ; ADD 105
  BYTE $3A,$3B,$E7,$FE, $48,$F3,$FA,$90, $48,$F3,$FA,$90   ; ADD 106
  BYTE $BB,$86,$76,$17, $3B,$AF,$05,$DE, $3A,$A2,$3F,$1C   ; ADD 107
  BYTE $32,$F9,$5A,$E4, $B2,$CB,$A5,$2E, $31,$B6,$D6,$D8   ; ADD 108
  BYTE $BC,$BC,$E6,$7D, $31,$47,$6B,$06, $BC,$BC,$E6,$7B   ; ADD 109
  BYTE $38,$80,$0B,$EB, $3A,$13,$73,$0C, $3A,$23,$74,$89   ; ADD 110
  BYTE $BE,$C4,$28,$34, $42,$C0,$38,$86, $42,$BF,$74,$5E   ; ADD 111
  BYTE $C5,$76,$BE,$F5, $C5,$FE,$40,$88, $C6,$3C,$D0,$01   ; ADD 112
  BYTE $44,$80,$19,$3E, $C5,$6A,$DD,$ED, $C5,$2A,$D1,$4E   ; ADD 113
  BYTE $C9,$50,$7B,$11, $4A,$42,$75,$01, $4A,$0E,$56,$3D   ; ADD 114
  BYTE $B9,$ED,$6D,$05, $BA,$71,$8A,$C4, $BA,$B4,$20,$A3   ; ADD 115
  BYTE $3A,$84,$88,$89, $BB,$93,$83,$18, $BB,$64,$C1,$EC   ; ADD 116
  BYTE $2D,$DE,$B6,$08, $B8,$4B,$21,$84, $B8,$4B,$21,$7D   ; ADD 117
  BYTE $44,$B4,$D1,$20, $CA,$A8,$34,$12, $CA,$A8,$28,$C5   ; ADD 118
  BYTE $40,$C1,$1B,$BB, $42,$31,$FF,$81, $42,$4A,$22,$F8   ; ADD 119
  BYTE $C2,$A8,$D8,$6B, $42,$A6,$8C,$85, $BF,$92,$F9,$80   ; ADD 120
  BYTE $45,$68,$C5,$0F, $45,$A1,$08,$C6, $46,$0A,$B5,$A7   ; ADD 121
  BYTE $B3,$A5,$7B,$1E, $32,$75,$55,$4A, $B3,$86,$D0,$75   ; ADD 122
  BYTE $38,$B0,$E3,$41, $B2,$06,$7D,$F4, $38,$B0,$DF,$0D   ; ADD 123
  BYTE $3B,$4E,$44,$B3, $B9,$97,$63,$0C, $3B,$3B,$58,$52   ; ADD 124
  BYTE $B4,$A8,$82,$B5, $35,$45,$2E,$CA, $34,$E1,$DA,$DF   ; ADD 125
  BYTE $BE,$FF,$F5,$90, $BF,$D4,$3B,$E2, $C0,$0A,$1C,$A3   ; ADD 126
  BYTE $44,$55,$85,$26, $44,$47,$93,$8A, $44,$CE,$8C,$58   ; ADD 127
  BYTE $3A,$E5,$00,$8A, $3A,$B5,$BF,$05, $3B,$4D,$5F,$C8   ; ADD 128
  BYTE $3B,$5B,$24,$21, $3A,$20,$B2,$CC, $3B,$81,$A8,$6A   ; ADD 129
  BYTE $32,$EB,$CF,$FB, $B3,$55,$2D,$02, $B2,$BE,$8A,$09   ; ADD 130
  BYTE $3A,$BE,$7E,$69, $BA,$68,$03,$52, $3A,$14,$F9,$80   ; ADD 131
  BYTE $43,$F5,$CD,$59, $43,$F4,$85,$95, $44,$75,$29,$77   ; ADD 132
  BYTE $B8,$F1,$D8,$1C, $B9,$21,$E4,$FF, $B9,$8D,$68,$86   ; ADD 133
  BYTE $4C,$68,$35,$45, $4B,$84,$FB,$38, $4C,$95,$59,$70   ; ADD 134
  BYTE $3C,$8A,$15,$1C, $BC,$A8,$A0,$A3, $BB,$74,$5C,$38   ; ADD 135
  BYTE $48,$7E,$30,$88, $CA,$E7,$F8,$1E, $CA,$E0,$06,$9A   ; ADD 136
  BYTE $BE,$08,$7A,$67, $BD,$26,$95,$CE, $BE,$32,$1F,$DA   ; ADD 137
  BYTE $BA,$8E,$A9,$70, $3C,$55,$DA,$FD, $3C,$44,$05,$CF   ; ADD 138
  BYTE $36,$18,$97,$3D, $BD,$98,$CB,$77, $BD,$98,$CA,$46   ; ADD 139
  BYTE $32,$53,$9D,$C9, $B1,$28,$B2,$26, $32,$29,$71,$40   ; ADD 140
  BYTE $B8,$1B,$EF,$27, $C5,$AA,$F9,$FD, $C5,$AA,$F9,$FD   ; ADD 141
  BYTE $BD,$40,$D4,$76, $C0,$E9,$70,$08, $C0,$EA,$F1,$B1   ; ADD 142
  BYTE $41,$58,$7E,$91, $C1,$4D,$FD,$AA, $3F,$28,$0E,$70   ; ADD 143
  BYTE $B4,$47,$D4,$3A, $35,$70,$7A,$33, $35,$3E,$85,$24   ; ADD 144
  BYTE $CB,$F7,$84,$DB, $4B,$FF,$23,$46, $49,$73,$CD,$60   ; ADD 145
  BYTE $29,$27,$02,$97, $37,$79,$6D,$BD, $37,$79,$6D,$BD   ; ADD 146
  BYTE $48,$D9,$35,$CD, $C7,$62,$93,$4B, $48,$BC,$E3,$64   ; ADD 147
  BYTE $B8,$00,$63,$36, $B8,$B6,$C6,$DA, $B8,$F6,$F8,$75   ; ADD 148
  BYTE $B2,$55,$1F,$A1, $32,$64,$31,$FE, $30,$71,$25,$D0   ; ADD 149
  BYTE $BC,$D8,$25,$79, $BC,$F2,$7C,$3B, $BD,$65,$50,$DA   ; ADD 150
  BYTE $4B,$5B,$5E,$01, $CC,$2A,$C4,$16, $CB,$E7,$D9,$2C   ; ADD 151
  BYTE $CD,$3A,$0F,$43, $CD,$24,$69,$96, $CD,$AF,$3C,$6C   ; ADD 152
  BYTE $32,$C7,$02,$3B, $B3,$38,$38,$05, $B2,$A9,$6D,$CF   ; ADD 153
  BYTE $B4,$17,$E1,$93, $B4,$36,$19,$0A, $B4,$A6,$FD,$4E   ; ADD 154
  BYTE $3B,$A1,$B2,$B4, $3B,$ED,$63,$8C, $3C,$47,$8B,$20   ; ADD 155
  BYTE $C0,$A2,$A3,$28, $C0,$ED,$9B,$C7, $C1,$48,$1F,$78   ; ADD 156
  BYTE $4D,$37,$4D,$64, $CD,$7B,$41,$7A, $CC,$87,$E8,$2C   ; ADD 157
  BYTE $BA,$2D,$79,$56, $B9,$E6,$08,$47, $BA,$90,$3E,$BD   ; ADD 158
  BYTE $28,$D5,$E9,$EE, $34,$BC,$43,$44, $34,$BC,$43,$45   ; ADD 159
  BYTE $B4,$02,$DA,$7A, $37,$2D,$5A,$87, $37,$2B,$4F,$1D   ; ADD 160
  BYTE $3A,$93,$1B,$61, $B9,$9C,$4C,$64, $3A,$58,$10,$90   ; ADD 161
  BYTE $BA,$A9,$8E,$C9, $BA,$DE,$CF,$59, $BB,$44,$2F,$11   ; ADD 162
  BYTE $BD,$4F,$54,$BC, $BC,$FA,$F5,$4E, $BD,$A6,$67,$B2   ; ADD 163
  BYTE $C0,$54,$48,$2A, $3E,$0E,$4B,$8A, $C0,$4B,$63,$71   ; ADD 164
  BYTE $3B,$38,$17,$D7, $45,$0A,$45,$31, $45,$0A,$45,$3D   ; ADD 165
  BYTE $BC,$A6,$26,$BA, $BC,$B6,$33,$47, $BD,$2E,$2D,$00   ; ADD 166
  BYTE $C6,$27,$FF,$D7, $C5,$A9,$F8,$97, $C6,$7C,$FC,$22   ; ADD 167
  BYTE $3C,$E8,$16,$ED, $3C,$EE,$6F,$34, $3D,$6B,$43,$10   ; ADD 168
  BYTE $3B,$47,$BD,$91, $47,$36,$CB,$CE, $47,$36,$CB,$CF   ; ADD 169
  BYTE $BF,$DE,$42,$31, $BF,$BA,$0B,$1A, $C0,$4C,$26,$A6   ; ADD 170
  BYTE $B4,$AB,$01,$C8, $34,$89,$2F,$41, $B3,$87,$4A,$1C   ; ADD 171
  BYTE $39,$24,$F0,$1A, $B8,$88,$7B,$11, $38,$C1,$65,$23   ; ADD 172
  BYTE $46,$58,$B9,$28, $45,$D1,$60,$67, $46,$A0,$B4,$AE   ; ADD 173
  BYTE $BC,$41,$E0,$33, $3A,$9D,$34,$31, $BC,$2E,$39,$AD   ; ADD 174
  BYTE $43,$42,$AD,$76, $42,$56,$E0,$BE, $43,$78,$65,$A6   ; ADD 175
  BYTE $B7,$08,$10,$F2, $B5,$AE,$F2,$99, $B7,$1D,$EF,$45   ; ADD 176
  BYTE $3E,$08,$A0,$B8, $3E,$3E,$3C,$82, $3E,$A3,$6E,$9D   ; ADD 177
  BYTE $3B,$87,$98,$28, $2E,$01,$0D,$93, $3B,$87,$98,$28   ; ADD 178
  BYTE $C0,$1A,$48,$57, $C0,$DD,$B2,$95, $C1,$15,$6B,$60   ; ADD 179
  BYTE $37,$78,$E0,$CD, $BA,$21,$71,$AB, $BA,$1D,$8E,$28   ; ADD 180
  BYTE $BD,$D5,$82,$CC, $3D,$8F,$32,$09, $BD,$0C,$A1,$86   ; ADD 181
  BYTE $46,$10,$E8,$07, $46,$73,$37,$F5, $46,$C2,$0F,$FE   ; ADD 182
  BYTE $C0,$5B,$0B,$3C, $40,$2F,$1F,$D6, $BF,$2F,$AD,$98   ; ADD 183
  BYTE $B6,$E8,$E1,$62, $2C,$45,$6D,$C6, $B6,$E8,$E1,$5C   ; ADD 184
  BYTE $34,$EB,$AC,$2D, $42,$8B,$74,$65, $42,$8B,$74,$65   ; ADD 185
  BYTE $BB,$0D,$01,$76, $BA,$37,$84,$8A, $BB,$3A,$E2,$98   ; ADD 186
  BYTE $B5,$54,$F3,$7D, $34,$D6,$68,$A6, $B4,$D3,$7E,$54   ; ADD 187
  BYTE $B2,$AB,$C0,$76, $BE,$A3,$D6,$99, $BE,$A3,$D6,$9A   ; ADD 188
  BYTE $44,$6E,$B7,$C7, $45,$86,$80,$24, $45,$A4,$57,$1D   ; ADD 189
  BYTE $CD,$11,$C0,$9F, $CD,$65,$2D,$EA, $CD,$BB,$77,$44   ; ADD 190
  BYTE $34,$38,$0E,$96, $34,$60,$99,$2B, $34,$CC,$53,$E0   ; ADD 191
  BYTE $34,$A3,$FD,$2B, $B4,$0C,$44,$C4, $34,$3B,$B5,$92   ; ADD 192
  BYTE $4A,$7C,$1C,$2D, $CB,$71,$8B,$28, $CB,$32,$84,$1D   ; ADD 193
  BYTE $B7,$99,$C6,$FF, $B7,$A5,$4F,$6A, $B8,$1F,$8B,$34   ; ADD 194
  BYTE $3D,$9F,$6D,$2B, $3E,$2E,$4D,$1E, $3E,$7E,$03,$B4   ; ADD 195
  BYTE $31,$3D,$D5,$F1, $3C,$2E,$1B,$10, $3C,$2E,$1B,$13   ; ADD 196
  BYTE $3C,$87,$D6,$EF, $BD,$EC,$D9,$38, $BD,$CA,$E3,$7C   ; ADD 197
  BYTE $C8,$85,$BC,$D3, $C7,$8A,$10,$01, $C8,$A8,$40,$D3   ; ADD 198
  BYTE $BA,$37,$4B,$9C, $3A,$4E,$50,$AB, $38,$B8,$28,$78   ; ADD 199
  BYTE $BE,$67,$1A,$B8, $32,$FA,$90,$F0, $BE,$67,$1A,$B6   ; ADD 200

N_TEST_ADD_RAND        EQU 200

M_TEST_SUB_RAND_VECTORS:

  BYTE $C5,$8A,$67,$87, $47,$EE,$99,$7D, $C7,$F7,$3F,$F5   ; SUB   1
  BYTE $B6,$EA,$96,$F0, $32,$AA,$1E,$17, $B6,$EB,$41,$0E   ; SUB   2
  BYTE $42,$01,$EC,$8E, $4C,$4F,$EA,$A3, $CC,$4F,$EA,$9B   ; SUB   3
  BYTE $CB,$A3,$4E,$27, $4B,$B6,$F8,$A2, $CC,$2D,$23,$64   ; SUB   4
  BYTE $C5,$A0,$9C,$24, $C5,$B4,$29,$7E, $44,$1C,$6A,$D0   ; SUB   5
  BYTE $C0,$F7,$F4,$7F, $42,$66,$59,$3E, $C2,$82,$AB,$E7   ; SUB   6
  BYTE $4A,$8C,$D1,$D2, $4A,$D3,$8D,$D6, $CA,$0D,$78,$08   ; SUB   7
  BYTE $C3,$EC,$10,$FC, $C3,$CD,$78,$E6, $C2,$74,$C0,$B0   ; SUB   8
  BYTE $4D,$15,$26,$EA, $4C,$94,$14,$ED, $4C,$96,$38,$E7   ; SUB   9
  BYTE $BA,$34,$7D,$71, $39,$00,$95,$E7, $BA,$54,$A2,$EB   ; SUB  10
  BYTE $35,$34,$7B,$0D, $B4,$F0,$A9,$F9, $35,$96,$68,$05   ; SUB  11
  BYTE $37,$F2,$F3,$15, $46,$F3,$F0,$25, $C6,$F3,$F0,$25   ; SUB  12
  BYTE $38,$3D,$90,$31, $B8,$05,$AE,$AE, $38,$A1,$9F,$70   ; SUB  13
  BYTE $BB,$29,$7B,$DA, $3C,$88,$E8,$DF, $BC,$9E,$18,$5A   ; SUB  14
  BYTE $33,$EA,$20,$EE, $33,$3A,$B7,$85, $33,$8C,$C5,$2C   ; SUB  15
  BYTE $C4,$AE,$A4,$31, $B8,$15,$E5,$2F, $C4,$AE,$A4,$31   ; SUB  16
  BYTE $3D,$3B,$6A,$1A, $BA,$85,$33,$BC, $3D,$3F,$93,$B8   ; SUB  17
  BYTE $BE,$29,$3C,$8E, $3F,$B4,$6A,$4E, $BF,$C9,$91,$E0   ; SUB  18
  BYTE $3D,$28,$2F,$37, $3E,$C3,$DA,$A7, $BE,$AE,$D4,$C0   ; SUB  19
  BYTE $48,$38,$4C,$19, $46,$C3,$93,$00, $48,$1F,$D9,$B9   ; SUB  20
  BYTE $3F,$AE,$73,$F7, $3F,$CA,$72,$8C, $BE,$5F,$F4,$A8   ; SUB  21
  BYTE $3A,$32,$16,$B5, $C8,$EC,$17,$04, $48,$EC,$17,$04   ; SUB  22
  BYTE $3C,$20,$8C,$A6, $3C,$10,$61,$7F, $3A,$81,$59,$38   ; SUB  23
  BYTE $B2,$2F,$CB,$67, $30,$25,$4A,$95, $B2,$3A,$20,$10   ; SUB  24
  BYTE $3C,$D9,$FD,$A3, $3C,$9A,$67,$F7, $3B,$FE,$56,$B0   ; SUB  25
  BYTE $3C,$75,$90,$55, $BD,$B3,$75,$FB, $3D,$D2,$28,$06   ; SUB  26
  BYTE $47,$11,$1A,$8F, $BB,$2E,$AB,$21, $47,$11,$1A,$90   ; SUB  27
  BYTE $42,$EF,$9A,$FA, $42,$EA,$BC,$B7, $40,$1B,$C8,$60   ; SUB  28
  BYTE $33,$30,$BA,$F6, $BC,$2A,$16,$5F, $3C,$2A,$16,$8B   ; SUB  29
  BYTE $BB,$21,$65,$93, $BB,$0B,$86,$06, $B9,$AE,$FC,$68   ; SUB  30
  BYTE $C1,$70,$85,$C7, $C0,$FF,$51,$87, $C0,$E1,$BA,$07   ; SUB  31
  BYTE $2E,$DD,$E3,$AA, $3B,$89,$3C,$01, $BB,$89,$3C,$01   ; SUB  32
  BYTE $BB,$08,$36,$E1, $41,$E3,$D0,$7D, $C1,$E3,$D4,$BF   ; SUB  33
  BYTE $4C,$E4,$F6,$13, $4B,$F7,$1C,$DF, $4C,$A7,$2E,$DB   ; SUB  34
  BYTE $C1,$B3,$07,$D6, $4D,$3D,$4C,$24, $CD,$3D,$4C,$25   ; SUB  35
  BYTE $BD,$1D,$39,$A7, $BE,$62,$AD,$0B, $3E,$3B,$5E,$A1   ; SUB  36
  BYTE $3D,$53,$D3,$57, $49,$69,$82,$5D, $C9,$69,$82,$5C   ; SUB  37
  BYTE $B6,$16,$57,$40, $36,$7D,$A5,$E0, $B6,$C9,$FE,$90   ; SUB  38
  BYTE $41,$60,$CC,$C2, $C2,$22,$31,$D7, $42,$5A,$65,$08   ; SUB  39
  BYTE $B3,$A0,$75,$CD, $34,$0B,$7C,$D0, $B4,$5B,$B7,$B6   ; SUB  40
  BYTE $3E,$1E,$EC,$0D, $3E,$35,$CE,$71, $BC,$B7,$13,$20   ; SUB  41
  BYTE $42,$E6,$58,$75, $C2,$7D,$77,$CE, $43,$32,$8A,$2E   ; SUB  42
  BYTE $BD,$31,$7E,$24, $48,$1A,$D7,$E8, $C8,$1A,$D7,$EB   ; SUB  43
  BYTE $C6,$13,$F5,$91, $47,$DC,$A0,$D4, $C7,$EF,$1F,$86   ; SUB  44
  BYTE $4A,$3A,$3B,$1C, $4B,$3D,$8C,$93, $CB,$0E,$FD,$CC   ; SUB  45
  BYTE $AA,$72,$01,$A0, $B6,$50,$F4,$6D, $36,$50,$F4,$6C   ; SUB  46
  BYTE $4B,$07,$25,$2B, $CA,$9A,$6C,$C4, $4B,$54,$5B,$8D   ; SUB  47
  BYTE $32,$80,$77,$6E, $B4,$65,$29,$DC, $34,$75,$38,$CA   ; SUB  48
  BYTE $3C,$C4,$DD,$C1, $BC,$93,$E4,$7B, $3D,$2C,$61,$1E   ; SUB  49
  BYTE $C4,$78,$98,$D4, $C4,$32,$01,$41, $C3,$8D,$2F,$26   ; SUB  50
  BYTE $45,$4B,$F7,$D4, $C4,$3D,$A5,$9A, $45,$7B,$61,$3A   ; SUB  51
  BYTE $B2,$DB,$14,$B2, $32,$BB,$77,$F0, $B3,$4B,$46,$51   ; SUB  52
  BYTE $CA,$97,$20,$E9, $4A,$94,$7A,$C7, $CB,$15,$CD,$D8   ; SUB  53
  BYTE $BA,$C9,$8B,$C1, $32,$2C,$B6,$54, $BA,$C9,$8C,$17   ; SUB  54
  BYTE $B6,$6B,$2C,$DF, $33,$F9,$58,$0C, $B6,$72,$F7,$9F   ; SUB  55
  BYTE $3D,$EF,$64,$EB, $BD,$F8,$CF,$85, $3E,$74,$1A,$38   ; SUB  56
  BYTE $B6,$5F,$74,$26, $35,$13,$78,$38, $B6,$82,$29,$1A   ; SUB  57
  BYTE $BA,$93,$3F,$25, $39,$44,$D3,$08, $BA,$AB,$D9,$86   ; SUB  58
  BYTE $B4,$28,$AA,$82, $3E,$85,$BA,$F2, $BE,$85,$BA,$F7   ; SUB  59
  BYTE $CB,$AB,$EE,$A0, $4B,$9A,$9B,$C3, $CC,$23,$45,$32   ; SUB  60
  BYTE $34,$F6,$BD,$44, $B4,$12,$7B,$EA, $35,$1F,$FD,$9C   ; SUB  61
  BYTE $3C,$2E,$A4,$2B, $BD,$EF,$92,$7E, $3E,$02,$B3,$82   ; SUB  62
  BYTE $C1,$84,$D2,$C3, $41,$BF,$1D,$A6, $C2,$21,$F8,$34   ; SUB  63
  BYTE $C4,$7D,$36,$F5, $C4,$1C,$3D,$19, $C3,$C1,$F3,$B8   ; SUB  64
  BYTE $34,$1C,$68,$BC, $34,$59,$A9,$4A, $B3,$75,$02,$38   ; SUB  65
  BYTE $3B,$B6,$DE,$D0, $3B,$D1,$9C,$A3, $BA,$55,$EE,$98   ; SUB  66
  BYTE $49,$3D,$3C,$CD, $45,$B8,$6F,$7C, $49,$3B,$CB,$EE   ; SUB  67
  BYTE $B7,$3D,$A1,$A3, $39,$E1,$D6,$2A, $B9,$E7,$C3,$37   ; SUB  68
  BYTE $CB,$FF,$DB,$9C, $4C,$F0,$A8,$E8, $CD,$18,$4F,$E8   ; SUB  69
  BYTE $B9,$9C,$5C,$12, $37,$B1,$7B,$08, $B9,$A7,$73,$C2   ; SUB  70
  BYTE $48,$8C,$D1,$70, $C7,$64,$0F,$C2, $48,$A9,$53,$68   ; SUB  71
  BYTE $4B,$94,$84,$C6, $4C,$65,$6A,$9C, $CC,$1B,$28,$39   ; SUB  72
  BYTE $45,$52,$D9,$3C, $C6,$A3,$20,$41, $46,$BD,$7B,$68   ; SUB  73
  BYTE $3B,$71,$A4,$C0, $B9,$92,$74,$0A, $3B,$81,$F9,$A1   ; SUB  74
  BYTE $B3,$45,$E5,$EB, $B3,$74,$C9,$84, $32,$3B,$8E,$64   ; SUB  75
  BYTE $B2,$3F,$6F,$C5, $32,$4F,$F7,$9D, $B2,$C7,$B3,$B1   ; SUB  76
  BYTE $41,$AB,$25,$B0, $4C,$10,$79,$C7, $CC,$10,$79,$C2   ; SUB  77
  BYTE $C7,$09,$7A,$0D, $B9,$D1,$B8,$B3, $C7,$09,$7A,$0D   ; SUB  78
  BYTE $40,$CB,$BF,$C9, $40,$A9,$37,$DC, $3F,$8A,$1F,$B4   ; SUB  79
  BYTE $CA,$C2,$23,$A5, $3E,$38,$91,$A7, $CA,$C2,$23,$A5   ; SUB  80
  BYTE $BD,$15,$7C,$BA, $33,$27,$7B,$F5, $BD,$15,$7C,$C4   ; SUB  81
  BYTE $41,$E3,$F9,$00, $40,$DC,$39,$20, $41,$AC,$EA,$B8   ; SUB  82
  BYTE $35,$18,$B8,$17, $29,$F2,$D3,$06, $35,$18,$B8,$15   ; SUB  83
  BYTE $B6,$6A,$CB,$46, $C3,$1C,$5A,$A6, $43,$1C,$5A,$A6   ; SUB  84
  BYTE $C5,$92,$FA,$4E, $45,$E2,$CF,$09, $C6,$3A,$E4,$AC   ; SUB  85
  BYTE $CC,$40,$4D,$D4, $CC,$DA,$53,$3F, $4C,$74,$58,$AA   ; SUB  86
  BYTE $C7,$EE,$32,$3D, $C7,$46,$5E,$CF, $C7,$8B,$02,$D6   ; SUB  87
  BYTE $3F,$77,$26,$DD, $BF,$A2,$CD,$D8, $40,$0F,$30,$A3   ; SUB  88
  BYTE $BA,$64,$68,$2D, $B9,$BD,$4B,$44, $BA,$05,$C2,$8B   ; SUB  89
  BYTE $47,$3D,$48,$9E, $47,$7A,$BE,$2A, $C6,$75,$D6,$30   ; SUB  90
  BYTE $C3,$6F,$B9,$44, $3F,$E0,$4D,$41, $C3,$71,$79,$DF   ; SUB  91
  BYTE $37,$7F,$F0,$49, $B6,$AF,$B7,$FB, $37,$AB,$E6,$23   ; SUB  92
  BYTE $B5,$32,$57,$91, $36,$8F,$10,$B3, $B6,$A5,$5B,$A5   ; SUB  93
  BYTE $BC,$6C,$3E,$C8, $BA,$98,$CF,$BD, $BC,$59,$24,$D0   ; SUB  94
  BYTE $C2,$47,$39,$47, $C0,$F6,$FA,$D6, $C2,$28,$59,$EC   ; SUB  95
  BYTE $3F,$80,$DF,$A4, $CB,$51,$BD,$EA, $4B,$51,$BD,$EB   ; SUB  96
  BYTE $BD,$8C,$6C,$6A, $BA,$06,$A0,$B2, $BD,$8B,$5F,$29   ; SUB  97
  BYTE $CC,$D2,$2A,$C2, $4C,$A9,$9D,$2F, $CD,$3D,$E3,$F8   ; SUB  98
  BYTE $37,$B5,$ED,$79, $45,$62,$3F,$8A, $C5,$62,$3F,$8A   ; SUB  99
  BYTE $3B,$31,$78,$F2, $BA,$89,$D3,$F2, $3B,$76,$62,$EB   ; SUB 100
  BYTE $4B,$61,$F1,$78, $4C,$CA,$D3,$07, $CC,$AE,$94,$D8   ; SUB 101
  BYTE $B5,$78,$11,$59, $B6,$6F,$A4,$2E, $36,$31,$9F,$D8   ; SUB 102
  BYTE $30,$99,$68,$BE, $35,$13,$7C,$69, $B5,$13,$2F,$B5   ; SUB 103
  BYTE $C6,$B3,$CA,$36, $C6,$47,$EE,$F1, $C6,$1F,$A5,$7B   ; SUB 104
  BYTE $3D,$28,$AA,$43, $BE,$36,$D5,$2C, $3E,$60,$FF,$BD   ; SUB 105
  BYTE $4B,$79,$BB,$AE, $CB,$63,$F1,$54, $4B,$EE,$D6,$81   ; SUB 106
  BYTE $48,$0E,$05,$7A, $49,$D6,$B6,$57, $C9,$C4,$F5,$A8   ; SUB 107
  BYTE $B5,$71,$C6,$2D, $B5,$C3,$DF,$FB, $35,$15,$F9,$C9   ; SUB 108
  BYTE $C2,$A9,$7D,$89, $C2,$FE,$80,$36, $42,$2A,$05,$5A   ; SUB 109
  BYTE $49,$F2,$5A,$7B, $C9,$11,$22,$CF, $4A,$1D,$75,$F1   ; SUB 110
  BYTE $CC,$35,$91,$15, $CC,$52,$3E,$EA, $4A,$E5,$6E,$A8   ; SUB 111
  BYTE $C0,$FD,$8E,$28, $C0,$02,$F6,$E5, $C0,$BC,$12,$B6   ; SUB 112
  BYTE $3B,$36,$FD,$8D, $BB,$21,$BC,$FE, $3B,$AC,$5D,$46   ; SUB 113
  BYTE $AD,$4B,$D2,$A4, $38,$EF,$BC,$C3, $B8,$EF,$BC,$C5   ; SUB 114
  BYTE $B3,$D7,$06,$1B, $33,$3C,$C9,$8F, $B4,$1A,$B5,$71   ; SUB 115
  BYTE $3B,$AE,$C5,$34, $B8,$33,$4E,$ED, $3B,$B0,$2B,$D2   ; SUB 116
  BYTE $42,$86,$80,$BF, $C2,$A4,$E4,$1F, $43,$15,$B2,$6F   ; SUB 117
  BYTE $44,$3C,$44,$8B, $C3,$20,$87,$AE, $44,$64,$66,$76   ; SUB 118
  BYTE $C6,$5D,$14,$8D, $C6,$05,$AC,$55, $C5,$AE,$D0,$70   ; SUB 119
  BYTE $C6,$F4,$DB,$4F, $46,$F7,$50,$1E, $C7,$76,$15,$B6   ; SUB 120
  BYTE $C3,$85,$97,$15, $44,$E1,$30,$80, $C5,$01,$4B,$23   ; SUB 121
  BYTE $B4,$9B,$75,$EF, $34,$95,$2C,$E6, $B5,$18,$51,$6A   ; SUB 122
  BYTE $45,$86,$25,$77, $C5,$14,$98,$87, $45,$D0,$71,$BA   ; SUB 123
  BYTE $3E,$5A,$0F,$D8, $BD,$9C,$06,$AE, $3E,$94,$09,$98   ; SUB 124
  BYTE $46,$6B,$D7,$28, $46,$7D,$5E,$D8, $C4,$8C,$3D,$80   ; SUB 125
  BYTE $CD,$0C,$E6,$5B, $4D,$43,$88,$44, $CD,$A8,$37,$50   ; SUB 126
  BYTE $C5,$F2,$9B,$2D, $47,$45,$E7,$35, $C7,$64,$3A,$9B   ; SUB 127
  BYTE $39,$9A,$8D,$2C, $39,$C5,$E2,$7A, $B8,$AD,$55,$38   ; SUB 128
  BYTE $BF,$A4,$8A,$9A, $40,$13,$21,$22, $C0,$65,$66,$6F   ; SUB 129
  BYTE $B4,$7C,$55,$12, $B5,$77,$D8,$6A, $35,$38,$C3,$26   ; SUB 130
  BYTE $4D,$12,$B0,$E9, $4D,$29,$B6,$59, $CB,$B8,$2B,$80   ; SUB 131
  BYTE $44,$7D,$14,$72, $44,$04,$A1,$B8, $43,$F0,$E5,$74   ; SUB 132
  BYTE $38,$F2,$4D,$69, $AB,$19,$BC,$58, $38,$F2,$4D,$69   ; SUB 133
  BYTE $BE,$90,$22,$AF, $3D,$FF,$65,$73, $BE,$CF,$FC,$0C   ; SUB 134
  BYTE $3F,$75,$BB,$2F, $3F,$95,$9C,$D2, $BE,$55,$F9,$D4   ; SUB 135
  BYTE $3D,$80,$9C,$92, $3F,$0F,$2A,$6C, $BE,$FE,$2D,$B4   ; SUB 136
  BYTE $B5,$FD,$AA,$1F, $B9,$D8,$DE,$1F, $39,$D7,$E0,$75   ; SUB 137
  BYTE $38,$83,$4B,$CD, $B9,$73,$FF,$60, $39,$9A,$D2,$A3   ; SUB 138
  BYTE $2B,$BA,$40,$96, $B8,$09,$A0,$9F, $38,$09,$A0,$9F   ; SUB 139
  BYTE $B9,$3A,$1D,$6F, $B9,$D3,$9F,$C0, $39,$6D,$22,$11   ; SUB 140
  BYTE $C0,$7D,$C3,$FA, $C0,$22,$1D,$A5, $BF,$B7,$4C,$AA   ; SUB 141
  BYTE $BC,$76,$3E,$DC, $BF,$C4,$C8,$59, $3F,$C2,$DB,$DB   ; SUB 142
  BYTE $CD,$45,$62,$5D, $4D,$6C,$42,$35, $CD,$D8,$D2,$49   ; SUB 143
  BYTE $37,$B9,$D8,$2F, $B7,$B2,$A6,$C9, $38,$36,$3F,$7C   ; SUB 144
  BYTE $C2,$67,$C2,$2A, $43,$FE,$3C,$BF, $C4,$0D,$9A,$82   ; SUB 145
  BYTE $C2,$62,$92,$C0, $43,$7B,$1F,$F3, $C3,$99,$E2,$52   ; SUB 146
  BYTE $C6,$75,$5E,$13, $46,$6B,$A0,$A5, $C6,$F0,$7F,$5C   ; SUB 147
  BYTE $C2,$D6,$25,$A4, $4C,$82,$51,$20, $CC,$82,$51,$2D   ; SUB 148
  BYTE $40,$84,$75,$DC, $40,$94,$0A,$88, $BE,$F9,$4A,$C0   ; SUB 149
  BYTE $C1,$AE,$BB,$99, $BF,$E3,$8C,$5B, $C1,$A0,$82,$D3   ; SUB 150
  BYTE $38,$FF,$57,$FA, $38,$AD,$2C,$F9, $38,$24,$56,$02   ; SUB 151
  BYTE $BB,$FE,$85,$39, $BC,$29,$C8,$F6, $3B,$2A,$19,$66   ; SUB 152
  BYTE $3B,$7D,$5B,$55, $B7,$42,$CB,$FE, $3B,$7E,$1E,$21   ; SUB 153
  BYTE $33,$BF,$D4,$6B, $B3,$C4,$BF,$4B, $34,$42,$49,$DB   ; SUB 154
  BYTE $C4,$88,$4E,$35, $C3,$52,$50,$CC, $C4,$5C,$08,$37   ; SUB 155
  BYTE $C1,$C9,$35,$08, $42,$99,$08,$03, $C2,$CB,$55,$45   ; SUB 156
  BYTE $39,$1F,$95,$42, $38,$C1,$A7,$CC, $38,$7B,$05,$70   ; SUB 157
  BYTE $B2,$0B,$45,$91, $B1,$85,$8B,$C8, $B1,$90,$FF,$5A   ; SUB 158
  BYTE $3B,$43,$3F,$5E, $BC,$BE,$65,$6C, $3C,$D6,$CD,$58   ; SUB 159
  BYTE $B6,$5E,$24,$AA, $B6,$86,$1A,$5D, $35,$38,$40,$40   ; SUB 160
  BYTE $45,$9F,$B0,$E2, $44,$78,$F9,$95, $45,$80,$91,$AF   ; SUB 161
  BYTE $C2,$A4,$01,$56, $C3,$9D,$58,$63, $43,$68,$B0,$1B   ; SUB 162
  BYTE $BB,$9C,$84,$3B, $3B,$D5,$37,$96, $BC,$38,$DD,$E8   ; SUB 163
  BYTE $35,$D1,$98,$BC, $B7,$30,$F7,$74, $37,$4B,$2A,$8C   ; SUB 164
  BYTE $34,$5D,$4E,$DE, $B3,$14,$49,$84, $34,$81,$30,$A0   ; SUB 165
  BYTE $32,$4F,$73,$20, $32,$69,$78,$1A, $B0,$D0,$27,$D0   ; SUB 166
  BYTE $36,$29,$52,$2C, $36,$78,$3F,$F4, $B5,$9D,$DB,$90   ; SUB 167
  BYTE $C1,$3C,$4D,$CA, $41,$F0,$35,$D5, $C2,$27,$2E,$5D   ; SUB 168
  BYTE $BD,$7E,$69,$44, $BE,$54,$44,$B6, $3E,$14,$AA,$65   ; SUB 169
  BYTE $C1,$6D,$45,$C1, $41,$96,$E7,$9F, $C2,$06,$C5,$40   ; SUB 170
  BYTE $CA,$AF,$1E,$04, $4A,$9D,$AE,$38, $CB,$26,$66,$1E   ; SUB 171
  BYTE $CB,$E6,$F9,$27, $40,$6B,$7B,$24, $CB,$E6,$F9,$29   ; SUB 172
  BYTE $47,$84,$00,$F4, $47,$05,$9D,$8C, $47,$02,$64,$5C   ; SUB 173
  BYTE $B5,$5A,$6F,$65, $31,$C4,$C4,$C4, $B5,$5B,$F8,$EF   ; SUB 174
  BYTE $37,$87,$E9,$49, $2C,$06,$E4,$57, $37,$87,$E9,$48   ; SUB 175
  BYTE $C3,$4C,$E4,$17, $49,$EC,$A8,$FA, $C9,$EC,$AF,$61   ; SUB 176
  BYTE $4D,$66,$58,$DB, $CB,$06,$F9,$A7, $4D,$6E,$C8,$75   ; SUB 177
  BYTE $4A,$1E,$BA,$8F, $4A,$2B,$77,$67, $C8,$4B,$CD,$80   ; SUB 178
  BYTE $B5,$7E,$79,$95, $A7,$92,$82,$E2, $B5,$7E,$79,$95   ; SUB 179
  BYTE $CB,$D1,$97,$18, $CC,$1B,$6C,$ED, $4B,$4A,$85,$84   ; SUB 180
  BYTE $BE,$DF,$43,$23, $3E,$BB,$55,$5A, $BF,$4D,$4C,$3E   ; SUB 181
  BYTE $B9,$16,$5C,$D6, $C8,$5D,$AC,$B7, $48,$5D,$AC,$B7   ; SUB 182
  BYTE $38,$95,$F4,$99, $3B,$62,$FC,$02, $BB,$5E,$4C,$5D   ; SUB 183
  BYTE $B2,$6D,$3A,$E7, $BC,$B8,$E4,$8E, $3C,$B8,$E4,$87   ; SUB 184
  BYTE $CB,$17,$0A,$08, $CC,$00,$B8,$41, $4B,$B5,$EB,$7E   ; SUB 185
  BYTE $47,$35,$EE,$DA, $47,$C2,$2B,$3B, $C7,$4E,$67,$9C   ; SUB 186
  BYTE $4A,$48,$20,$B8, $C4,$B7,$0D,$6E, $4A,$48,$37,$9A   ; SUB 187
  BYTE $C6,$62,$97,$28, $C5,$D7,$37,$89, $C5,$ED,$F6,$C7   ; SUB 188
  BYTE $35,$2D,$1B,$72, $35,$27,$06,$84, $32,$C2,$9D,$C0   ; SUB 189
  BYTE $37,$7C,$DF,$46, $36,$92,$F7,$99, $37,$33,$63,$7A   ; SUB 190
  BYTE $C4,$0F,$1B,$39, $44,$1F,$0B,$24, $C4,$97,$13,$2E   ; SUB 191
  BYTE $32,$AF,$DA,$04, $32,$E8,$C3,$10, $B1,$E3,$A4,$30   ; SUB 192
  BYTE $C1,$DC,$D5,$40, $41,$DE,$49,$6E, $C2,$5D,$8F,$57   ; SUB 193
  BYTE $C5,$52,$2F,$EA, $45,$4B,$64,$F8, $C5,$CE,$CA,$71   ; SUB 194
  BYTE $48,$39,$4C,$86, $46,$A5,$7F,$6F, $48,$24,$9C,$98   ; SUB 195
  BYTE $BB,$3F,$24,$74, $3B,$B4,$C1,$81, $BC,$0A,$29,$DE   ; SUB 196
  BYTE $B9,$F9,$F5,$C4, $3A,$42,$6D,$47, $BA,$9F,$B4,$14   ; SUB 197
  BYTE $4D,$0E,$7B,$FB, $4D,$69,$6C,$BB, $CC,$B5,$E1,$80   ; SUB 198
  BYTE $43,$4C,$08,$C8, $43,$34,$31,$BA, $41,$BE,$B8,$70   ; SUB 199
  BYTE $BD,$55,$C0,$BB, $BB,$EB,$43,$2C, $BD,$38,$58,$56   ; SUB 200

N_TEST_SUB_RAND        EQU 200

M_TEST_MUL_RAND_VECTORS:

  BYTE $34,$8D,$ED,$61, $AD,$9F,$8C,$A8, $A2,$B0,$E8,$D4   ; MUL   1
  BYTE $D0,$D9,$B7,$9C, $3E,$75,$19,$3C, $CF,$D0,$72,$2E   ; MUL   2
  BYTE $44,$C1,$F6,$EF, $46,$DB,$65,$33, $4C,$26,$3A,$EC   ; MUL   3
  BYTE $B4,$AD,$8A,$E3, $B0,$56,$00,$CA, $25,$91,$12,$A3   ; MUL   4
  BYTE $BC,$90,$D2,$A7, $34,$C4,$FA,$37, $B1,$DE,$DD,$A9   ; MUL   5
  BYTE $4B,$0E,$BB,$C5, $BE,$D3,$52,$75, $CA,$6B,$A5,$79   ; MUL   6
  BYTE $4F,$0B,$07,$E6, $2D,$16,$39,$BA, $3C,$A3,$2B,$F5   ; MUL   7
  BYTE $C0,$26,$F2,$A4, $41,$7A,$7B,$B4, $C2,$23,$59,$A0   ; MUL   8
  BYTE $C9,$68,$2A,$E0, $44,$75,$9C,$97, $CE,$5E,$BF,$0B   ; MUL   9
  BYTE $C6,$87,$FC,$9C, $44,$F0,$60,$BA, $CB,$FF,$60,$68   ; MUL  10
  BYTE $3C,$78,$FB,$B2, $4D,$48,$1D,$AB, $4A,$42,$A1,$7E   ; MUL  11
  BYTE $AF,$1F,$3E,$05, $36,$8F,$31,$00, $A6,$32,$24,$3F   ; MUL  12
  BYTE $50,$BE,$17,$8F, $BE,$EB,$67,$2F, $D0,$2E,$CC,$3F   ; MUL  13
  BYTE $32,$1F,$AA,$EC, $CD,$D1,$0C,$B9, $C0,$82,$62,$7A   ; MUL  14
  BYTE $3D,$C7,$D8,$DA, $CD,$91,$3C,$8E, $CB,$E2,$C2,$32   ; MUL  15
  BYTE $BD,$DB,$52,$0F, $2C,$EC,$DC,$2C, $AB,$4A,$EC,$46   ; MUL  16
  BYTE $53,$36,$00,$E4, $45,$DE,$97,$12, $59,$9E,$40,$2D   ; MUL  17
  BYTE $2C,$81,$AF,$47, $38,$59,$DC,$25, $25,$5C,$BA,$31   ; MUL  18
  BYTE $C5,$C3,$01,$12, $BB,$2E,$FA,$DA, $41,$85,$49,$CF   ; MUL  19
  BYTE $BF,$9E,$B3,$FF, $B9,$B9,$9E,$9D, $39,$E6,$24,$CF   ; MUL  20
  BYTE $2D,$54,$2C,$CF, $BE,$BC,$AA,$BA, $AC,$9C,$5E,$68   ; MUL  21
  BYTE $47,$2A,$6F,$6A, $3A,$A1,$25,$23, $42,$56,$91,$96   ; MUL  22
  BYTE $56,$20,$47,$D1, $BF,$FF,$5E,$B4, $D6,$9F,$E2,$D4   ; MUL  23
  BYTE $D7,$2F,$FF,$33, $D2,$19,$EB,$B0, $69,$D3,$A3,$1B   ; MUL  24
  BYTE $31,$A8,$6B,$9D, $52,$71,$FA,$91, $44,$9F,$32,$27   ; MUL  25
  BYTE $46,$F5,$A1,$70, $C3,$9B,$7A,$3D, $CB,$15,$2E,$08   ; MUL  26
  BYTE $33,$3A,$99,$2B, $3C,$2F,$7D,$DD, $2F,$FF,$D4,$E5   ; MUL  27
  BYTE $41,$77,$33,$24, $2F,$4C,$21,$20, $31,$45,$1C,$BD   ; MUL  28
  BYTE $B2,$6E,$83,$58, $AE,$C5,$9C,$81, $21,$B8,$1C,$E3   ; MUL  29
  BYTE $38,$85,$F7,$2D, $2A,$72,$2C,$D2, $23,$7D,$76,$3A   ; MUL  30
  BYTE $56,$2B,$16,$F4, $C6,$BF,$D0,$AE, $DD,$80,$31,$97   ; MUL  31
  BYTE $AB,$EC,$0A,$55, $C8,$E8,$CB,$AC, $35,$56,$A5,$28   ; MUL  32
  BYTE $C0,$06,$3C,$08, $36,$DC,$C9,$3C, $B7,$67,$8A,$37   ; MUL  33
  BYTE $50,$E0,$EE,$37, $2F,$A8,$92,$C0, $41,$14,$1D,$45   ; MUL  34
  BYTE $C5,$6F,$3A,$0F, $3D,$C2,$C1,$87, $C3,$B5,$FE,$D8   ; MUL  35
  BYTE $B9,$F4,$19,$1C, $4A,$B5,$D7,$2A, $C5,$2D,$62,$EA   ; MUL  36
  BYTE $47,$4E,$73,$59, $32,$63,$89,$28, $3A,$37,$7E,$E4   ; MUL  37
  BYTE $43,$61,$E0,$7E, $B1,$74,$09,$F9, $B5,$57,$52,$C5   ; MUL  38
  BYTE $D4,$8B,$76,$E6, $CB,$15,$DD,$22, $60,$23,$49,$58   ; MUL  39
  BYTE $4B,$E9,$B8,$AA, $BB,$8C,$96,$94, $C8,$00,$5A,$76   ; MUL  40
  BYTE $CC,$24,$5B,$F4, $44,$80,$FE,$6D, $D1,$25,$A2,$A6   ; MUL  41
  BYTE $2E,$08,$04,$58, $BF,$B3,$27,$90, $AE,$3E,$60,$1D   ; MUL  42
  BYTE $41,$29,$68,$95, $C5,$5C,$EA,$63, $C7,$12,$30,$FB   ; MUL  43
  BYTE $4F,$CD,$F8,$B2, $30,$BF,$0E,$2F, $41,$19,$B7,$F6   ; MUL  44
  BYTE $CB,$CE,$A8,$86, $B4,$10,$CB,$47, $40,$69,$C5,$C9   ; MUL  45
  BYTE $A8,$B4,$11,$53, $CD,$92,$92,$4F, $36,$CE,$31,$96   ; MUL  46
  BYTE $CD,$B2,$EA,$5A, $D7,$6C,$E1,$5D, $65,$A5,$8D,$8C   ; MUL  47
  BYTE $51,$A9,$66,$26, $D2,$E4,$12,$1A, $E5,$16,$EA,$F4   ; MUL  48
  BYTE $AA,$B4,$68,$96, $A9,$C8,$E8,$9A, $15,$0D,$95,$A0   ; MUL  49
  BYTE $3A,$4A,$38,$D8, $C0,$74,$23,$FB, $BB,$40,$DA,$9A   ; MUL  50
  BYTE $31,$3D,$8A,$A7, $B6,$9D,$01,$46, $A8,$68,$7D,$F4   ; MUL  51
  BYTE $31,$6F,$8E,$19, $BA,$B3,$04,$BD, $AC,$A7,$84,$CB   ; MUL  52
  BYTE $39,$E3,$B8,$7D, $D3,$B8,$A1,$5D, $CE,$24,$3C,$24   ; MUL  53
  BYTE $D6,$46,$9C,$9C, $3D,$27,$62,$FE, $D4,$01,$DC,$F7   ; MUL  54
  BYTE $B0,$A5,$11,$0B, $D0,$49,$C5,$C5, $41,$82,$19,$E7   ; MUL  55
  BYTE $AB,$14,$BE,$62, $B5,$1D,$85,$9C, $20,$B7,$0C,$C7   ; MUL  56
  BYTE $2B,$DC,$91,$5E, $C1,$0F,$0D,$88, $AD,$76,$81,$B8   ; MUL  57
  BYTE $2D,$93,$7A,$79, $D4,$2B,$16,$84, $C2,$45,$1F,$8F   ; MUL  58
  BYTE $C8,$F7,$40,$19, $B5,$75,$93,$44, $3E,$ED,$2E,$93   ; MUL  59
  BYTE $C1,$D1,$E5,$97, $C7,$88,$00,$D5, $49,$DF,$05,$4E   ; MUL  60
  BYTE $55,$9D,$61,$EA, $3E,$30,$0D,$B2, $54,$58,$77,$79   ; MUL  61
  BYTE $BA,$B0,$F2,$53, $29,$17,$D9,$11, $A4,$51,$E9,$F0   ; MUL  62
  BYTE $2F,$B5,$47,$4E, $CB,$1D,$0B,$4E, $BB,$5E,$69,$78   ; MUL  63
  BYTE $CE,$05,$5D,$66, $D0,$77,$2C,$81, $5F,$00,$C4,$4D   ; MUL  64
  BYTE $C4,$26,$14,$17, $CB,$81,$E9,$09, $50,$28,$8E,$9B   ; MUL  65
  BYTE $54,$08,$5D,$E3, $32,$29,$48,$F3, $46,$B4,$59,$AD   ; MUL  66
  BYTE $B3,$40,$08,$C2, $2B,$8E,$25,$7B, $9F,$55,$41,$F2   ; MUL  67
  BYTE $48,$3C,$5E,$19, $55,$9F,$0A,$BE, $5E,$6A,$0C,$B2   ; MUL  68
  BYTE $3B,$09,$79,$F1, $2B,$30,$FA,$21, $26,$BE,$14,$51   ; MUL  69
  BYTE $54,$96,$54,$81, $C3,$96,$EE,$5E, $D8,$B1,$42,$FB   ; MUL  70
  BYTE $39,$A3,$BF,$75, $B4,$A1,$B4,$AE, $AE,$CE,$DD,$F5   ; MUL  71
  BYTE $32,$6F,$AB,$5C, $CD,$39,$DB,$08, $C0,$2D,$FF,$E5   ; MUL  72
  BYTE $2E,$CC,$55,$EE, $33,$A2,$2E,$0D, $23,$01,$73,$22   ; MUL  73
  BYTE $D7,$24,$62,$37, $A8,$93,$A8,$6B, $40,$3D,$A1,$15   ; MUL  74
  BYTE $4E,$B5,$1C,$E6, $CD,$7F,$9B,$3C, $DC,$B4,$D5,$9C   ; MUL  75
  BYTE $44,$B1,$69,$59, $AC,$6F,$6B,$D6, $B1,$A5,$EC,$15   ; MUL  76
  BYTE $CE,$48,$78,$25, $29,$12,$08,$2D, $B7,$E4,$B5,$D8   ; MUL  77
  BYTE $D0,$C2,$B2,$06, $CF,$BC,$E3,$ED, $61,$0F,$A8,$15   ; MUL  78
  BYTE $AD,$9E,$EB,$A5, $4A,$BF,$7A,$F1, $B8,$ED,$BC,$44   ; MUL  79
  BYTE $AE,$9A,$C1,$44, $AC,$0F,$58,$0D, $1B,$2D,$4E,$5F   ; MUL  80
  BYTE $C7,$A4,$2B,$1E, $47,$CD,$9E,$0D, $D0,$03,$DB,$E2   ; MUL  81
  BYTE $37,$A6,$58,$19, $B1,$46,$81,$A1, $A9,$80,$FC,$5E   ; MUL  82
  BYTE $43,$1A,$37,$12, $B3,$9E,$08,$A7, $B7,$3E,$66,$67   ; MUL  83
  BYTE $C9,$D0,$B7,$86, $D1,$27,$E9,$17, $5B,$88,$E5,$C2   ; MUL  84
  BYTE $49,$9F,$B9,$7C, $B8,$20,$87,$4C, $C2,$48,$50,$AF   ; MUL  85
  BYTE $43,$AD,$C1,$CA, $4C,$C3,$3E,$B2, $51,$04,$85,$2B   ; MUL  86
  BYTE $56,$D2,$58,$59, $CF,$90,$6F,$D2, $E6,$ED,$5B,$26   ; MUL  87
  BYTE $B6,$46,$80,$D6, $30,$C9,$EA,$A9, $A7,$9C,$91,$1D   ; MUL  88
  BYTE $44,$1C,$B2,$B8, $32,$87,$6B,$C8, $37,$25,$C8,$70   ; MUL  89
  BYTE $C7,$F3,$53,$66, $B4,$25,$60,$3A, $3C,$9D,$30,$37   ; MUL  90
  BYTE $31,$93,$6D,$9A, $3D,$6B,$84,$18, $2F,$87,$A1,$AF   ; MUL  91
  BYTE $4C,$4E,$B4,$C8, $4D,$BD,$17,$FB, $5A,$98,$AE,$D5   ; MUL  92
  BYTE $54,$7C,$17,$EF, $2D,$1C,$03,$07, $42,$19,$A1,$91   ; MUL  93
  BYTE $A9,$68,$40,$D9, $BD,$B8,$BD,$E8, $27,$A7,$9A,$E6   ; MUL  94
  BYTE $49,$02,$AA,$C0, $AB,$16,$D6,$82, $B4,$99,$FB,$13   ; MUL  95
  BYTE $45,$30,$2E,$78, $35,$08,$A1,$FD, $3A,$BC,$10,$56   ; MUL  96
  BYTE $33,$AA,$1F,$E1, $49,$BA,$8A,$3E, $3D,$F7,$EE,$10   ; MUL  97
  BYTE $AC,$76,$F9,$24, $2A,$FF,$87,$E0, $97,$F6,$85,$40   ; MUL  98
  BYTE $D1,$D7,$75,$1A, $4E,$9D,$FB,$23, $E1,$04,$F6,$2E   ; MUL  99
  BYTE $2E,$55,$FC,$43, $52,$2B,$50,$B7, $41,$0F,$32,$F9   ; MUL 100
  BYTE $C9,$C6,$AC,$C1, $AF,$F1,$8F,$DD, $3A,$3B,$78,$48   ; MUL 101
  BYTE $4D,$88,$1F,$1F, $D0,$96,$34,$3A, $DE,$9F,$BC,$03   ; MUL 102
  BYTE $4D,$F0,$33,$ED, $B8,$B0,$5C,$84, $C7,$25,$7A,$81   ; MUL 103
  BYTE $B5,$B2,$FC,$13, $B3,$BC,$73,$E3, $2A,$03,$C2,$24   ; MUL 104
  BYTE $BB,$A8,$10,$5B, $4E,$67,$CA,$3D, $CA,$98,$2B,$87   ; MUL 105
  BYTE $BD,$99,$65,$96, $B9,$79,$C6,$8A, $37,$95,$AA,$C6   ; MUL 106
  BYTE $CB,$7D,$8E,$53, $AF,$D7,$B9,$5C, $3B,$D5,$AA,$1F   ; MUL 107
  BYTE $51,$51,$58,$99, $D2,$C5,$A3,$0F, $E4,$A1,$9E,$85   ; MUL 108
  BYTE $C5,$30,$3E,$C0, $51,$4A,$E8,$68, $D7,$0B,$B1,$84   ; MUL 109
  BYTE $3E,$95,$91,$53, $3C,$71,$11,$2D, $3B,$8C,$D7,$D8   ; MUL 110
  BYTE $C1,$34,$8B,$F3, $D6,$57,$36,$8F, $58,$17,$C8,$03   ; MUL 111
  BYTE $D0,$53,$84,$10, $CF,$AB,$9A,$8D, $60,$8D,$C8,$E9   ; MUL 112
  BYTE $C5,$D8,$7C,$55, $B8,$0F,$BD,$54, $3E,$73,$1B,$1D   ; MUL 113
  BYTE $28,$5B,$4C,$D8, $D7,$72,$7E,$97, $C0,$4F,$BB,$15   ; MUL 114
  BYTE $36,$3C,$2A,$B1, $CD,$91,$15,$76, $C4,$55,$47,$E9   ; MUL 115
  BYTE $53,$8F,$CB,$F8, $C6,$31,$49,$57, $DA,$47,$2A,$71   ; MUL 116
  BYTE $38,$0F,$66,$0C, $B3,$52,$BF,$03, $AB,$EC,$19,$69   ; MUL 117
  BYTE $4A,$79,$D5,$24, $3E,$73,$EF,$D5, $49,$6E,$0F,$5F   ; MUL 118
  BYTE $53,$77,$F1,$FE, $AE,$BD,$25,$A7, $C2,$B7,$32,$20   ; MUL 119
  BYTE $CB,$17,$54,$4D, $38,$38,$40,$25, $C3,$D9,$D5,$05   ; MUL 120
  BYTE $B4,$6B,$BB,$AB, $CB,$F0,$4E,$6F, $40,$DD,$48,$2A   ; MUL 121
  BYTE $4A,$7A,$9D,$51, $2C,$0D,$66,$A1, $37,$0A,$6D,$1E   ; MUL 122
  BYTE $AD,$D6,$F0,$49, $2D,$FB,$40,$E0, $9C,$52,$F4,$10   ; MUL 123
  BYTE $32,$7F,$A1,$13, $3C,$58,$40,$0A, $2F,$57,$EF,$DA   ; MUL 124
  BYTE $B2,$73,$43,$6A, $CE,$E1,$38,$B8, $41,$D6,$04,$26   ; MUL 125
  BYTE $BF,$BC,$92,$ED, $AA,$76,$CF,$7A, $2A,$B5,$CE,$04   ; MUL 126
  BYTE $4B,$3B,$A5,$C9, $33,$E3,$6F,$25, $3F,$A6,$B5,$79   ; MUL 127
  BYTE $B6,$AE,$93,$0C, $C1,$E5,$36,$00, $39,$1C,$4E,$5D   ; MUL 128
  BYTE $2D,$9C,$7D,$15, $C8,$95,$96,$C9, $B6,$B6,$E1,$F3   ; MUL 129
  BYTE $AF,$BE,$1B,$10, $3B,$7F,$7D,$9E, $AB,$BD,$BA,$3D   ; MUL 130
  BYTE $49,$96,$CF,$FC, $B4,$AB,$C1,$0E, $BE,$CA,$5D,$51   ; MUL 131
  BYTE $CD,$74,$9C,$71, $D1,$B8,$83,$98, $5F,$B0,$4E,$2F   ; MUL 132
  BYTE $32,$E0,$AF,$42, $2F,$FC,$EB,$76, $23,$5D,$FB,$2D   ; MUL 133
  BYTE $B1,$1A,$46,$AA, $CD,$05,$69,$44, $3E,$A0,$CC,$4D   ; MUL 134
  BYTE $CB,$EE,$67,$52, $4D,$79,$55,$2A, $D9,$E8,$31,$CE   ; MUL 135
  BYTE $36,$64,$14,$FD, $2B,$A9,$41,$D4, $22,$96,$CC,$81   ; MUL 136
  BYTE $4E,$81,$02,$4A, $3D,$01,$52,$0B, $4C,$02,$56,$FF   ; MUL 137
  BYTE $CE,$65,$A4,$38, $B8,$73,$0F,$85, $47,$5A,$08,$CD   ; MUL 138
  BYTE $53,$0B,$59,$BA, $49,$4E,$88,$71, $5C,$E0,$D8,$F2   ; MUL 139
  BYTE $2C,$32,$F3,$BD, $36,$B8,$71,$1B, $23,$80,$EE,$40   ; MUL 140
  BYTE $D3,$D2,$07,$A4, $37,$BC,$55,$DF, $CC,$1A,$84,$10   ; MUL 141
  BYTE $54,$05,$43,$C4, $37,$D8,$00,$68, $4C,$60,$E2,$C7   ; MUL 142
  BYTE $B3,$02,$D2,$F8, $C3,$B3,$BA,$43, $37,$37,$B1,$66   ; MUL 143
  BYTE $44,$7E,$B3,$D0, $28,$4E,$AE,$E7, $2D,$4D,$A2,$B5   ; MUL 144
  BYTE $CE,$38,$4A,$12, $D5,$5A,$7C,$21, $64,$1D,$48,$6F   ; MUL 145
  BYTE $CB,$4A,$B8,$65, $53,$DA,$0B,$08, $DF,$AC,$A9,$C2   ; MUL 146
  BYTE $D0,$E9,$D4,$F8, $B3,$90,$F6,$10, $45,$04,$68,$8D   ; MUL 147
  BYTE $CB,$52,$CD,$EA, $D6,$8C,$76,$2B, $62,$67,$53,$D5   ; MUL 148
  BYTE $35,$7A,$B2,$2C, $B3,$45,$FE,$42, $A9,$41,$E4,$19   ; MUL 149
  BYTE $4E,$29,$BE,$30, $C3,$2A,$09,$6E, $D1,$E1,$7D,$19   ; MUL 150
  BYTE $54,$D6,$E3,$55, $29,$8A,$0E,$7B, $3E,$E7,$C5,$67   ; MUL 151
  BYTE $D1,$20,$49,$50, $B7,$92,$54,$34, $49,$37,$3D,$10   ; MUL 152
  BYTE $D5,$3D,$A0,$D1, $53,$FF,$26,$72, $E9,$BC,$FF,$AA   ; MUL 153
  BYTE $CE,$9F,$6D,$09, $50,$33,$3F,$1C, $DF,$5F,$41,$15   ; MUL 154
  BYTE $49,$18,$7F,$21, $C0,$15,$FC,$87, $C9,$B2,$B0,$D8   ; MUL 155
  BYTE $C1,$F2,$C3,$50, $28,$6D,$87,$91, $AA,$E1,$3F,$60   ; MUL 156
  BYTE $52,$24,$E6,$B2, $AF,$6E,$13,$8D, $C2,$19,$5B,$11   ; MUL 157
  BYTE $4A,$42,$DB,$A4, $42,$65,$82,$82, $4D,$2E,$B1,$D0   ; MUL 158
  BYTE $AD,$C7,$7C,$17, $C3,$F6,$8E,$D7, $32,$40,$20,$8C   ; MUL 159
  BYTE $D0,$03,$8D,$71, $CA,$42,$DA,$BB, $5A,$C8,$43,$2C   ; MUL 160
  BYTE $D1,$3E,$75,$A3, $D7,$0C,$D8,$6E, $68,$D1,$92,$B4   ; MUL 161
  BYTE $BE,$A0,$76,$B3, $53,$86,$E7,$3D, $D2,$A9,$1E,$26   ; MUL 162
  BYTE $28,$DE,$19,$6C, $CD,$19,$5D,$5E, $B6,$85,$0E,$32   ; MUL 163
  BYTE $51,$74,$99,$EB, $CE,$83,$13,$42, $E0,$7A,$7A,$53   ; MUL 164
  BYTE $37,$2F,$DC,$F5, $A9,$CF,$D9,$7D, $A1,$8E,$C9,$12   ; MUL 165
  BYTE $AF,$AC,$F0,$11, $A9,$3E,$35,$A7, $19,$80,$7E,$6B   ; MUL 166
  BYTE $3C,$CF,$45,$57, $BC,$91,$95,$59, $B9,$EB,$BE,$63   ; MUL 167
  BYTE $B7,$65,$31,$AC, $44,$4A,$41,$4E, $BC,$35,$13,$A9   ; MUL 168
  BYTE $4B,$46,$E9,$69, $4E,$09,$71,$74, $59,$D5,$96,$21   ; MUL 169
  BYTE $51,$BB,$1B,$F5, $42,$29,$80,$DE, $54,$77,$C7,$4A   ; MUL 170
  BYTE $B8,$7F,$0E,$98, $B3,$2A,$60,$55, $2C,$29,$BF,$AB   ; MUL 171
  BYTE $33,$2B,$51,$15, $47,$F2,$16,$8F, $3B,$A2,$01,$BF   ; MUL 172
  BYTE $54,$8C,$CA,$94, $CE,$80,$16,$05, $E3,$8C,$E2,$CC   ; MUL 173
  BYTE $CE,$40,$66,$47, $CD,$12,$07,$D7, $5B,$DB,$80,$72   ; MUL 174
  BYTE $C5,$56,$75,$82, $35,$B4,$3D,$D6, $BB,$96,$FE,$6D   ; MUL 175
  BYTE $47,$E0,$EB,$29, $CD,$7A,$68,$AE, $D5,$DC,$01,$9E   ; MUL 176
  BYTE $B5,$92,$1F,$AF, $55,$6E,$1C,$F5, $CB,$87,$E9,$FC   ; MUL 177
  BYTE $C8,$2A,$3B,$60, $D0,$3A,$92,$95, $58,$F8,$21,$39   ; MUL 178
  BYTE $4F,$B9,$4E,$C1, $42,$EA,$3C,$9F, $53,$29,$8D,$DE   ; MUL 179
  BYTE $AA,$23,$54,$21, $2E,$FF,$70,$78, $99,$A2,$F8,$8E   ; MUL 180
  BYTE $BD,$0B,$35,$07, $32,$3F,$20,$BB, $AF,$CF,$DC,$B9   ; MUL 181
  BYTE $4B,$F4,$25,$EF, $B2,$35,$6E,$0F, $BE,$AD,$07,$C9   ; MUL 182
  BYTE $CC,$80,$96,$FA, $BE,$54,$18,$AC, $4B,$55,$12,$D7   ; MUL 183
  BYTE $36,$22,$C7,$5D, $55,$31,$1A,$56, $4B,$E1,$39,$2C   ; MUL 184
  BYTE $29,$01,$74,$9B, $29,$73,$02,$36, $12,$F5,$C5,$9B   ; MUL 185
  BYTE $BB,$EB,$7C,$A7, $46,$03,$E8,$16, $C2,$72,$AC,$8D   ; MUL 186
  BYTE $C2,$28,$C4,$CA, $3C,$B9,$89,$62, $BF,$74,$A1,$90   ; MUL 187
  BYTE $D5,$D4,$BB,$49, $57,$54,$27,$CE, $ED,$B0,$4C,$2C   ; MUL 188
  BYTE $C1,$C5,$D6,$7F, $3E,$AE,$50,$98, $C1,$06,$B6,$13   ; MUL 189
  BYTE $C0,$9A,$89,$C4, $BB,$85,$D1,$EA, $3C,$A1,$90,$95   ; MUL 190
  BYTE $40,$33,$AC,$F0, $41,$B4,$53,$1F, $42,$7D,$1F,$DF   ; MUL 191
  BYTE $50,$6E,$ED,$97, $37,$1E,$C2,$F9, $48,$14,$2C,$9C   ; MUL 192
  BYTE $3F,$12,$E5,$FF, $BD,$15,$BF,$B3, $BC,$AB,$DB,$BB   ; MUL 193
  BYTE $B3,$0C,$AF,$CA, $C5,$7D,$40,$5B, $39,$0B,$2D,$19   ; MUL 194
  BYTE $3F,$E8,$31,$3A, $47,$96,$02,$17, $48,$08,$0E,$BD   ; MUL 195
  BYTE $30,$30,$43,$30, $CE,$90,$EE,$56, $BF,$47,$93,$C9   ; MUL 196
  BYTE $4F,$4F,$05,$2F, $44,$57,$AA,$04, $54,$2E,$66,$D7   ; MUL 197
  BYTE $D1,$3F,$34,$14, $B9,$E8,$1F,$83, $4B,$AD,$5E,$BB   ; MUL 198
  BYTE $CF,$73,$46,$24, $BF,$99,$13,$DD, $4F,$91,$77,$CC   ; MUL 199
  BYTE $40,$05,$F8,$EA, $29,$5A,$2F,$08, $29,$E4,$5D,$28   ; MUL 200

N_TEST_MUL_RAND        EQU 200

M_TEST_DIV_RAND_VECTORS:

  BYTE $56,$DD,$3D,$34, $4C,$C6,$95,$C7, $49,$8E,$9A,$14   ; DIV   1
  BYTE $4B,$65,$71,$FA, $41,$AF,$34,$3B, $49,$27,$A0,$9B   ; DIV   2
  BYTE $2A,$09,$A0,$5A, $B0,$55,$8D,$E2, $B9,$24,$FB,$17   ; DIV   3
  BYTE $56,$60,$65,$49, $30,$14,$E9,$CD, $65,$C0,$E1,$B5   ; DIV   4
  BYTE $AA,$EC,$41,$CD, $BD,$C1,$41,$41, $2C,$9C,$7B,$60   ; DIV   5
  BYTE $D4,$2B,$6C,$39, $42,$50,$F3,$DE, $D1,$52,$05,$1E   ; DIV   6
  BYTE $CD,$05,$0C,$3F, $CA,$0D,$19,$45, $42,$71,$64,$9E   ; DIV   7
  BYTE $B8,$45,$5C,$1C, $D3,$E8,$C3,$98, $23,$D9,$0F,$BE   ; DIV   8
  BYTE $56,$77,$6F,$AE, $D1,$87,$1A,$F1, $C4,$6A,$6C,$69   ; DIV   9
  BYTE $4B,$DE,$94,$7C, $A8,$88,$68,$83, $E2,$D0,$DC,$30   ; DIV  10
  BYTE $3F,$3A,$EC,$EE, $C7,$D8,$81,$FA, $B6,$DD,$05,$96   ; DIV  11
  BYTE $A8,$86,$4D,$50, $AE,$17,$29,$CF, $39,$E3,$71,$E0   ; DIV  12
  BYTE $2C,$AC,$E1,$30, $C1,$68,$69,$0E, $AA,$BE,$6D,$4A   ; DIV  13
  BYTE $B6,$DD,$54,$DD, $4E,$39,$3D,$A0, $A8,$18,$F0,$3F   ; DIV  14
  BYTE $A9,$46,$98,$42, $41,$0A,$D4,$D6, $A7,$B7,$19,$C9   ; DIV  15
  BYTE $4D,$0C,$4A,$97, $2E,$4C,$DB,$1F, $5E,$2F,$50,$FA   ; DIV  16
  BYTE $AA,$92,$B1,$9B, $33,$35,$6C,$52, $B6,$CE,$FE,$9D   ; DIV  17
  BYTE $31,$E7,$87,$E5, $35,$E9,$58,$E2, $3B,$7E,$01,$DF   ; DIV  18
  BYTE $39,$75,$22,$A3, $B3,$56,$59,$75, $C5,$92,$62,$4B   ; DIV  19
  BYTE $2B,$72,$5C,$F2, $D5,$4D,$BC,$CB, $95,$96,$C9,$65   ; DIV  20
  BYTE $3B,$C8,$D8,$1A, $37,$A7,$99,$80, $43,$99,$63,$C2   ; DIV  21
  BYTE $B6,$79,$89,$63, $C8,$58,$7B,$C3, $2D,$93,$8B,$19   ; DIV  22
  BYTE $BC,$86,$E5,$7B, $46,$33,$7A,$84, $B5,$C0,$68,$F9   ; DIV  23
  BYTE $AF,$CC,$07,$DB, $B1,$16,$4A,$46, $3E,$2D,$C5,$24   ; DIV  24
  BYTE $B0,$00,$16,$A3, $3A,$15,$03,$B3, $B5,$5C,$0C,$D0   ; DIV  25
  BYTE $D0,$5D,$08,$65, $4A,$B2,$0B,$DC, $C5,$1E,$E7,$51   ; DIV  26
  BYTE $3E,$6C,$F9,$00, $CA,$CF,$57,$E0, $B3,$12,$4A,$8E   ; DIV  27
  BYTE $28,$4B,$8A,$B4, $51,$07,$7D,$46, $16,$C0,$4A,$70   ; DIV  28
  BYTE $46,$5F,$9F,$E9, $BD,$E4,$3A,$FF, $C7,$FA,$D5,$73   ; DIV  29
  BYTE $BE,$95,$4A,$BB, $D1,$D0,$33,$02, $2C,$37,$91,$6C   ; DIV  30
  BYTE $C8,$27,$34,$46, $55,$16,$AE,$5B, $B2,$8E,$09,$37   ; DIV  31
  BYTE $A9,$1F,$F0,$2C, $50,$17,$B3,$D7, $98,$86,$F2,$EB   ; DIV  32
  BYTE $A8,$44,$8F,$6C, $2F,$0D,$87,$CF, $B8,$B1,$C4,$D2   ; DIV  33
  BYTE $C4,$77,$D3,$AA, $3A,$8B,$2C,$A5, $C9,$63,$ED,$BC   ; DIV  34
  BYTE $D2,$CB,$3A,$6A, $B9,$D9,$C9,$10, $58,$6E,$E3,$71   ; DIV  35
  BYTE $B0,$4F,$4D,$8F, $46,$C3,$13,$DD, $A9,$08,$05,$8C   ; DIV  36
  BYTE $53,$D2,$10,$31, $32,$15,$4D,$D6, $61,$34,$16,$EB   ; DIV  37
  BYTE $4B,$0E,$30,$A1, $CA,$9A,$E7,$6B, $BF,$EA,$FD,$04   ; DIV  38
  BYTE $2B,$D7,$0B,$B5, $2A,$28,$58,$A9, $41,$23,$81,$DE   ; DIV  39
  BYTE $C9,$F3,$B4,$B0, $38,$FE,$76,$5D, $D0,$75,$2D,$AF   ; DIV  40
  BYTE $4A,$CA,$1E,$A3, $A9,$E3,$62,$DD, $E0,$63,$8D,$D3   ; DIV  41
  BYTE $CF,$27,$E3,$A3, $AB,$EE,$CE,$07, $62,$B3,$FA,$66   ; DIV  42
  BYTE $BC,$BB,$68,$F1, $A9,$55,$E1,$DF, $52,$E0,$50,$8F   ; DIV  43
  BYTE $C3,$53,$E7,$C9, $49,$BD,$F6,$B7, $B9,$0E,$C8,$DB   ; DIV  44
  BYTE $C3,$33,$BA,$C3, $4F,$5B,$CA,$D5, $B3,$51,$56,$63   ; DIV  45
  BYTE $AF,$E8,$D1,$58, $B7,$6C,$E9,$C0, $37,$FB,$93,$21   ; DIV  46
  BYTE $3B,$01,$19,$10, $B1,$55,$21,$8A, $C9,$1B,$10,$86   ; DIV  47
  BYTE $C4,$B5,$F7,$AF, $50,$A4,$3F,$B3, $B3,$8D,$CE,$EB   ; DIV  48
  BYTE $51,$12,$0F,$88, $2F,$7E,$78,$A0, $61,$12,$F0,$2C   ; DIV  49
  BYTE $31,$12,$CD,$F6, $C9,$90,$F4,$7A, $A7,$01,$A2,$1A   ; DIV  50
  BYTE $AF,$D6,$B8,$60, $4F,$F1,$71,$F2, $9F,$63,$AA,$01   ; DIV  51
  BYTE $4B,$39,$85,$4F, $CF,$28,$42,$A0, $BB,$8D,$21,$69   ; DIV  52
  BYTE $AD,$D1,$A3,$40, $2C,$AE,$76,$2B, $C0,$99,$CE,$E7   ; DIV  53
  BYTE $4A,$55,$23,$76, $A9,$C8,$A6,$E6, $E0,$07,$F7,$27   ; DIV  54
  BYTE $A9,$BA,$59,$31, $48,$8B,$1F,$B0, $A0,$AB,$72,$E0   ; DIV  55
  BYTE $D3,$45,$CE,$82, $CB,$CA,$09,$F0, $46,$FA,$A3,$34   ; DIV  56
  BYTE $40,$5C,$C0,$7D, $4C,$58,$E5,$03, $33,$82,$46,$C2   ; DIV  57
  BYTE $33,$82,$39,$A2, $3B,$71,$6A,$62, $37,$8A,$17,$A2   ; DIV  58
  BYTE $D2,$25,$3F,$03, $BF,$49,$FC,$4B, $52,$51,$6F,$95   ; DIV  59
  BYTE $3A,$C6,$8E,$BE, $CC,$ED,$BA,$10, $AD,$55,$D1,$EB   ; DIV  60
  BYTE $C5,$F8,$DB,$06, $CD,$C8,$84,$BE, $37,$9E,$DB,$10   ; DIV  61
  BYTE $42,$B6,$4E,$6E, $C1,$36,$EF,$ED, $C0,$FF,$1E,$01   ; DIV  62
  BYTE $34,$EE,$11,$43, $4F,$6A,$29,$9F, $25,$02,$22,$6F   ; DIV  63
  BYTE $39,$81,$34,$E9, $50,$7D,$19,$4E, $28,$82,$B0,$0E   ; DIV  64
  BYTE $2C,$49,$AA,$2D, $D5,$AB,$99,$EA, $96,$16,$6C,$C3   ; DIV  65
  BYTE $33,$9F,$20,$8B, $2C,$54,$7D,$14, $46,$BF,$B6,$30   ; DIV  66
  BYTE $C8,$D2,$30,$25, $43,$78,$EB,$44, $C4,$D8,$2A,$D3   ; DIV  67
  BYTE $B6,$6F,$F7,$89, $C3,$34,$1D,$43, $32,$AA,$88,$ED   ; DIV  68
  BYTE $2F,$A5,$0D,$7F, $A9,$D4,$8D,$EE, $C5,$46,$CA,$01   ; DIV  69
  BYTE $CC,$FE,$AA,$B6, $4C,$B6,$6B,$02, $BF,$B2,$B2,$29   ; DIV  70
  BYTE $43,$D8,$62,$D8, $50,$BF,$03,$B5, $32,$91,$00,$6F   ; DIV  71
  BYTE $29,$CD,$31,$88, $39,$8F,$A0,$FD, $2F,$B6,$DD,$92   ; DIV  72
  BYTE $3F,$AA,$E7,$31, $38,$A1,$6A,$4F, $46,$87,$86,$12   ; DIV  73
  BYTE $BF,$18,$57,$56, $CD,$78,$71,$22, $31,$1C,$F9,$C5   ; DIV  74
  BYTE $BD,$EC,$A7,$AA, $51,$FF,$56,$0E, $AB,$6D,$45,$2D   ; DIV  75
  BYTE $46,$95,$C0,$B9, $36,$C0,$0E,$BB, $4F,$47,$9C,$51   ; DIV  76
  BYTE $AB,$BF,$0F,$FF, $3F,$73,$36,$29, $AB,$C9,$1B,$DD   ; DIV  77
  BYTE $29,$04,$7F,$46, $49,$BD,$B4,$51, $1E,$B2,$CC,$FB   ; DIV  78
  BYTE $CA,$26,$C1,$0E, $CC,$1A,$37,$6A, $3D,$8A,$68,$02   ; DIV  79
  BYTE $4D,$20,$AD,$80, $38,$A9,$51,$5D, $53,$F2,$EF,$C6   ; DIV  80
  BYTE $51,$3A,$02,$DF, $31,$7E,$85,$B7, $5F,$3B,$17,$55   ; DIV  81
  BYTE $47,$E2,$C7,$98, $B5,$D0,$61,$52, $D1,$8B,$4D,$57   ; DIV  82
  BYTE $2D,$A4,$43,$D2, $A9,$A6,$C2,$0F, $C3,$7C,$2C,$34   ; DIV  83
  BYTE $B1,$BD,$4A,$02, $33,$2B,$84,$30, $BE,$0D,$43,$76   ; DIV  84
  BYTE $35,$9E,$56,$3B, $54,$85,$4F,$2E, $20,$98,$07,$E1   ; DIV  85
  BYTE $50,$AF,$46,$21, $48,$2E,$C3,$22, $48,$00,$5F,$F2   ; DIV  86
  BYTE $40,$DE,$3D,$4F, $3C,$C8,$AC,$92, $43,$8D,$C1,$67   ; DIV  87
  BYTE $AD,$7C,$79,$4C, $51,$E7,$29,$6C, $9B,$0B,$CD,$0D   ; DIV  88
  BYTE $2F,$BA,$7A,$B9, $49,$65,$C5,$DB, $25,$CF,$C3,$CC   ; DIV  89
  BYTE $AE,$C5,$56,$F6, $46,$6B,$B9,$93, $A7,$D6,$50,$2F   ; DIV  90
  BYTE $37,$C3,$ED,$48, $46,$C7,$04,$A4, $30,$7C,$06,$10   ; DIV  91
  BYTE $4F,$22,$83,$CA, $BA,$CE,$84,$3E, $D3,$C9,$74,$79   ; DIV  92
  BYTE $45,$8B,$3D,$DA, $C5,$91,$12,$54, $BF,$75,$B6,$4F   ; DIV  93
  BYTE $48,$5C,$49,$0D, $C7,$4D,$3E,$CE, $C0,$89,$61,$2F   ; DIV  94
  BYTE $B3,$91,$57,$78, $2F,$F0,$26,$8D, $C3,$1A,$EF,$14   ; DIV  95
  BYTE $3F,$3F,$DB,$74, $36,$21,$F1,$62, $48,$97,$A4,$F4   ; DIV  96
  BYTE $BF,$99,$BA,$DF, $44,$A4,$7C,$64, $BA,$6F,$42,$85   ; DIV  97
  BYTE $2A,$21,$E8,$FB, $D3,$A2,$97,$D0, $95,$FE,$EC,$BB   ; DIV  98
  BYTE $2C,$96,$13,$E0, $B5,$18,$4A,$DD, $B6,$FC,$46,$E8   ; DIV  99
  BYTE $C5,$A0,$C3,$FF, $37,$3B,$DB,$D8, $CD,$DB,$14,$57   ; DIV 100
  BYTE $2B,$09,$23,$BE, $C2,$9A,$3B,$7E, $A7,$E3,$A0,$FC   ; DIV 101
  BYTE $AA,$36,$73,$C9, $28,$65,$46,$2E, $C1,$4B,$B8,$62   ; DIV 102
  BYTE $2B,$1E,$C2,$BD, $31,$07,$53,$88, $39,$96,$2A,$6C   ; DIV 103
  BYTE $B5,$9B,$58,$1A, $30,$9D,$96,$05, $C4,$7C,$5B,$AA   ; DIV 104
  BYTE $CD,$24,$28,$AE, $47,$13,$B9,$B9, $C5,$8E,$3D,$36   ; DIV 105
  BYTE $CA,$57,$EB,$18, $51,$9A,$AC,$33, $B8,$32,$AF,$22   ; DIV 106
  BYTE $48,$B7,$D3,$80, $2E,$C5,$E1,$FA, $59,$6D,$D0,$AB   ; DIV 107
  BYTE $BE,$07,$56,$87, $AC,$CB,$DC,$49, $50,$A9,$F3,$C0   ; DIV 108
  BYTE $D1,$02,$CC,$37, $4D,$E6,$FA,$46, $C2,$90,$F7,$A4   ; DIV 109
  BYTE $BF,$74,$83,$CA, $B7,$8C,$E0,$14, $47,$5E,$2A,$D8   ; DIV 110
  BYTE $B7,$A5,$1F,$83, $B3,$D5,$07,$40, $43,$46,$6E,$71   ; DIV 111
  BYTE $C4,$E4,$12,$69, $BA,$28,$85,$65, $4A,$2D,$3B,$56   ; DIV 112
  BYTE $37,$02,$C9,$96, $AE,$B4,$CE,$3F, $C7,$B9,$2E,$13   ; DIV 113
  BYTE $D0,$5B,$39,$65, $CF,$E6,$10,$F0, $3F,$F3,$EF,$97   ; DIV 114
  BYTE $C3,$64,$38,$82, $CD,$24,$6F,$F0, $35,$B1,$A6,$5D   ; DIV 115
  BYTE $35,$85,$09,$0A, $AC,$86,$66,$AB, $C8,$7D,$66,$0C   ; DIV 116
  BYTE $D3,$40,$33,$23, $A8,$E3,$6C,$8F, $69,$D8,$59,$89   ; DIV 117
  BYTE $C2,$2E,$5E,$FF, $D2,$33,$F0,$9C, $2F,$78,$13,$C9   ; DIV 118
  BYTE $B8,$FC,$07,$A0, $39,$CA,$E7,$D4, $BE,$9E,$FD,$42   ; DIV 119
  BYTE $AC,$7E,$D2,$A8, $36,$EF,$1B,$3F, $B5,$08,$69,$D7   ; DIV 120
  BYTE $D4,$EF,$C6,$32, $C0,$F2,$55,$E3, $53,$7D,$4B,$56   ; DIV 121
  BYTE $AD,$5E,$97,$5A, $D6,$95,$7C,$02, $16,$3E,$99,$83   ; DIV 122
  BYTE $CB,$6F,$51,$C1, $A9,$39,$01,$0A, $61,$A5,$94,$59   ; DIV 123
  BYTE $C1,$CD,$64,$1C, $BE,$31,$E3,$FE, $43,$13,$C9,$AB   ; DIV 124
  BYTE $C2,$17,$FC,$1E, $BF,$4E,$BC,$12, $42,$3C,$34,$03   ; DIV 125
  BYTE $46,$2D,$59,$E5, $D7,$44,$E8,$66, $AE,$61,$5F,$BD   ; DIV 126
  BYTE $37,$70,$1E,$96, $D5,$84,$9B,$49, $A1,$67,$C7,$2D   ; DIV 127
  BYTE $3B,$2C,$57,$E4, $CE,$FD,$DA,$E2, $AB,$AD,$CC,$B0   ; DIV 128
  BYTE $55,$71,$CB,$4E, $BF,$55,$4F,$63, $D5,$91,$17,$A1   ; DIV 129
  BYTE $55,$3D,$D4,$62, $C1,$8D,$8B,$37, $D3,$2B,$AA,$60   ; DIV 130
  BYTE $CD,$89,$F3,$72, $B4,$5E,$D1,$B9, $58,$9E,$7E,$63   ; DIV 131
  BYTE $CF,$4E,$75,$79, $C9,$C9,$10,$A0, $45,$03,$6F,$10   ; DIV 132
  BYTE $55,$2D,$76,$47, $3F,$8D,$FF,$3F, $55,$1C,$5D,$06   ; DIV 133
  BYTE $A9,$9B,$E9,$9D, $46,$45,$1F,$B9, $A2,$CA,$7A,$D5   ; DIV 134
  BYTE $CB,$14,$AA,$45, $C9,$4A,$F0,$AA, $41,$3B,$88,$D5   ; DIV 135
  BYTE $CA,$C2,$3D,$B4, $B4,$36,$18,$C9, $56,$08,$89,$54   ; DIV 136
  BYTE $36,$AE,$F7,$FB, $C2,$FA,$F8,$AA, $B3,$32,$79,$78   ; DIV 137
  BYTE $D4,$4C,$1E,$9B, $D1,$8B,$5A,$54, $42,$3B,$7D,$82   ; DIV 138
  BYTE $45,$A0,$F0,$44, $BF,$02,$AA,$CF, $C6,$1D,$A7,$46   ; DIV 139
  BYTE $33,$30,$7F,$EF, $B4,$CC,$1D,$58, $BD,$DD,$5D,$91   ; DIV 140
  BYTE $4F,$45,$E7,$52, $B7,$92,$6B,$FB, $D7,$2D,$01,$34   ; DIV 141
  BYTE $BA,$C6,$A5,$48, $A8,$21,$93,$64, $52,$1D,$5D,$E0   ; DIV 142
  BYTE $BE,$2B,$2A,$76, $AE,$0B,$84,$B1, $4F,$9D,$08,$E8   ; DIV 143
  BYTE $CD,$14,$60,$D3, $AE,$E9,$08,$91, $5D,$A3,$00,$68   ; DIV 144
  BYTE $34,$6F,$0C,$1A, $53,$64,$28,$53, $20,$86,$1B,$FD   ; DIV 145
  BYTE $3C,$41,$23,$08, $4A,$7D,$07,$A4, $31,$43,$67,$69   ; DIV 146
  BYTE $CD,$FA,$D7,$8D, $C3,$58,$33,$99, $4A,$14,$82,$2F   ; DIV 147
  BYTE $C3,$CB,$26,$5E, $A8,$40,$2C,$1E, $5B,$07,$4F,$D2   ; DIV 148
  BYTE $2F,$75,$C9,$41, $3D,$78,$67,$A4, $31,$7D,$4D,$1E   ; DIV 149
  BYTE $BE,$41,$87,$AD, $D4,$66,$21,$BD, $29,$57,$48,$B0   ; DIV 150
  BYTE $CE,$07,$A8,$3B, $42,$79,$B8,$2F, $CB,$0B,$11,$A8   ; DIV 151
  BYTE $36,$7F,$43,$17, $C4,$61,$0F,$C7, $B1,$91,$2D,$0E   ; DIV 152
  BYTE $D2,$D1,$E3,$31, $B6,$2C,$D9,$39, $5C,$1B,$6D,$B5   ; DIV 153
  BYTE $50,$AC,$19,$2A, $43,$2A,$AF,$A6, $4D,$01,$0F,$1B   ; DIV 154
  BYTE $CA,$51,$4B,$D6, $4D,$5D,$55,$8D, $BC,$72,$13,$9F   ; DIV 155
  BYTE $AD,$BE,$2B,$39, $2D,$77,$A9,$89, $BF,$C4,$92,$2F   ; DIV 156
  BYTE $2B,$19,$E3,$EA, $B5,$14,$E2,$7D, $B5,$84,$4D,$AD   ; DIV 157
  BYTE $2B,$71,$52,$7D, $CC,$53,$02,$10, $9E,$92,$63,$91   ; DIV 158
  BYTE $2C,$C6,$A8,$ED, $3E,$A2,$E8,$1F, $2D,$9C,$17,$98   ; DIV 159
  BYTE $C7,$CA,$74,$8C, $A9,$05,$5E,$10, $5E,$42,$4E,$AF   ; DIV 160
  BYTE $BE,$C5,$A9,$2F, $2E,$94,$64,$34, $CF,$AA,$7F,$C0   ; DIV 161
  BYTE $41,$47,$F9,$F2, $4D,$B3,$BC,$8F, $33,$0E,$69,$F1   ; DIV 162
  BYTE $D2,$D0,$D0,$DE, $C4,$6F,$DE,$80, $4D,$DE,$DB,$C4   ; DIV 163
  BYTE $57,$7C,$C1,$A2, $2A,$4E,$37,$0C, $6C,$9C,$E3,$85   ; DIV 164
  BYTE $46,$5C,$98,$36, $3B,$17,$3F,$65, $4A,$BA,$B0,$1B   ; DIV 165
  BYTE $54,$77,$9B,$F6, $AD,$A4,$3D,$68, $E6,$40,$F9,$47   ; DIV 166
  BYTE $A8,$6B,$A6,$10, $31,$38,$3C,$0B, $B6,$A3,$B8,$88   ; DIV 167
  BYTE $AC,$21,$B8,$EF, $36,$86,$15,$70, $B5,$1A,$62,$76   ; DIV 168
  BYTE $AC,$BD,$88,$B7, $2B,$7C,$5E,$70, $C0,$C0,$42,$D6   ; DIV 169
  BYTE $34,$7D,$8D,$5A, $35,$3C,$4D,$A8, $3E,$AC,$5A,$68   ; DIV 170
  BYTE $29,$46,$9B,$9A, $30,$DB,$2E,$65, $37,$E7,$F8,$79   ; DIV 171
  BYTE $42,$1D,$37,$B0, $4A,$8A,$C6,$3E, $37,$11,$02,$E0   ; DIV 172
  BYTE $28,$86,$62,$24, $54,$B7,$61,$FB, $13,$3B,$98,$F5   ; DIV 173
  BYTE $B8,$38,$4E,$C6, $BA,$B2,$03,$5D, $3D,$04,$86,$AE   ; DIV 174
  BYTE $A8,$16,$52,$95, $C6,$03,$A1,$71, $21,$92,$2D,$28   ; DIV 175
  BYTE $B1,$2F,$74,$4B, $B8,$9F,$BF,$1E, $38,$0C,$96,$0B   ; DIV 176
  BYTE $2D,$5D,$E1,$8E, $32,$A2,$79,$DC, $3A,$2E,$CC,$C1   ; DIV 177
  BYTE $D1,$8E,$7A,$07, $D2,$7F,$63,$59, $3E,$8E,$D1,$6C   ; DIV 178
  BYTE $29,$A5,$D4,$9F, $49,$02,$3E,$EE, $20,$22,$F8,$9D   ; DIV 179
  BYTE $AB,$73,$F3,$F6, $CE,$A9,$02,$EC, $1C,$38,$C1,$B3   ; DIV 180
  BYTE $49,$E6,$A1,$4F, $A9,$2A,$28,$28, $E0,$2D,$7D,$A7   ; DIV 181
  BYTE $42,$5C,$60,$F4, $C8,$EE,$F9,$C1, $B8,$EC,$14,$0B   ; DIV 182
  BYTE $D0,$9C,$F6,$BB, $AA,$DB,$CF,$E5, $65,$36,$CE,$0F   ; DIV 183
  BYTE $2F,$99,$56,$F8, $AD,$F8,$56,$1E, $C1,$1E,$12,$5E   ; DIV 184
  BYTE $48,$58,$4C,$5A, $3D,$E3,$C2,$0C, $49,$F3,$1E,$87   ; DIV 185
  BYTE $32,$8B,$1E,$92, $B6,$24,$85,$63, $BB,$D8,$79,$69   ; DIV 186
  BYTE $C5,$E3,$78,$B0, $39,$AE,$73,$0D, $CB,$A6,$E7,$7B   ; DIV 187
  BYTE $BC,$64,$89,$33, $B2,$D3,$B4,$E6, $49,$0A,$2C,$D8   ; DIV 188
  BYTE $2A,$AE,$15,$E6, $4A,$27,$6D,$58, $20,$05,$17,$27   ; DIV 189
  BYTE $45,$B5,$32,$B7, $AF,$BF,$51,$A4, $D5,$72,$75,$22   ; DIV 190
  BYTE $43,$E9,$11,$51, $AB,$26,$4F,$D5, $D8,$33,$60,$BA   ; DIV 191
  BYTE $D5,$C1,$12,$BC, $C8,$D4,$4C,$72, $4C,$68,$D1,$29   ; DIV 192
  BYTE $37,$A9,$83,$79, $47,$79,$D8,$7A, $2F,$AD,$B0,$6C   ; DIV 193
  BYTE $D5,$FD,$04,$90, $56,$0D,$CD,$C6, $BF,$64,$63,$51   ; DIV 194
  BYTE $AA,$A9,$B6,$B7, $BF,$60,$A0,$B1, $2A,$C1,$6A,$A3   ; DIV 195
  BYTE $50,$66,$D6,$36, $C7,$6F,$24,$A7, $C8,$77,$1B,$AB   ; DIV 196
  BYTE $30,$CA,$7F,$72, $D2,$22,$C8,$45, $9E,$1F,$3A,$B8   ; DIV 197
  BYTE $A9,$32,$9B,$D1, $BD,$06,$DF,$14, $2B,$A9,$82,$4A   ; DIV 198
  BYTE $51,$A7,$1F,$6E, $4F,$9E,$A0,$D6, $41,$86,$DA,$B8   ; DIV 199
  BYTE $D4,$CB,$C2,$F0, $C3,$10,$55,$AD, $51,$34,$B3,$8B   ; DIV 200

N_TEST_DIV_RAND        EQU 200

  ENDI