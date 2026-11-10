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
  BYTE S_UTIL_SAVE_R10
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R14
  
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

  LDI $00
  PLO R_TEST_999_200_PASS_L
  PHI R_TEST_999_200_FAIL_H
      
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

  GLO R_TEST_999_200_PASS_L
  STXD
  GHI R_TEST_999_200_FAIL_H
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $02
  WORD UART_CRLF
  TEXT '** TA ** PASS COUNT: '
  BYTE UART_ESC_BYTE
  TEXT ' FAIL COUNT: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  WORD UART_CRLF
  WORD UART_CRLF
  BYTE UART_NUL         

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R14
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R10
  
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

  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT '** TA ** CALLING TEST PROCEDURE.'
  WORD UART_CRLF
  BYTE UART_NUL
  
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R10
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R14
  
  SEP R_SCRT_CALL
L_FPT_A_DISPATCH_OP_ADDR:  
  WORD $0000

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R14
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R10

  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT '** TA ** TEST PROCEDURE FINISHED.'
  WORD UART_CRLF
  BYTE UART_NUL
  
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

  GHI R_TEST_999_200_FAIL_H     ; INCREMENT FAIL COUNT
  ADI $01
  PHI R_TEST_999_200_FAIL_H
  
  CALL FPT_REPORT               ; PRINT FAIL LINE
  
  LBR L_FPT_A_NEXT

L_FPT_A_PASS:

  GLO R_TEST_999_200_PASS_L     ; INCRMENT PASS COUNT
  ADI $01
  PLO R_TEST_999_200_PASS_L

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
  BYTE S_UTIL_SAVE_R10
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11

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

  CALL P_UART_002_200_PRINTF
  BYTE $00
  BYTE $1B, $5B, '1;32m'        ; BOLD GREEN
  TEXT '** TA ** TEST RESULT: PASS'
  BYTE $1B, $5B, '0;32m'        ; NORMAL GREEN
  WORD UART_CRLF
  BYTE UART_NUL
      
  SEX R_INTR_PARM_STACK
  
  LDI $01                       ; RETURN 1: MATCH
  STXD
  
  LBR L_FPT_CMP_EXIT

L_FPT_CMP_FAIL:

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
  BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R10
  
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
