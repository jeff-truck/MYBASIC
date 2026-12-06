  ; Copyright (c) 2026 Jeffrey M. Truck
  ; This work is licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License.
  ; To view a copy of this license, visit http://creativecommons.org.

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_001
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_001_DATA1            EQU R14

; P_TEST_999_001:

  ; CALL P_UTIL_003_900_SAVE_R10_R14

  ; CALL P_UTIL_003_921_SET_PAGES
  ; BYTE MMU_ARG_R14 + MMU_PAGE_10
  ; BYTE $FF
  
  ; LOAD R_TEST_999_001_DATA1, $0000
  
  ; LDI 'A'
  ; STR R_TEST_999_001_DATA1
  ; INC R_TEST_999_001_DATA1
  ; LDI 'B'
  ; STR R_TEST_999_001_DATA1
  ; INC R_TEST_999_001_DATA1
  
  ; CALL P_TEST_999_002
  
  ; LDI '1'
  ; STR R_TEST_999_001_DATA1
  
  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_002
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_002_DATA1            EQU R14

; P_TEST_999_002:

  ; CALL P_UTIL_003_900_SAVE_R10_R14

  ; CALL P_UTIL_003_921_SET_PAGES
  ; BYTE MMU_ARG_R14 + MMU_PAGE_11
  ; BYTE $FF
  
  ; LOAD R_TEST_999_002_DATA1, $0000

  ; LDI 'C'
  ; STR R_TEST_999_002_DATA1
  ; INC R_TEST_999_002_DATA1
  ; LDI 'D'
  ; STR R_TEST_999_002_DATA1
  ; INC R_TEST_999_002_DATA1
  ; LDI '2'
  ; STR R_TEST_999_002_DATA1  
  
  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_003
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_003:

  ; CALL P_UTIL_003_900_SAVE_R10_R14

  ; LDI $FF
  ; STXD
  ; LDI $FF
  ; STXD
  ; LDI $FF
  ; STXD
  ; LDI $FF
  ; STXD
  ; ;--
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $07
  ; STXD
  ; LDI $00
  ; STXD
  ; ;--
  ; CALL P_MATH_004_004_DIV32
  ; ;--
  ; IRX
  ; ;--
  ; LDXA
  ; LDXA
  ; LDXA
  ; LDX
  
  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_004
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_004:

  ; CALL P_UTIL_003_900_SAVE_R10_R14

  ; LDI $01
  ; STXD
  ; LDI $02
  ; STXD
  ; LDI $03
  ; STXD
  ; LDI $04
  ; STXD
  ; ;--
  ; CALL P_INTR_160_TOKENIZE_RESERVED
  
  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_005
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_005:

  ; LDI MYB_INT_CODE_PG
  ; STXD
  ; LDI HIGH(L_TEST_999_005_VALUE)
  ; STXD
  ; LDI LOW(L_TEST_999_005_VALUE)
  ; STXD
  ; LDI $06
  ; STXD
  ; ;--
  ; CALL P_VARS_005_050_COMP_IDENT_HASH
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT '999_005: HASH = '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; RETN

; L_TEST_999_005_VALUE:
  ; TEXT 'CHARGE'
  
  
  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_006
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_006_LCV1_L           EQU R10
; ;--
; R_TEST_999_006_LB               EQU R14

; P_TEST_999_006:

  ; CALL P_UTIL_003_900_SAVE_R10_R14
  
  ; CALL P_UTIL_003_921_SET_PAGES
  ; BYTE MMU_ARG_R14 + MYB_INT_WORK_PG
  ; BYTE $FF

  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT 'TESTING:'
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; ; GET NUMBER OF CHARACTERS ENTERED
  ; LDI MYB_CF_INP_BYTES_RECV
  ; PLO R_INTR_WS1
  ; ;--
  ; LDN R_INTR_WS1
  ; PLO R_TEST_999_006_LCV1_L
  
  ; ; SET UP ADDRESS TO INPUT PARSE
  ; LOAD R_TEST_999_006_LB, MYB_IW_INPUT_PARSE
  
; L_TEST_999_006_LOOP1:

  ; LDN R_TEST_999_006_LB
  ; STXD
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; BYTE UART_ESC_BYTE
  ; TEXT '-'
  ; BYTE UART_ESC_CHAR
  ; TEXT ' : ' 
  ; BYTE UART_NUL  

  ; LDN R_TEST_999_006_LB
  
  ; ; CHECK IF CHAR IS NUMBER
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_IS_NUMBER
  ; LBZ L_TEST_999_006_CHECK_ALPHA
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT 'N'
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; LBR L_TEST_999_006_NEXT_BYTE

; L_TEST_999_006_CHECK_ALPHA:

  ; LDN R_TEST_999_006_LB
  
  ; ; CHECK IF CHAR IS ALPHA
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_IS_ALPHA
  ; LBZ L_TEST_999_006_CHECK_WHITESPACE
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT 'A'
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; LBR L_TEST_999_006_NEXT_BYTE

; L_TEST_999_006_CHECK_WHITESPACE:  

  ; LDN R_TEST_999_006_LB
  
  ; ; CHECK IF CHAR IS WHITESPACE
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_IS_WHITESPACE
  ; LBZ L_TEST_999_006_CHECK_OTHER
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT 'W'
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; LBR L_TEST_999_006_NEXT_BYTE

; L_TEST_999_006_CHECK_OTHER:
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT ' '
  ; WORD UART_CRLF
  ; BYTE UART_NUL  

; L_TEST_999_006_NEXT_BYTE:

  ; INC R_TEST_999_006_LB

  ; GLO R_TEST_999_006_LCV1_L
  ; SMI $01
  ; PLO R_TEST_999_006_LCV1_L
  ; LBNZ L_TEST_999_006_LOOP1

; L_TEST_999_006_WRAPUP:

  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; BYTE UART_NUL  


; L_TEST_999_006_EXIT: 

  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_007
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_007:

  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; ;--
  ; LDI $10
  ; STXD
  ; ;--
  ; CALL P_UTIL_003_820_LINES_PUSH_HIGH
  
  ; RETN


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_008
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_008:

  ; LDI $01
  ; STXD
  ; LDI $FF
  ; STXD
  ; LDI $FF
  ; STXD
  ; LDI $FD
  ; STXD
  ; ;--
  ; LDI $01
  ; STXD
  ; LDI $FF
  ; STXD
  ; LDI $FF
  ; STXD
  ; LDI $FC
  ; STXD
  ; ;--
  ; CALL P_MATH_004_007_CMP32
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $01
  ; TEXT '999_008: RC = '
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  
  ; RETN



  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_009
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_009_LCV1_L               EQU R10
; R_TEST_009_MA1                  EQU R11
; R_TEST_009_MA2                  EQU R12
; R_TEST_009_RESULT               EQU R13
; R_TEST_009_HIGH_VAL_L           EQU R14


; P_TEST_999_009:

  ; CALL P_UTIL_003_921_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  ; BYTE MMU_ARG_R12 + MYB_INT_WORK_PG
  ; BYTE $FF

  ; ; SET UP MA1 / MA2
  ; LDI HIGH(MYB_IW_MATH)
  ; PHI R_TEST_009_MA1
  ; PHI R_TEST_009_MA1
  
  ; ; SET UP LOOP OF 24 INTERATIONS
  ; LDI 24
  ; PLO R_TEST_009_LCV1_L

  ; ; SET INITIAL VALUE OF 4567
  ; LDI $11
  ; PHI R_TEST_009_RESULT
  ; LDI $D7
  ; PLO R_TEST_009_RESULT
  
  ; ; CLEAR MANTISSA BUILD
  ; LDI MYB_MATH_FP_BIN_MANT
  ; PLO R_TEST_009_MA1
  ; ;--
  ; LDI $00
  ; STR R_TEST_009_MA1
  ; INC R_TEST_009_MA1
  ; STR R_TEST_009_MA1
  ; INC R_TEST_009_MA1
  ; STR R_TEST_009_MA1
  ; INC R_TEST_009_MA1
  ; STR R_TEST_009_MA1
  
; L_TEST_999_009_LOOP1:
  
  ; GHI R_TEST_009_RESULT
  ; STXD
  ; GLO R_TEST_009_RESULT
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $02
  ; STXD
  ; ;--
  ; CALL P_MATH_004_013_MUL16
  ; ;--
  ; IRX
  ; ;--
  ; LDXA
  ; PLO R_TEST_009_RESULT
  ; LDX
  ; PHI R_TEST_009_RESULT

  ; ; COMPARE RESULT WITH 10000
  ; ; IF IT IS GREATER THAN 10000
  ; ; THEN WE HAVE A HIGH RESULT
  ; ; OTHERWISE WE DO NOT
  ; GHI R_TEST_009_RESULT
  ; STXD
  ; GLO R_TEST_009_RESULT
  ; STXD
  ; LDI $27
  ; STXD
  ; LDI $10
  ; STXD
  ; ;--
  ; LDI MYB_MATH_CMP_SIGNED
  ; STXD
  ; ;--
  ; CALL P_MATH_004_014_CMP16
  ; ;--
  ; IRX
  ; ;--
  ; LDX
  ; PLO R_TEST_009_HIGH_VAL_L
  
  ; ; CHANGE HIGH VALUE RESULT
  ; ; IF $FF THEN SET TO 0
  ; GLO R_TEST_009_HIGH_VAL_L
  ; XRI $FF
  ; LBNZ L_TEST_009_BYPASS_ADJUST
  
  ; LDI $00
  ; PLO R_TEST_009_HIGH_VAL_L

; L_TEST_009_BYPASS_ADJUST:
    
  ; GLO R_TEST_009_LCV1_L
  ; STXD
  ; GHI R_TEST_009_RESULT
  ; STXD
  ; GLO R_TEST_009_RESULT
  ; STXD
  ; GLO R_TEST_009_HIGH_VAL_L
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $04
  ; TEXT '999_009: LCV1 = '
  ; BYTE UART_ESC_BYTE
  ; TEXT ' RESULT = '
  ; BYTE UART_ESC_WORD
  ; TEXT ' HIGH VALUE = '
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; BYTE UART_NUL  

  ; ; IF HIGH VALUE IS 1, THEN
  ; ; WE NEED TO SUBTRACT 10000
  ; ; FROM THE RESULT
  ; GLO R_TEST_009_HIGH_VAL_L
  ; XRI $01
  ; LBZ L_TEST_009_SUBTRACT
  
  ; LBR L_TEST_009_BYPASS_SUBTRACT

; L_TEST_009_SUBTRACT:

  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $00
  ; ; TEXT '999_009: SUBTRACTING 10000'
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL  
  
  ; GHI R_TEST_009_RESULT
  ; STXD
  ; GLO R_TEST_009_RESULT
  ; STXD
  ; LDI $27
  ; STXD
  ; LDI $10
  ; STXD
  ; ;--
  ; CALL P_MATH_004_010_SUB16
  ; ;--
  ; IRX
  ; ;--
  ; LDXA
  ; PLO R_TEST_009_RESULT
  ; LDX
  ; PHI R_TEST_009_RESULT

; L_TEST_009_BYPASS_SUBTRACT:

  ; ; CAPTURE THE LAST BIT VALUE
  ; ; FROM HIGH VALUE

  ; ; STEP 1 - LEFT SHIFT MANTISSA
  ; LDI MYB_MATH_FP_BIN_MANT+3
  ; PLO R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; SHL
  ; STR R_TEST_009_MA1
  ; ;--
  ; DEC R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; SHLC
  ; STR R_TEST_009_MA1
  ; ;--
  ; DEC R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; SHLC
  ; STR R_TEST_009_MA1
  ; ;--
  ; DEC R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; SHLC
  ; STR R_TEST_009_MA1

  ; ; STEP 2 - ADD HIGH VALUE TO MANTISSA
  ; LDI MYB_MATH_FP_BIN_MANT+3
  ; PLO R_TEST_009_MA1
  ; ;--
  ; GLO R_TEST_009_HIGH_VAL_L
  ; STR R_INTR_PARM_STACK
  ; ;--
  ; LDN R_TEST_009_MA1
  ; ADD
  ; STR R_TEST_009_MA1
  ; ;--
  ; DEC R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; ADCI $00
  ; STR R_TEST_009_MA1
  ; ;--
  ; DEC R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; ADCI $00
  ; STR R_TEST_009_MA1
  ; ;--
  ; DEC R_TEST_009_MA1
  ; ;--
  ; LDN R_TEST_009_MA1
  ; ADCI $00
  ; STR R_TEST_009_MA1
  
  ; ; DECREMENT LCV AND CONTINUE
  ; GLO R_TEST_009_LCV1_L
  ; SMI $01
  ; PLO R_TEST_009_LCV1_L
  ; LBNZ L_TEST_999_009_LOOP1

  ; ; PRINT THE RESULTING MANTISSA
  ; LDI MYB_MATH_FP_BIN_MANT
  ; PLO R_TEST_009_MA1
  ; ;--
  ; LDA R_TEST_009_MA1
  ; STXD
  ; LDA R_TEST_009_MA1
  ; STXD
  ; LDA R_TEST_009_MA1
  ; STXD
  ; LDN R_TEST_009_MA1
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $04
  ; TEXT '999_009: MANTISSA = '
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
    
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_010
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_010_ACCUM          EQU R10

; P_TEST_999_010:

  ; CALL P_UTIL_003_900_SAVE_R10_R14
  
  ; ; CONVERT TO DECIMAL - PLACE IN TD1
  ; LDI $FF
  ; STXD
  ; STXD
  ; STXD
  ; STXD
  ; ;--
  ; CALL P_MATH_004_030_CH2D_32
  ; ;--
  ; CALL P_MATH_004_035_POP_TD
  ; BYTE $01

  ; ; CONVERT TO DECIMAL - PLACE IN TD2
  ; LDI $00
  ; STXD
  ; STXD
  ; LDI $FF
  ; STXD
  ; STXD
  ; ;--
  ; CALL P_MATH_004_030_CH2D_32
  ; ;--
  ; CALL P_MATH_004_035_POP_TD
  ; BYTE $02
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; TEXT 'TEST 010 TD1: '
  ; BYTE UART_ESC_TD,MYB_MATH_TD1
  ; WORD UART_CRLF
  ; TEXT 'TEST 010 TD2: '
  ; BYTE UART_ESC_TD,MYB_MATH_TD2
  ; WORD UART_CRLF
  ; BYTE UART_NUL
 
  ; ; LDI $00
  ; ; PHI R_TEST_999_010_ACCUM
  ; ; PLO R_TEST_999_010_ACCUM

; ; L_TEST_999_010_LOOP1:

  ; ; LDI $00
  ; ; STXD
  ; ; STXD
  ; ; GHI R_TEST_999_010_ACCUM
  ; ; STXD
  ; ; GLO R_TEST_999_010_ACCUM
  ; ; STXD
  ; ; ;--
  ; ; CALL P_MATH_004_030_CH2D_32
  ; ; ;--
  ; ; CALL P_MATH_004_035_POP_TD
  ; ; BYTE $03
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $00
  ; ; TEXT 'TEST 010 TD3: '
  ; ; BYTE UART_ESC_TD,MYB_MATH_TD3
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL
  
  ; ; INC R_TEST_999_010_ACCUM
  
  ; ; GHI R_TEST_999_010_ACCUM
  ; ; XRI $03
  ; ; LBNZ L_TEST_999_010_LOOP1
    
  
; L_TEST_999_010_EXIT:
  
  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN
  
  
  ; ; ; --------------------------------------------------
  ; ; ; 
  ; ; ; P_TEST_999_011
  ; ; ; 
  ; ; ; 
  ; ; ;
  ; ; ; --------------------------------------------------

; ; R_TEST_999_011_ACCUM          EQU R10

; ; P_TEST_999_011:

  ; ; CALL P_UTIL_003_900_SAVE_R10_R14

  ; ; CALL P_VARS_005_280_STK_OPERAND_EMPTY
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERAND EMPTY='
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL
  
  ; ; LDI MYB_TK_LIT_INTEGER
  ; ; STXD
  ; ; LDI $01
  ; ; STXD
  ; ; LDI $02
  ; ; STXD
  ; ; LDI $03
  ; ; STXD
  ; ; LDI $04
  ; ; STXD
  ; ; ;--
  ; ; CALL P_VARS_005_250_STK_OPERAND_PUSH
  
  ; ; CALL P_VARS_005_280_STK_OPERAND_EMPTY
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERAND EMPTY='
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL

  
  ; ; CALL P_VARS_005_230_STK_OPERATOR_EMPTY
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERATOR EMPTY='
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL
  
  ; ; LDI MYB_TK_SYM_PLUS
  ; ; STXD
  ; ; ;--
  ; ; CALL P_VARS_005_200_STK_OPERATOR_PUSH

  ; ; CALL P_VARS_005_280_STK_OPERAND_EMPTY
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERATOR EMPTY='
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL


  ; ; CALL P_VARS_005_210_STK_OPERATOR_TOP
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERATOR STACK = '
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL

  ; ; CALL P_VARS_005_220_STK_OPERATOR_POP

  ; ; CALL P_VARS_005_230_STK_OPERATOR_EMPTY
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERATOR EMPTY='
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL


  ; ; CALL P_VARS_005_260_STK_OPERAND_TOP
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $05
  ; ; TEXT 'TEST 011 OPERAND STACK = '
  ; ; BYTE UART_ESC_BYTE
  ; ; BYTE UART_ESC_BYTE
  ; ; BYTE UART_ESC_BYTE
  ; ; BYTE UART_ESC_BYTE
  ; ; TEXT '-'
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL
  
  ; ; CALL P_VARS_005_270_STK_OPERAND_POP

  ; ; CALL P_VARS_005_280_STK_OPERAND_EMPTY
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $01
  ; ; TEXT 'TEST 011 OPERAND EMPTY='
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL
    
; ; L_TEST_999_011_EXIT:
  
  ; ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; ; RETN
  

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_012
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_012:

  ; CALL P_UTIL_003_900_SAVE_R10_R14

  ; LDI MYB_TK_SYM_MULT
  ; STXD
  ; CALL P_EXPR_006_005_GET_PRIORITY
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $01
  ; TEXT 'TEST 012 PRIORITY='
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; BYTE UART_NUL

; L_TEST_999_012_EXIT:
  
  ; CALL P_UTIL_003_901_RESTORE_R10_R14
  
  ; RETN


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_013
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_013:

  ; ; CONVERT 582478 (0008E34E) TO BCD
  ; LDI $00
  ; STXD
  ; LDI $08
  ; STXD
  ; LDI $E3
  ; STXD
  ; LDI $4E
  ; STXD
  ; CALL P_MATH_004_080_INT_TO_BCD

; L_TEST_999_013_EXIT:
 
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_014
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_014:

  ; LDI $34
  ; STXD
  ; LDI $78
  ; STXD
  ; ;--
  ; LDI $78
  ; STXD
  ; LDI $34
  ; STXD

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_COMP_WORDS
  
  ; STXD
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $01
  ; TEXT 'TEST 014 RESULT: '
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; BYTE UART_NUL

; L_TEST_999_014_EXIT:
 
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_015
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_015:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_WORK_PG  ; STACK PTR
  ; BYTE $FF 
  
  ; ; PUSH LEFT
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $27
  ; STXD
  ; LDI $10
  ; STXD
  ; LDI MYB_TK_LIT_INTEGER
  ; STXD
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; ; PUSH RIGHT
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $01
  ; STXD
  ; LDI $F4
  ; STXD
  ; LDI MYB_TK_LIT_INTEGER
  ; STXD
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; CALL P_MATH_004_130_IDIV32
  
  ; LDI MYB_CF_OPERANDS_TOS_HL
  ; PLO R_INTR_WS1
  ; ;--
  ; LDA R_INTR_WS1
  ; STXD
  ; LDN R_INTR_WS1
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT 'TEST 015 OPERAND TOS: '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11  

; L_TEST_999_015_EXIT:
 
  ; RETN



  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_016
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_016:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_TEST_PG
  ; BYTE $FF 
  
  ; LOAD R11, $0000

  ; ; ZAP TEST STORAGE
  ; LDI MYB_INT_TEST_PG
  ; STXD
  ; LDI $00
  ; STXD
  ; STXD
  ; STXD
  ; LDI $FF
  ; STXD
  ; STXD
  ; CALL P_UTIL_003_800_ZAP_MEMORY
  
  ; ; SELECT UART BOARD
  ; SEX R_INTR_PC
  ; ;--
  ; OUT SYS_IO_SELECT
  ; BYTE UART_UARTBOARD  
  ; SEX R_INTR_PARM_STACK

  ; ; SEND TERMINAL CURSOR QUERY
  
; L_TEST_999_016_RTS1:
  ; BN3 L_TEST_999_016_RTS1  

  ; LDI $1B
  ; STR R_INTR_PARM_STACK
  ; OUT UART_IO_WRITE_BYTE
  ; DEC R_INTR_PARM_STACK  

; L_TEST_999_016_RTS2:
  ; BN3 L_TEST_999_016_RTS2

  ; LDI $5B
  ; STR R_INTR_PARM_STACK
  ; OUT UART_IO_WRITE_BYTE
  ; DEC R_INTR_PARM_STACK  

; L_TEST_999_016_RTS3:
  ; BN3 L_TEST_999_016_RTS3

  ; LDI '6'
  ; STR R_INTR_PARM_STACK
  ; OUT UART_IO_WRITE_BYTE
  ; DEC R_INTR_PARM_STACK  

; L_TEST_999_016_RTS4:
  ; BN3 L_TEST_999_016_RTS4

  ; LDI 'n'
  ; STR R_INTR_PARM_STACK
  ; OUT UART_IO_WRITE_BYTE
  ; DEC R_INTR_PARM_STACK  

  ; ; WAIT FOR AND ACCEPT/STORE RESPONSE
  
  ; SEX R11
 
; L_TEST_999_016_WFI1:
  ; BN2 L_TEST_999_016_WFI1

  ; INP UART_IO_READ_BYTE
  ; STR R11
  ; INC R11

  ; GHI R11
  ; XRI $01
  ; BNZ L_TEST_999_016_WFI1
  
  ; SEQ
  ; IDL
  
  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_017
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_017:

  ; CALL P_UART_002_130_GET_CUR_POS
  
  ; RETN


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_018
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_018:

  ; LDI $00
  ; STXD
  ; LDI $40
  ; STXD
  
  ; LDI $00
  ; STXD
  ; LDI $20
  ; STXD

  ; CALL P_MATH_004_018_DIV16
  
  ; CALL P_MATH_004_019_PUSH_QUOTIENT 
  
  ; IRX
  ; LDXA
  ; PLO R_INTR_TEMP
  ; LDX
  ; PHI R_INTR_TEMP
  
  ; GHI R_INTR_TEMP
  ; STXD
  ; GLO R_INTR_TEMP
  ; STXD
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT 'TEST 018 ANS: '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; RETN

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_019
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_019:
  
  ; LDI MYB_INT_CODE_PG
  ; STXD
  ; LDI HIGH(M_TEST_999_019_A)
  ; STXD
  ; LDI LOW(M_TEST_999_019_A)
  ; STXD
  
  ; CALL P_MATH_004_300_FP_PUSH

  ; LDI MYB_INT_CODE_PG
  ; STXD
  ; LDI HIGH(M_TEST_999_019_B)
  ; STXD
  ; LDI LOW(M_TEST_999_019_B)
  ; STXD

  ; CALL P_MATH_004_300_FP_PUSH

  ; CALL P_MATH_004_410_FP_DIV
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $04
  ; TEXT 'TEST 019 ANS: '
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD 
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; RETN

; M_TEST_999_019_A:
  ; BYTE $42, $76, $00, $00
; M_TEST_999_019_B:
  ; BYTE $41, $20, $00, $00


; ;FP_ADD: 1.5 + 1.25  = 2.75        A=0x3FC00000 B=0x3FA00000
; ;FP_SUB: 61.5 - 1.0  = 60.5        A=0x42760000 B=0x3F800000
; ;FP_MUL: π × π       = 9.8696...   A=0x40490FDB B=0x40490FDB
; ;FP_DIV: 61.5 / 10.0 = 6.15        A=0x42760000 B=0x41200000


; ;Test 2: A=0x40000000, B=0x40000000  Expected=0x00000000  (2.0 - 2.0 = 0.0)
; ;Test 3: A=0x3F800000, B=0x40000000  Expected=0xBF800000  (1.0 - 2.0 = -1.0)
; ;Test 4: A=0x42760000, B=0x3F800000  Expected=0x42740000  (61.5 - 1.0 = 60.5)
; ;Test 5: A=0xBF800000, B=0xBF800000  Expected=0x00000000  (-1.0 - (-1.0) = 0.0)

; ; Test 10: divide by zero
; ; A = 0x3F800000  (1.0)
; ; B = 0x00000000  (0.0)
; ; Expected = 0x7F800000  (+Infinity)

; ; Test 11: large / large
; ; A = 0x7F000000
; ; B = 0x01000000
; ; Expected = 0x7F800000  (overflow -> Infinity)

; ; Test 12: small / large
; ; A = 0x01000000
; ; B = 0x7F000000
; ; Expected = 0x00000000  (underflow -> Zero)
  
; ; Test 3: A=0x40000000, B=0x3F800000  Expected=0x40000000  (2.0 / 1.0)
; ; Test 4: A=0x40000000, B=0x40000000  Expected=0x3F800000  (2.0 / 2.0)
; ; Test 5: A=0x3F800000, B=0x40000000  Expected=0x3F000000  (1.0 / 2.0)
; ; Test 6: A=0x40490FDB, B=0x40000000  Expected=0x3FC90FDB  (π / 2.0)
; ; Test 7: A=0x42760000, B=0x41200000  Expected=0x40C4CCCD  (61.5 / 10.0)
; ; Test 8: A=0x3F800000, B=0x3F800000  Expected=0x3F800000  (1.0 / 1.0)
; ; Test 9: A=0xBF800000, B=0x3F800000  Expected=0xBF800000  (-1.0 / 1.0)  

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_020
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_020:
  
  ; LDI MYB_INT_CODE_PG
  ; STXD
  ; LDI HIGH(M_TEST_999_020_A)
  ; STXD
  ; LDI LOW(M_TEST_999_020_A)
  ; STXD
  
  ; CALL P_MATH_004_300_FP_PUSH

  ; CALL P_MATH_004_440_FP_TO_INT
  
  ; LDI MYB_CF_FP_ERR_CD
  ; PLO R_INTR_WS1
  ; ;--
  ; LDN R_INTR_WS1
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $05
  ; TEXT 'TEST 020 RESULT: '
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD 
  ; TEXT ' ERROR CD: '
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; RETN

; M_TEST_999_020_A:
  ; BYTE $4B, $00, $00, $00

; ; test 6
; ; Input = 0x4F000000  (2^31 = 2,147,483,648)
; ; Expected = 0x80000000
; ; Expected R15.1 = 0x00 (no overflow, fits in 32 bits)

; ; test 7
; ; Input = 0x50000000  (2^32 = 4,294,967,296, too large)
; ; Expected R15.1 = 0xFF (overflow)

; ; test 8
; ; Input = 0x4B000000  (2^23 = 8,388,608, unbiased exp = 23, no shift needed)
; ; Expected = 0x00800000

; ; test 1
; ; Input  = 0x3F800000  (1.0)
; ; Expected TOS = 0x00000001
; ; Expected R10.1 = 0x00 (positive)
; ; Expected R15.1 = 0x00 (no overflow)

; ; test 2
; ; Input  = 0x40000000  (2.0)
; ; Expected TOS = 0x00000002

; ; test 3
; ; Input  = 0x42760000  (61.5)
; ; Expected TOS = 0x0000003D

; ; test 4
; ; Input  = 0xC0400000  (-3.0)
; ; Expected TOS = 0x00000003
; ; Expected R10.1 = 0x01 (negative)

; ; test 5
; ; Input  = 0x3F000000  (0.5)
; ; Expected TOS = 0x00000000


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_021
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_021:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R10 + MYB_INT_CODE_PG
  ; BYTE $FF 
  
  ; LDI MYB_INT_CODE_PG
  ; STXD
  ; LDI HIGH(M_TEST_999_021_A)
  ; STXD
  ; LDI LOW(M_TEST_999_021_A)
  ; STXD
  
  ; CALL P_MATH_004_300_FP_PUSH
  
  ; LOAD R10, M_TEST_999_021_SIGN
  ; LDN R10
  ; PHI R10

  ; CALL P_MATH_004_450_FP_FROM_INT
  
  ; LDI MYB_CF_FP_ERR_CD
  ; PLO R_INTR_WS1
  ; ;--
  ; LDN R_INTR_WS1
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $05
  ; TEXT 'TEST 021 RESULT: '
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD 
  ; TEXT ' ERROR CD: '
  ; BYTE UART_ESC_BYTE
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  
  
  ; RETN

; M_TEST_999_021_A:
  ; BYTE $00, $00, $ff, $ff
; M_TEST_999_021_SIGN:
  ; BYTE $00

; ; Test 6: 0x00800000 (2^23 = 8388608) → 0x4B000000
; ; Test 7: 0x80000000 (2^31)           → 0x4F000000
; ; Test 8: 0x0000FFFF (65535)          → 0x477FFF00

; ; test 1
; ; Input  = 0x00000000, sign = 0x00
; ; Expected = 0x00000000

; ; test 2
; ; Input  = 0x00000001, sign = 0x00
; ; Expected = 0x3F800000

; ; test 3
; ; Input  = 0x00000002, sign = 0x00
; ; Expected = 0x40000000

; ; test 4
; ; Input  = 0x00000001, sign = 0x01
; ; Expected = 0xBF800000

; ; test 5
; ; Input  = 0x0000003D, sign = 0x00
; ; Expected = 0x42740000

  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_022
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; P_TEST_999_022:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R10 + MYB_INT_CODE_PG
  ; BYTE $FF 
  
  ; LDI MYB_INT_CODE_PG
  ; STXD
  ; LDI HIGH(M_TEST_999_022_A)
  ; STXD
  ; LDI LOW(M_TEST_999_022_A)
  ; STXD
  
  ; CALL P_MATH_004_300_FP_PUSH
  
  ; CALL P_MATH_004_380_FP_PRINT
  
  ; ; LDI MYB_CF_FP_ERR_CD
  ; ; PLO R_INTR_WS1
  ; ; ;--
  ; ; LDN R_INTR_WS1
  ; ; STXD
  ; ; ;--
  ; ; CALL P_UART_002_200_PRINTF
  ; ; BYTE $05
  ; ; TEXT 'TEST 022 RESULT: '
  ; ; BYTE UART_ESC_WORD
  ; ; BYTE UART_ESC_WORD 
  ; ; TEXT ' ERROR CD: '
  ; ; BYTE UART_ESC_BYTE
  ; ; WORD UART_CRLF
  ; ; WORD UART_CRLF
  ; ; WORD UART_CRLF
  ; ; WORD UART_CRLF
  ; ; WORD UART_CRLF
  ; ; BYTE UART_NUL  
  
  ; RETN

; M_TEST_999_022_A:
  ; BYTE $40, $49, $0f, $db


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_023
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_023_STACK            EQU R11

; P_TEST_999_023:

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
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  ; BYTE $FF 
  
  ; ; SET UP OPERAND STACK POINTER
  ; LDI MYB_CF_OPERANDS_TOS_HL
  ; PLO R_INTR_WS1
  ; ;--
  ; LDA R_INTR_WS1
  ; PHI R_TEST_999_023_STACK
  ; LDN R_INTR_WS1
  ; PLO R_TEST_999_023_STACK

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 023: BEGIN              '
  ; BYTE UART_NUL  
    
  ; ; PUSH 1 AS INTEGER 
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $01
  ; STXD
  ; ;--
  ; LDI MYB_TK_LIT_INTEGER
  ; STXD  
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 023: AFTER PUSH INT     '
  ; BYTE UART_NUL  


  ; ; Test 2: 1 + 64.0        = 65         
  ; ; Test 3: 1 + 99.0        = 100        
  ; ; Test 4: 1 + (-0.9)      = 0.1        
  ; ; Test 5: 1 + (-4.14159)  = -3.141592  ✓
  ; ; Test 6: 1 + 0.0         = 1          
  ; ; Test 7: 1 + 999999.0    = 1000000

  ; ; Test 2: float=0x42800000  (64.0)
  ; ; Test 3: float=0x42C60000  (99.0)
  ; ; Test 4: float=0xBF666666  (-0.9)
  ; ; Test 6: float=0x00000000  (0.0)
  ; ; Test 7: float=0x497423F0  (999999.0)

  ; ; Test 1: C08487ED -4.14159265
  

  ; ; PUSH 0x497423F0
  ; LDI $49
  ; STXD
  ; LDI $74
  ; STXD
  ; LDI $23
  ; STXD
  ; LDI $F0
  ; STXD
  ; ;--
  ; LDI MYB_TK_LIT_FLOAT
  ; STXD
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 023: AFTER PUSH FLOAT   '
  ; BYTE UART_NUL  
  
  ; CALL P_MATH_004_460_FP_PROMOTE
  ; BYTE MYB_MATH_PROMOTE_A

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 023: AFTER PROMOTE A    '
  ; BYTE UART_NUL  
 
  ; CALL P_MATH_004_420_FP_ADD

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 023: AFTER ADD          '
  ; BYTE UART_NUL  
  
  ; CALL P_MATH_004_380_FP_PRINT

  ; ; DUMMY CRLF
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; BYTE UART_NUL

  ; ; SET UP OPERAND STACK POINTER
  ; LDI MYB_CF_OPERANDS_TOS_HL
  ; PLO R_INTR_WS1
  ; ;--
  ; LDA R_INTR_WS1
  ; PHI R_TEST_999_023_STACK
  ; LDN R_INTR_WS1
  ; PLO R_TEST_999_023_STACK

  ; LDA R_TEST_999_023_STACK
  ; STXD
  ; LDN R_TEST_999_023_STACK
  ; STXD
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT 'ENDING TOS: '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  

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
  
  ; RETN



  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_024
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_024_STACK            EQU R11
; P_TEST_999_024_MATH1            EQU R12

; P_TEST_999_024:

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
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  ; BYTE MMU_ARG_R12 + MYB_INT_WORK_PG
  ; BYTE $FF 

  ; ; SET UP MATH AREA PTRS   
  ; LDI HIGH(MYB_IW_MATH)
  ; PHI P_TEST_999_024_MATH1
  
  ; ; SET UP OPERAND STACK POINTER
  ; LDI MYB_CF_OPERANDS_TOS_HL
  ; PLO R_INTR_WS1
  ; ;--
  ; LDA R_INTR_WS1
  ; PHI R_TEST_999_024_STACK
  ; LDN R_INTR_WS1
  ; PLO R_TEST_999_024_STACK

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 024: BEGIN              '
  ; BYTE UART_NUL  
  

  ; ; Test 2: 1 + 64.0         float=42800000  (should give D=01, sign=00)
  ; ; Test 4: 1 + (-0.9)       float=BF666666  (should give D=FF, sign=00)
  ; ; Test 5: 1 + (-4.14159265) float=C08487ED  (should give D=00, sign=01)  

  ; ; PUSH C08487ED -4.14159265
  ; LDI $c0
  ; STXD
  ; LDI $84
  ; STXD
  ; LDI $87
  ; STXD
  ; LDI $ed
  ; STXD
  ; ;--
  ; LDI MYB_TK_LIT_FLOAT
  ; STXD
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 024: AFTER PUSH FLOAT   '
  ; BYTE UART_NUL  
  
  ; CALL P_MATH_004_330_FP_PEEK

  ; LDI MYB_MATH_FP_SA1_SIGN
  ; PLO P_TEST_999_024_MATH1
  ; ;--
  ; LDA P_TEST_999_024_MATH1
  ; STXD
  ; LDA P_TEST_999_024_MATH1
  ; STXD
  ; LDA P_TEST_999_024_MATH1
  ; STXD
  ; LDA P_TEST_999_024_MATH1
  ; STXD
  ; LDA P_TEST_999_024_MATH1
  ; STXD
  ; LDA P_TEST_999_024_MATH1
  ; STXD
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $06
  ; TEXT 'TEST 024: SA_1: '
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL

  ; CALL P_MATH_004_441_FP_ADD_INT

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 024: AFTER 441 ADD INT  '
  ; BYTE UART_NUL  
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  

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
  
  ; RETN


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_025
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_025_STACK            EQU R11
; P_TEST_999_025_MATH1            EQU R12

; P_TEST_999_025:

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
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  ; BYTE MMU_ARG_R12 + MYB_INT_WORK_PG
  ; BYTE $FF 

  ; ; SET UP MATH AREA PTRS   
  ; LDI HIGH(MYB_IW_MATH)
  ; PHI P_TEST_999_025_MATH1
  
  ; ; SET UP OPERAND STACK POINTER
  ; LDI MYB_CF_OPERANDS_TOS_HL
  ; PLO R_INTR_WS1
  ; ;--
  ; LDA R_INTR_WS1
  ; PHI R_TEST_999_025_STACK
  ; LDN R_INTR_WS1
  ; PLO R_TEST_999_025_STACK

  ; GHI R_TEST_999_025_STACK
  ; STXD
  ; GLO R_TEST_999_025_STACK
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT 'TEST 025: BEGIN OPERAND TOS: '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL
  
  ; ; PUSH 1
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $00
  ; STXD
  ; LDI $01
  ; STXD
  ; ;--
  ; LDI MYB_TK_LIT_INTEGER
  ; STXD
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 025: AFTER PUSH INT     '
  ; BYTE UART_NUL

  ; ; PROMOTE INTEGER TO FLOAT
  ; CALL P_MATH_004_460_FP_PROMOTE
  ; BYTE MYB_MATH_PROMOTE_B

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 025: AFTER PROMOTE B    '
  ; BYTE UART_NUL
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  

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
  
  ; RETN


  ; ; --------------------------------------------------
  ; ; 
  ; ; P_TEST_999_026
  ; ; 
  ; ; 
  ; ;
  ; ; --------------------------------------------------

; R_TEST_999_026_STACK            EQU R11
; P_TEST_999_026_MATH1            EQU R12

; P_TEST_999_026:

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
  
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SET_PAGES
  ; BYTE MMU_ARG_R11 + MYB_INT_WORK_PG
  ; BYTE MMU_ARG_R12 + MYB_INT_WORK_PG
  ; BYTE $FF 

  ; ; SET UP MATH AREA PTRS   
  ; LDI HIGH(MYB_IW_MATH)
  ; PHI P_TEST_999_026_MATH1
  
  ; ; SET UP OPERAND STACK POINTER
  ; LDI MYB_CF_OPERANDS_TOS_HL
  ; PLO R_INTR_WS1
  ; ;--
  ; LDA R_INTR_WS1
  ; PHI R_TEST_999_026_STACK
  ; LDN R_INTR_WS1
  ; PLO R_TEST_999_026_STACK

  ; GHI R_TEST_999_026_STACK
  ; STXD
  ; GLO R_TEST_999_026_STACK
  ; STXD
  ; ;--
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $02
  ; TEXT 'TEST 026: BEGIN OPERAND TOS: '
  ; BYTE UART_ESC_WORD
  ; WORD UART_CRLF
  ; BYTE UART_NUL

  ; ; TEST 1: 64.0          FLOAT=42800000
  ; ; TEST 2: -0.9          FLOAT=BF666666
  ; ; TEST 3: -4.14159265   FLOAT=C08487ED
  
  ; ; PUSH C08487ED
  ; LDI $C0
  ; STXD
  ; LDI $84
  ; STXD
  ; LDI $87
  ; STXD
  ; LDI $ED
  ; STXD
  ; ;--
  ; LDI MYB_TK_LIT_FLOAT
  ; STXD
  ; ;--
  ; SEP R_INTR_FAST
  ; BYTE S_VARS_EXPR_PUSH
  ; BYTE MYB_ES_OPERAND

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 026: AFTER PUSH INT     '
  ; BYTE UART_NUL

  ; ; CONVERT FLOAT TO INTEGER
  ; CALL P_MATH_004_090_FP_TO_INT
  ; BYTE MYB_MATH_PROMOTE_B

  ; CALL P_UTIL_003_998_PRINT_2_OPERANDS
  ; TEXT 'TEST 026: AFTER FP_TO_INT    '
  ; BYTE UART_NUL
  
  ; CALL P_UART_002_200_PRINTF
  ; BYTE $00
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; WORD UART_CRLF
  ; BYTE UART_NUL  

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
  
  ; RETN
  
  ; --------------------------------------------------
  ; 
  ; P_TEST_999_027
  ; 
  ; 
  ;
  ; --------------------------------------------------

R_TEST_999_027_HEAP             EQU R11

P_TEST_999_027:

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
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R10_R14  
  
  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_DSTR_PG
  BYTE $FF 

  CALL P_STNG_007_010_HEAP_INIT
  
  LDI $00
  STXD
  LDI $01
  STXD
  LDI $05
  STXD
  CALL P_STNG_007_020_ALLOCATE
  IRX
  LDX
  LBNZ L_TEST_999_027_A1_ERR

L_TEXT_999_028_A1_OK:
  IRX
  LDXA
  PHI R_TEST_999_027_HEAP
  LDX
  PLO R_TEST_999_027_HEAP
  
  LDI 'H'
  STR R_TEST_999_027_HEAP
  INC R_TEST_999_027_HEAP
  LDI 'E'
  STR R_TEST_999_027_HEAP
  INC R_TEST_999_027_HEAP
  LDI 'L'
  STR R_TEST_999_027_HEAP
  INC R_TEST_999_027_HEAP
  LDI 'L'
  STR R_TEST_999_027_HEAP
  INC R_TEST_999_027_HEAP
  LDI 'O'
  STR R_TEST_999_027_HEAP

  LBR L_TEST_999_027_A1_ALL
  
L_TEST_999_027_A1_ERR:

  STXD
  CALL P_UART_002_200_PRINTF
  BYTE $01
  TEXT 'TEST 027 A1 RC: '
  BYTE UART_ESC_BYTE 
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_027_A1_ALL:
  
  CALL P_STNG_007_030_HEAP_DUMP
  
  CALL P_UART_002_200_PRINTF
  BYTE $00
  WORD UART_CRLF
  WORD UART_CRLF
  WORD UART_CRLF
  BYTE UART_NUL  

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
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R10_R14  
  
  RETN
  

  ; --------------------------------------------------
  ;
  ; P_TEST_999_028
  ;
  ; HEAP ALLOCATE TESTS:
  ;   A1  OWNER 0F00  LEN 05  FILL 'A'  -> OK, TEXT 0003
  ;   A2  OWNER 0F20  LEN 03  FILL 'B'  -> OK, TEXT 000B
  ;   A3  OWNER 0F40  LEN 04  FILL 'C'  -> OK, TEXT 0011
  ;   A4  OWNER 0F60  LEN 00            -> RC 02 (EMPTY)
  ;   A5  HEAP TOP FORCED TO FFF0
  ;       OWNER 0F80  LEN 14  FILL 'E'  -> RC 01 (NO ROOM)
  ;
  ; --------------------------------------------------

R_TEST_999_028_SAVE_TOP         EQU R13

P_TEST_999_028:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13

  CALL P_STNG_007_010_HEAP_INIT

  ;-- A1
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $05
  STXD
  LDI 'A'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  ;-- A2
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $03
  STXD
  LDI 'B'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  ;-- A3
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $04
  STXD
  LDI 'C'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  ;-- A4 (EMPTY)
  LDI $0F
  STXD
  LDI $60
  STXD
  LDI $00
  STXD
  LDI 'D'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  CALL P_STNG_007_030_HEAP_DUMP

  ;-- A5 (NO ROOM)
  ; SAVE REAL HEAP TOP, FORCE FFF0
  LDI MYB_CF_HEAP_TOP
  PLO R_INTR_WS1
  ;--
  LDA R_INTR_WS1
  PHI R_TEST_999_028_SAVE_TOP
  LDN R_INTR_WS1
  PLO R_TEST_999_028_SAVE_TOP
  ;--
  DEC R_INTR_WS1
  LDI $FF
  STR R_INTR_WS1
  INC R_INTR_WS1
  LDI $F0
  STR R_INTR_WS1
  ;--
  LDI $0F
  STXD
  LDI $80
  STXD
  LDI $14
  STXD
  LDI 'E'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  ; SHOW HEAP TOP (EXPECT FFF0, UNCHANGED)
  LDI MYB_CF_HEAP_TOP
  PLO R_INTR_WS1
  ;--
  LDA R_INTR_WS1
  STXD
  LDN R_INTR_WS1
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $02
  TEXT 'TEST 028 A5 HEAP TOP AFTER: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  ; RESTORE REAL HEAP TOP
  LDI MYB_CF_HEAP_TOP
  PLO R_INTR_WS1
  ;--
  GHI R_TEST_999_028_SAVE_TOP
  STR R_INTR_WS1
  INC R_INTR_WS1
  GLO R_TEST_999_028_SAVE_TOP
  STR R_INTR_WS1

  ; HEAP SHOULD MATCH THE FIRST DUMP
  CALL P_STNG_007_030_HEAP_DUMP

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_028_ALLOC_FILL
  ;
  ; PUSH ARGUMENTS:
  ;  OWNER WORD (H,L)
  ;  LENGTH BYTE
  ;  FILL CHARACTER BYTE
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; ALLOCATES, FILLS THE TEXT WITH THE
  ; CHARACTER, AND PRINTS THE RESULT.
  ;
  ; --------------------------------------------------

R_TEST_999_028_HEAP             EQU R11   ; TEXT POINTER (PAGE 7)
R_TEST_999_028_LEN_FILL         EQU R12   ; .0 = LENGTH, .1 = FILL / RC
R_TEST_999_028_OWNER            EQU R13

P_TEST_999_028_ALLOC_FILL:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13

  ; POP ARGS: FILL, LENGTH, OWNER.0, OWNER.1
  IRX
  LDXA
  PHI R_TEST_999_028_LEN_FILL       ; FILL
  LDXA
  PLO R_TEST_999_028_LEN_FILL       ; LENGTH
  LDXA
  PLO R_TEST_999_028_OWNER          ; OWNER.0
  LDX
  PHI R_TEST_999_028_OWNER          ; OWNER.1

  ; ALLOCATE (OWNER H, OWNER L, LENGTH)
  GHI R_TEST_999_028_OWNER
  STXD
  GLO R_TEST_999_028_OWNER
  STXD
  GLO R_TEST_999_028_LEN_FILL
  STXD
  ;--
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  LBNZ L_TEST_999_028_ERR
  ;--
  IRX
  LDXA
  PHI R_TEST_999_028_HEAP           ; TEXT ADDR.1
  LDX
  PLO R_TEST_999_028_HEAP           ; TEXT ADDR.0

  ; REPORT OK
  GHI R_TEST_999_028_OWNER
  STXD
  GLO R_TEST_999_028_OWNER
  STXD
  GLO R_TEST_999_028_LEN_FILL
  STXD
  GHI R_TEST_999_028_HEAP
  STXD
  GLO R_TEST_999_028_HEAP
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $05
  TEXT 'TEST 028 OWNER: '
  BYTE UART_ESC_WORD
  TEXT ' LEN: '
  BYTE UART_ESC_BYTE
  TEXT ' RC: 00 TEXT: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  ; FILL THE TEXT
  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_DSTR_PG
  BYTE $FF

L_TEST_999_028_FILL:
  GHI R_TEST_999_028_LEN_FILL       ; FILL CHAR
  STR R_TEST_999_028_HEAP
  INC R_TEST_999_028_HEAP
  ;--
  GLO R_TEST_999_028_LEN_FILL
  SMI $01
  PLO R_TEST_999_028_LEN_FILL
  LBNZ L_TEST_999_028_FILL

  LBR L_TEST_999_028_EXIT

L_TEST_999_028_ERR:

  ; D = RC, KEEP IT WHILE PUSHING THE REST
  PHI R_TEST_999_028_LEN_FILL
  ;--
  GHI R_TEST_999_028_OWNER
  STXD
  GLO R_TEST_999_028_OWNER
  STXD
  GLO R_TEST_999_028_LEN_FILL
  STXD
  GHI R_TEST_999_028_LEN_FILL       ; RC
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $04
  TEXT 'TEST 028 OWNER: '
  BYTE UART_ESC_WORD
  TEXT ' LEN: '
  BYTE UART_ESC_BYTE
  TEXT ' RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_028_EXIT:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_029
  ;
  ; HEAP FREE TESTS:
  ;   SETUP: A (0003,LEN 5) B (000B,LEN 3) C (0011,LEN 4)
  ;   F1  FREE 000B  -> RC 00, BLOCK 0008 FREE
  ;   F2  FREE 000B  -> RC 03 (ALREADY FREE)
  ;   F3  FREE 0000  -> RC 02 (EMPTY)
  ;   HEAP TOP MUST STAY 0015
  ;
  ; --------------------------------------------------

P_TEST_999_029:

  CALL P_STNG_007_010_HEAP_INIT

  ;-- SETUP: THREE BLOCKS
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $05
  STXD
  LDI 'A'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $03
  STXD
  LDI 'B'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $04
  STXD
  LDI 'C'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  CALL P_STNG_007_030_HEAP_DUMP

  ;-- F1: FREE B
  LDI $00
  STXD
  LDI $0B
  STXD
  CALL P_TEST_999_029_FREE

  CALL P_STNG_007_030_HEAP_DUMP

  ;-- F2: FREE B AGAIN
  LDI $00
  STXD
  LDI $0B
  STXD
  CALL P_TEST_999_029_FREE

  ;-- F3: FREE EMPTY
  LDI $00
  STXD
  STXD                              ; D STILL 00
  CALL P_TEST_999_029_FREE

  CALL P_STNG_007_030_HEAP_DUMP

  ; HEAP TOP MUST STILL BE 0015
  LDI MYB_CF_HEAP_TOP
  PLO R_INTR_WS1
  ;--
  LDA R_INTR_WS1
  STXD
  LDN R_INTR_WS1
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $02
  TEXT 'TEST 029 HEAP TOP: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_029_FREE
  ;
  ; PUSH ARGUMENTS:
  ;  TEXT ADDRESS WORD (H,L)
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; CALLS FREEBLOK AND PRINTS THE RC.
  ;
  ; --------------------------------------------------

R_TEST_999_029_RC               EQU R12   ; .0 = RC
R_TEST_999_029_ADDR             EQU R13

P_TEST_999_029_FREE:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  ; POP ARGS: ADDR.0, ADDR.1
  IRX
  LDXA
  PLO R_TEST_999_029_ADDR           ; ADDR.0
  LDX
  PHI R_TEST_999_029_ADDR           ; ADDR.1

  ; FREE (TEXT ADDR H, L)
  GHI R_TEST_999_029_ADDR
  STXD
  GLO R_TEST_999_029_ADDR
  STXD
  ;--
  CALL P_STNG_007_040_FREE_BLOCK
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  PLO R_TEST_999_029_RC

  ; REPORT
  GHI R_TEST_999_029_ADDR
  STXD
  GLO R_TEST_999_029_ADDR
  STXD
  GLO R_TEST_999_029_RC
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $03
  TEXT 'TEST 029 FREE TEXT: '
  BYTE UART_ESC_WORD
  TEXT ' RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN
  
  ; --------------------------------------------------
  ;
  ; P_TEST_999_030
  ;
  ; HEAP SET OWNER TESTS:
  ;   SETUP: A (0003,LEN 5) B (000B,LEN 3) C (0011,LEN 4)
  ;   S1  SETOWNER 0011 -> 0F60     RC 00, BLOCK 000E OWNER 0F60
  ;   S2  FREE 000B, SETOWNER 000B -> 0F80
  ;                                 RC 03, BLOCK 0008 STILL FREE
  ;   S3  SETOWNER 0000 -> 0F80     RC 02 (EMPTY)
  ;
  ; --------------------------------------------------

P_TEST_999_030:

  CALL P_STNG_007_010_HEAP_INIT

  ;-- SETUP: THREE BLOCKS
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $05
  STXD
  LDI 'A'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $03
  STXD
  LDI 'B'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $04
  STXD
  LDI 'C'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  CALL P_STNG_007_030_HEAP_DUMP

  ;-- S1: C -> NEW OWNER 0F60
  LDI $00
  STXD
  LDI $11
  STXD
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_030_SETOWN

  CALL P_STNG_007_030_HEAP_DUMP

  ;-- S2: FREE B, THEN TRY TO GIVE IT AN OWNER
  LDI $00
  STXD
  LDI $0B
  STXD
  CALL P_TEST_999_029_FREE
  ;--
  LDI $00
  STXD
  LDI $0B
  STXD
  LDI $0F
  STXD
  LDI $80
  STXD
  CALL P_TEST_999_030_SETOWN

  ;-- S3: EMPTY STRING
  LDI $00
  STXD
  STXD                              ; D STILL 00
  LDI $0F
  STXD
  LDI $80
  STXD
  CALL P_TEST_999_030_SETOWN

  CALL P_STNG_007_030_HEAP_DUMP

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_030_SETOWN
  ;
  ; PUSH ARGUMENTS:
  ;  TEXT ADDRESS WORD (H,L)
  ;  NEW OWNER WORD (H,L)
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; CALLS SETOWNER AND PRINTS THE RC.
  ;
  ; --------------------------------------------------

R_TEST_999_030_RC               EQU R11   ; .0 = RC
R_TEST_999_030_OWNER            EQU R12
R_TEST_999_030_ADDR             EQU R13

P_TEST_999_030_SETOWN:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  ; POP ARGS: OWNER.0, OWNER.1, ADDR.0, ADDR.1
  IRX
  LDXA
  PLO R_TEST_999_030_OWNER          ; OWNER.0
  LDXA
  PHI R_TEST_999_030_OWNER          ; OWNER.1
  LDXA
  PLO R_TEST_999_030_ADDR           ; ADDR.0
  LDX
  PHI R_TEST_999_030_ADDR           ; ADDR.1

  ; SETOWNER (TEXT H, TEXT L, OWNER H, OWNER L)
  GHI R_TEST_999_030_ADDR
  STXD
  GLO R_TEST_999_030_ADDR
  STXD
  GHI R_TEST_999_030_OWNER
  STXD
  GLO R_TEST_999_030_OWNER
  STXD
  ;--
  CALL P_STNG_007_050_SET_OWNER
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  PLO R_TEST_999_030_RC

  ; REPORT
  GHI R_TEST_999_030_ADDR
  STXD
  GLO R_TEST_999_030_ADDR
  STXD
  GHI R_TEST_999_030_OWNER
  STXD
  GLO R_TEST_999_030_OWNER
  STXD
  GLO R_TEST_999_030_RC
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $05
  TEXT 'TEST 030 SETOWNER TEXT: '
  BYTE UART_ESC_WORD
  TEXT ' OWNER: '
  BYTE UART_ESC_WORD
  TEXT ' RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN
  
  ; --------------------------------------------------
  ;
  ; P_TEST_999_031
  ;
  ; HEAP PACK TESTS:
  ;   SETUP (OWNER CELLS IN PAGE 6 POINT AT THEIR TEXT):
  ;     A 0F00 LEN 5 BLK 0000 TEXT 0003
  ;     B 0F20 LEN 3 BLK 0008 TEXT 000B
  ;     C 0F40 LEN 4 BLK 000E TEXT 0011
  ;     D 0F60 LEN 2 BLK 0015 TEXT 0018   TOP 001A
  ;   P1  FREE B, PACK  -> C, D MOVE DOWN    REC 0006
  ;   P2  FREE A, PACK  -> FIRST BLOCK FREE  REC 0008
  ;   P3  FREE D, PACK  -> LAST BLOCK FREE   REC 0005
  ;   P4  PACK          -> NOTHING FREE      REC 0000
  ;
  ; --------------------------------------------------

P_TEST_999_031:

  CALL P_STNG_007_010_HEAP_INIT

  ;-- SETUP: FOUR BLOCKS
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $05
  STXD
  LDI 'A'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $03
  STXD
  LDI 'B'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $04
  STXD
  LDI 'C'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL
  ;--
  LDI $0F
  STXD
  LDI $60
  STXD
  LDI $02
  STXD
  LDI 'D'
  STXD
  CALL P_TEST_999_028_ALLOC_FILL

  ;-- SETUP: OWNER CELLS (OWNER, TEXT, LEN)
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $00
  STXD
  LDI $03
  STXD
  LDI $05
  STXD
  CALL P_TEST_999_031_SET_CELL
  ;--
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $00
  STXD
  LDI $0B
  STXD
  LDI $03
  STXD
  CALL P_TEST_999_031_SET_CELL
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $00
  STXD
  LDI $11
  STXD
  LDI $04
  STXD
  CALL P_TEST_999_031_SET_CELL
  ;--
  LDI $0F
  STXD
  LDI $60
  STXD
  LDI $00
  STXD
  LDI $18
  STXD
  LDI $02
  STXD
  CALL P_TEST_999_031_SET_CELL

  CALL P_STNG_007_030_HEAP_DUMP
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  LDI $0F
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  LDI $0F
  STXD
  LDI $40
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_031_SHOW_CELL

  ;-- P1: FREE B (MIDDLE), PACK
  LDI $00
  STXD
  LDI $0B
  STXD
  CALL P_TEST_999_029_FREE
  ;--
  CALL P_TEST_999_031_PACK
  CALL P_STNG_007_030_HEAP_DUMP
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  LDI $0F
  STXD
  LDI $40
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_031_SHOW_CELL

  ;-- P2: FREE A (FIRST), PACK
  LDI $00
  STXD
  LDI $03
  STXD
  CALL P_TEST_999_029_FREE
  ;--
  CALL P_TEST_999_031_PACK
  CALL P_STNG_007_030_HEAP_DUMP
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_031_SHOW_CELL

  ;-- P3: FREE D (LAST, NOW AT TEXT 000A), PACK
  LDI $00
  STXD
  LDI $0A
  STXD
  CALL P_TEST_999_029_FREE
  ;--
  CALL P_TEST_999_031_PACK
  CALL P_STNG_007_030_HEAP_DUMP
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  CALL P_TEST_999_031_SHOW_CELL

  ;-- P4: NOTHING FREE, PACK
  CALL P_TEST_999_031_PACK
  CALL P_STNG_007_030_HEAP_DUMP

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_031_SET_CELL
  ;
  ; PUSH ARGUMENTS:
  ;  OWNER CELL WORD (H,L)
  ;  TEXT ADDRESS WORD (H,L)
  ;  LENGTH BYTE
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; WRITES ADDR_P / ADDR_H / ADDR_L / LENGTH
  ; INTO THE OWNER CELL, LIKE A STRING CELL.
  ;
  ; --------------------------------------------------

R_TEST_999_031_CELL             EQU R11   ; PAGE 6
R_TEST_999_031_TEXT             EQU R12
R_TEST_999_031_LEN              EQU R13   ; .0 = LENGTH

P_TEST_999_031_SET_CELL:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_VARS_PG
  BYTE $FF

  ; POP ARGS: LEN, TEXT.0, TEXT.1, OWNER.0, OWNER.1
  IRX
  LDXA
  PLO R_TEST_999_031_LEN
  LDXA
  PLO R_TEST_999_031_TEXT
  LDXA
  PHI R_TEST_999_031_TEXT
  LDXA
  PLO R_TEST_999_031_CELL
  LDX
  PHI R_TEST_999_031_CELL

  ; POINT AT +$14 (NO CARRY: CELLS ARE $20 ALIGNED)
  GLO R_TEST_999_031_CELL
  ADI VARS_CELL_ADDR_P
  PLO R_TEST_999_031_CELL

  LDI MYB_USR_DSTR_PG               ; +$14 ADDR_P
  STR R_TEST_999_031_CELL
  INC R_TEST_999_031_CELL
  GHI R_TEST_999_031_TEXT           ; +$15 ADDR_H
  STR R_TEST_999_031_CELL
  INC R_TEST_999_031_CELL
  GLO R_TEST_999_031_TEXT           ; +$16 ADDR_L
  STR R_TEST_999_031_CELL
  INC R_TEST_999_031_CELL
  LDI $00                           ; +$17 LENGTH_H
  STR R_TEST_999_031_CELL
  INC R_TEST_999_031_CELL
  GLO R_TEST_999_031_LEN            ; +$18 LENGTH_L
  STR R_TEST_999_031_CELL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_031_SHOW_CELL
  ;
  ; PUSH ARGUMENTS:
  ;  OWNER CELL WORD (H,L)
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; PRINTS THE CELL'S PAGE, TEXT ADDRESS, LENGTH.
  ;
  ; --------------------------------------------------

P_TEST_999_031_SHOW_CELL:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_VARS_PG
  BYTE $FF

  ; POP ARGS: OWNER.0, OWNER.1  (KEEP A COPY IN R13)
  IRX
  LDXA
  PLO R_TEST_999_031_CELL
  PLO R13
  LDX
  PHI R_TEST_999_031_CELL
  PHI R13

  GLO R_TEST_999_031_CELL
  ADI VARS_CELL_ADDR_P
  PLO R_TEST_999_031_CELL

  ; PUSH IN PRINT ORDER: OWNER, PAGE, TEXT, LEN
  GHI R13
  STXD
  GLO R13
  STXD
  ;--
  LDA R_TEST_999_031_CELL           ; +$14 ADDR_P
  STXD
  LDA R_TEST_999_031_CELL           ; +$15 ADDR_H
  STXD
  LDA R_TEST_999_031_CELL           ; +$16 ADDR_L
  STXD
  INC R_TEST_999_031_CELL           ; SKIP +$17
  LDN R_TEST_999_031_CELL           ; +$18 LENGTH_L
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $06
  TEXT 'TEST 031 CELL '
  BYTE UART_ESC_WORD
  TEXT ' PAGE: '
  BYTE UART_ESC_BYTE
  TEXT ' TEXT: '
  BYTE UART_ESC_WORD
  TEXT ' LEN: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_031_PACK
  ;
  ; PUSH ARGUMENTS:
  ;  NONE
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; CALLS HEAPPACK, PRINTS RC, BYTES RECOVERED
  ; AND THE NEW HEAP TOP.
  ;
  ; --------------------------------------------------

R_TEST_999_031_REC              EQU R12

P_TEST_999_031_PACK:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R12  

  CALL P_STNG_007_060_HEAP_PACK
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  LBNZ L_TEST_999_031_PACK_ERR
  ;--
  IRX
  LDXA
  PHI R_TEST_999_031_REC            ; RECOVERED.1
  LDX
  PLO R_TEST_999_031_REC            ; RECOVERED.0

  ; PUSH RECOVERED, THEN HEAP TOP
  GHI R_TEST_999_031_REC
  STXD
  GLO R_TEST_999_031_REC
  STXD
  ;--
  LDI MYB_CF_HEAP_TOP
  PLO R_INTR_WS1
  LDA R_INTR_WS1
  STXD
  LDN R_INTR_WS1
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $04
  TEXT 'TEST 031 PACK RC: 00 RECOVERED: '
  BYTE UART_ESC_WORD
  TEXT ' HEAP TOP: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  LBR L_TEST_999_031_PACK_EXIT

L_TEST_999_031_PACK_ERR:

  STXD                              ; RC
  CALL P_UART_002_200_PRINTF
  BYTE $01
  TEXT 'TEST 031 PACK RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_031_PACK_EXIT:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R12

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_032
  ;
  ; ALLOCPAK TESTS (HEAP NEARLY FULL):
  ;   FILL: 253 x LEN 255 + 1 x LEN 222 (OWNER 0FE0)
  ;         -> HEAP TOP FFDB
  ;   A 0F00 LEN 5  TEXT FFDE
  ;   B 0F20 LEN 3  TEXT FFE6
  ;   C 0F40 LEN 4  TEXT FFEC         -> HEAP TOP FFF0
  ;   T1  LEN 0                       -> RC 02 EMPTY
  ;   T2  LEN 12 FITS, NO PACK        -> RC 00 FFF3, TOP FFFF
  ;   T3  LEN 1, NOTHING TO RECOVER   -> RC 01, TOP FFFF
  ;   T4  FREE B, LEN 4               -> PACK RECOVERS 6,
  ;                                      STILL NO ROOM, RC 01
  ;   T5  FREE C, LEN 9               -> PACK RECOVERS 7,
  ;                                      RETRY FITS, RC 00
  ;
  ; --------------------------------------------------

R_TEST_999_032_COUNT            EQU R13

P_TEST_999_032:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13

  CALL P_STNG_007_010_HEAP_INIT

  ;-- FILL: 253 BLOCKS OF LEN 255
  LDI 253
  PLO R_TEST_999_032_COUNT

L_TEST_999_032_FILL:
  LDI $0F
  STXD
  LDI $E0
  STXD
  LDI $FF
  STXD
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  LBNZ L_TEST_999_032_FILL_ERR
  IRX                               ; DISCARD TEXT ADDR.1
  IRX                               ; DISCARD TEXT ADDR.0
  ;--
  DEC R_TEST_999_032_COUNT
  GLO R_TEST_999_032_COUNT
  LBNZ L_TEST_999_032_FILL

  ;-- ONE BLOCK OF LEN 222 -> TOP FFDB
  LDI $0F
  STXD
  LDI $E0
  STXD
  LDI 222
  STXD
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX
  LBNZ L_TEST_999_032_FILL_ERR
  IRX
  IRX

  CALL P_TEST_999_032_TOP           ; EXPECT FFDB

  ;-- A, B, C
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $05
  STXD
  LDI 'A'
  STXD
  CALL P_TEST_999_032_ALLOC
  ;--
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $03
  STXD
  LDI 'B'
  STXD
  CALL P_TEST_999_032_ALLOC
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $04
  STXD
  LDI 'C'
  STXD
  CALL P_TEST_999_032_ALLOC

  CALL P_TEST_999_032_TOP           ; EXPECT FFF0

  ;-- T1: EMPTY
  LDI $0F
  STXD
  LDI $60
  STXD
  LDI $00
  STXD
  LDI 'D'
  STXD
  CALL P_TEST_999_032_ALLOC

  ;-- T2: LEN 12 FITS EXACTLY
  LDI $0F
  STXD
  LDI $60
  STXD
  LDI 12
  STXD
  LDI 'D'
  STXD
  CALL P_TEST_999_032_ALLOC
  CALL P_TEST_999_032_TOP           ; EXPECT FFFF

  ;-- T3: NOTHING FREE TO RECOVER
  LDI $0F
  STXD
  LDI $80
  STXD
  LDI $01
  STXD
  LDI 'E'
  STXD
  CALL P_TEST_999_032_ALLOC
  CALL P_TEST_999_032_TOP           ; EXPECT FFFF

  ;-- T4: FREE B, PACK NOT ENOUGH
  LDI $FF
  STXD
  LDI $E6
  STXD
  CALL P_TEST_999_029_FREE
  ;--
  LDI $0F
  STXD
  LDI $80
  STXD
  LDI $04
  STXD
  LDI 'E'
  STXD
  CALL P_TEST_999_032_ALLOC
  CALL P_TEST_999_032_TOP           ; EXPECT FFF9
  ;--
  LDI $0F
  STXD
  LDI $40
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; C -> FFE6
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; D -> FFED

  ;-- T5: FREE C (NOW AT FFE6), PACK THEN FITS
  LDI $FF
  STXD
  LDI $E6
  STXD
  CALL P_TEST_999_029_FREE
  ;--
  LDI $0F
  STXD
  LDI $80
  STXD
  LDI $09
  STXD
  LDI 'E'
  STXD
  CALL P_TEST_999_032_ALLOC
  CALL P_TEST_999_032_TOP           ; EXPECT FFFE
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; A -> FFDE
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; D -> FFE6
  LDI $0F
  STXD
  LDI $80
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; E -> FFF5

  CALL P_STNG_007_030_HEAP_DUMP
  
  LBR L_TEST_999_032_EXIT

L_TEST_999_032_FILL_ERR:

  STXD                              ; RC
  CALL P_UART_002_200_PRINTF
  BYTE $01
  TEXT 'TEST 032 FILL FAILED RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_032_EXIT:

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_032_TOP
  ;
  ; PRINTS THE CURRENT HEAP TOP.
  ;
  ; --------------------------------------------------

P_TEST_999_032_TOP:

  LDI MYB_CF_HEAP_TOP
  PLO R_INTR_WS1
  ;--
  LDA R_INTR_WS1
  STXD
  LDN R_INTR_WS1
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $02
  TEXT 'TEST 032 HEAP TOP: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_032_ALLOC
  ;
  ; PUSH ARGUMENTS:
  ;  OWNER WORD (H,L)
  ;  LENGTH BYTE
  ;  FILL CHARACTER BYTE
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; CALLS ALLOCPAK. ON OK: POINTS THE OWNER CELL
  ; AT THE TEXT (SO PACK CAN MOVE IT), FILLS THE
  ; TEXT, AND PRINTS THE RESULT.
  ;
  ; --------------------------------------------------

R_TEST_999_032_HEAP             EQU R11   ; TEXT POINTER (PAGE 7)
R_TEST_999_032_LEN_FILL         EQU R12   ; .0 = LENGTH, .1 = FILL / RC
R_TEST_999_032_OWNER            EQU R13

P_TEST_999_032_ALLOC:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  ; POP ARGS: FILL, LENGTH, OWNER.0, OWNER.1
  IRX
  LDXA
  PHI R_TEST_999_032_LEN_FILL       ; FILL
  LDXA
  PLO R_TEST_999_032_LEN_FILL       ; LENGTH
  LDXA
  PLO R_TEST_999_032_OWNER          ; OWNER.0
  LDX
  PHI R_TEST_999_032_OWNER          ; OWNER.1

  ; ALLOCPAK (OWNER H, OWNER L, LENGTH)
  GHI R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_LEN_FILL
  STXD
  ;--
  CALL P_STNG_007_070_ALLOC_PACK
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  LBNZ L_TEST_999_032_ERR
  ;--
  IRX
  LDXA
  PHI R_TEST_999_032_HEAP           ; TEXT ADDR.1
  LDX
  PLO R_TEST_999_032_HEAP           ; TEXT ADDR.0

  ; REPORT OK
  GHI R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_LEN_FILL
  STXD
  GHI R_TEST_999_032_HEAP
  STXD
  GLO R_TEST_999_032_HEAP
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $05
  TEXT 'TEST 032 OWNER: '
  BYTE UART_ESC_WORD
  TEXT ' LEN: '
  BYTE UART_ESC_BYTE
  TEXT ' RC: 00 TEXT: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  ; POINT THE OWNER CELL AT THE TEXT
  GHI R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_OWNER
  STXD
  GHI R_TEST_999_032_HEAP
  STXD
  GLO R_TEST_999_032_HEAP
  STXD
  GLO R_TEST_999_032_LEN_FILL
  STXD
  CALL P_TEST_999_031_SET_CELL

  ; FILL THE TEXT (RE-MAP R11 AFTER THE CALLS)
  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_DSTR_PG
  BYTE $FF

L_TEST_999_032_FILL_TEXT:
  GHI R_TEST_999_032_LEN_FILL
  STR R_TEST_999_032_HEAP
  INC R_TEST_999_032_HEAP
  ;--
  GLO R_TEST_999_032_LEN_FILL
  SMI $01
  PLO R_TEST_999_032_LEN_FILL
  LBNZ L_TEST_999_032_FILL_TEXT

  LBR L_TEST_999_032_ALLOC_EXIT

L_TEST_999_032_ERR:

  PHI R_TEST_999_032_LEN_FILL       ; KEEP RC
  ;--
  GHI R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_OWNER
  STXD
  GLO R_TEST_999_032_LEN_FILL
  STXD
  GHI R_TEST_999_032_LEN_FILL       ; RC
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $04
  TEXT 'TEST 032 OWNER: '
  BYTE UART_ESC_WORD
  TEXT ' LEN: '
  BYTE UART_ESC_BYTE
  TEXT ' RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_032_ALLOC_EXIT:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN
  
  ; --------------------------------------------------
  ;
  ; P_TEST_999_033
  ;
  ; CHECK6 / ENSURE_SPACE BOUNDARY:
  ;   FILL: 253 x LEN 255 + 1 x LEN 227 (OWNER 0FE0)
  ;         -> HEAP TOP FFE0, FREE = FFFF-FFE0 = 001F
  ;   E1  ENSURE 001E  -> RC 00
  ;   E2  ENSURE 001F  -> RC 00 (EXACT FIT)
  ;   E3  ENSURE 0020  -> RC 01 (PACK RECOVERS 0)
  ;   HEAP TOP MUST STILL BE FFE0 AFTERWARDS
  ;
  ; THEN, BY HAND:
  ;   10 PRINT "ABCDEFGHIJKLMNOPQRSTUVWXYZ123"  (29) -> REJECTED
  ;   10 PRINT "ABCDEFGHIJKLMNOPQRSTUVWXYZ12"   (28) -> ACCEPTED
  ;
  ; --------------------------------------------------

R_TEST_999_033_COUNT            EQU R13

P_TEST_999_033:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13

  CALL P_STNG_007_010_HEAP_INIT

  ;-- FILL: 253 BLOCKS OF LEN 255
  LDI 253
  PLO R_TEST_999_033_COUNT

L_TEST_999_033_FILL:
  LDI $0F
  STXD
  LDI $E0
  STXD
  LDI $FF
  STXD
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  LBNZ L_TEST_999_033_FILL_ERR
  IRX                               ; DISCARD TEXT ADDR.1
  IRX                               ; DISCARD TEXT ADDR.0
  ;--
  DEC R_TEST_999_033_COUNT
  GLO R_TEST_999_033_COUNT
  LBNZ L_TEST_999_033_FILL

  ;-- ONE BLOCK OF LEN 227 -> TOP FFE0
  LDI $0F
  STXD
  LDI $E0
  STXD
  LDI 227
  STXD
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX
  LBNZ L_TEST_999_033_FILL_ERR
  IRX
  IRX

  CALL P_TEST_999_032_TOP           ; EXPECT FFE0

  ;-- E1: ONE BYTE UNDER
  LDI $00
  STXD
  LDI $1E
  STXD
  CALL P_TEST_999_033_ENSURE

  ;-- E2: EXACT FIT
  LDI $00
  STXD
  LDI $1F
  STXD
  CALL P_TEST_999_033_ENSURE

  ;-- E3: ONE BYTE OVER (PACKS, RECOVERS 0)
  LDI $00
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_033_ENSURE

  CALL P_TEST_999_032_TOP           ; EXPECT FFE0 (UNCHANGED)

  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT 'TEST 033 READY: ENTER THE 29 CHAR LINE, THEN THE 28 CHAR LINE'
  WORD UART_CRLF
  BYTE UART_NUL

  LBR L_TEST_999_033_EXIT

L_TEST_999_033_FILL_ERR:

  STXD                              ; RC
  CALL P_UART_002_200_PRINTF
  BYTE $01
  TEXT 'TEST 033 FILL FAILED RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_033_EXIT:

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_033_ENSURE
  ;
  ; PUSH ARGUMENTS:
  ;  BYTES NEEDED WORD (H,L)
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; CALLS ENSURE_SPACE AND PRINTS THE RC.
  ;
  ; --------------------------------------------------

R_TEST_999_033_BYTES            EQU R12
R_TEST_999_033_RC               EQU R13   ; .0 = RC

P_TEST_999_033_ENSURE:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  ; POP ARGS: BYTES.0, BYTES.1
  IRX
  LDXA
  PLO R_TEST_999_033_BYTES
  LDX
  PHI R_TEST_999_033_BYTES

  ; ENSURE_SPACE (BYTES H, L)
  GHI R_TEST_999_033_BYTES
  STXD
  GLO R_TEST_999_033_BYTES
  STXD
  ;--
  CALL P_STNG_007_090_ENSURE_SPACE
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  PLO R_TEST_999_033_RC

  ; REPORT
  GHI R_TEST_999_033_BYTES
  STXD
  GLO R_TEST_999_033_BYTES
  STXD
  GLO R_TEST_999_033_RC
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $03
  TEXT 'TEST 033 ENSURE BYTES: '
  BYTE UART_ESC_WORD
  TEXT ' RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN
  
  
  ; --------------------------------------------------
  ;
  ; P_TEST_999_034
  ;
  ; ASSIGN TESTS (D = 0F00, S1 = 0F20, S2 = 0F40, SE = 0F60):
  ;   SETUP  S1 = "HHHHH" (TEXT 0003), S2 = "II" (TEXT 000B)
  ;   A1  D <- S1   EMPTY D GETS A COPY      D = 07-0010 LEN 5
  ;   A2  D <- S2   OLD BLOCK FREED          D = 07-0018 LEN 2
  ;   A3  D <- SE   D EMPTIED, BLOCK FREED   D = 00-0000 LEN 0
  ;   A4  D <- S1, THEN D <- D (SELF)        D = 07-0025 LEN 5
  ;
  ; --------------------------------------------------

P_TEST_999_034:

  CALL P_STNG_007_010_HEAP_INIT

  ;-- SETUP: S1 = 5 x 'H'
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $05
  STXD
  LDI 'H'
  STXD
  CALL P_TEST_999_032_ALLOC

  ;-- SETUP: S2 = 2 x 'I'
  LDI $0F
  STXD
  LDI $40
  STXD
  LDI $02
  STXD
  LDI 'I'
  STXD
  CALL P_TEST_999_032_ALLOC

  CALL P_STNG_007_030_HEAP_DUMP

  ;-- A1: D <- S1
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $0F
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_034_ASSIGN
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL

  ;-- A2: D <- S2
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $0F
  STXD
  LDI $40
  STXD
  CALL P_TEST_999_034_ASSIGN
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  CALL P_STNG_007_030_HEAP_DUMP

  ;-- A3: D <- SE (EMPTY)
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $0F
  STXD
  LDI $60
  STXD
  CALL P_TEST_999_034_ASSIGN
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  CALL P_STNG_007_030_HEAP_DUMP

  ;-- A4: D <- S1, THEN D <- D
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $0F
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_034_ASSIGN
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_034_ASSIGN
  ;--
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL
  CALL P_STNG_007_030_HEAP_DUMP

  RETN

  ; --------------------------------------------------
  ;
  ; P_TEST_999_034_ASSIGN
  ;
  ; PUSH ARGUMENTS:
  ;  DESTINATION CELL WORD (H,L)
  ;  SOURCE CELL WORD (H,L)
  ;
  ; PULL ARGUMENTS:
  ;  NONE
  ;
  ; CALLS ASSIGN AND PRINTS THE RC.
  ;
  ; --------------------------------------------------

R_TEST_999_034_RC               EQU R11   ; .0 = RC
R_TEST_999_034_DEST             EQU R12
R_TEST_999_034_SRC              EQU R13

P_TEST_999_034_ASSIGN:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R13  

  ; POP ARGS: SRC.0, SRC.1, DEST.0, DEST.1
  IRX
  LDXA
  PLO R_TEST_999_034_SRC
  LDXA
  PHI R_TEST_999_034_SRC
  LDXA
  PLO R_TEST_999_034_DEST
  LDX
  PHI R_TEST_999_034_DEST

  ; ASSIGN (DEST H, DEST L, SRC H, SRC L)
  GHI R_TEST_999_034_DEST
  STXD
  GLO R_TEST_999_034_DEST
  STXD
  GHI R_TEST_999_034_SRC
  STXD
  GLO R_TEST_999_034_SRC
  STXD
  ;--
  CALL P_STNG_007_100_ASSIGN
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  PLO R_TEST_999_034_RC

  ; REPORT
  GHI R_TEST_999_034_DEST
  STXD
  GLO R_TEST_999_034_DEST
  STXD
  GHI R_TEST_999_034_SRC
  STXD
  GLO R_TEST_999_034_SRC
  STXD
  GLO R_TEST_999_034_RC
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $05
  TEXT 'TEST 034 ASSIGN DEST: '
  BYTE UART_ESC_WORD
  TEXT ' SRC: '
  BYTE UART_ESC_WORD
  TEXT ' RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R13
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R13  

  RETN
  
  ; --------------------------------------------------
  ;
  ; P_TEST_999_035
  ;
  ; ASSIGN WITH A PACK (D = 0F00, S1 = 0F20, F = 0F80):
  ;   FILL  253 x LEN 255 + 1 x LEN 228 (OWNER 0FE0) -> FFE1
  ;   F     LEN 08 'F'  BLK FFE1 TEXT FFE4
  ;   S1    LEN 0A 'S'  BLK FFEC TEXT FFEF  -> TOP FFF9
  ;   FREE F, THEN D <- S1:
  ;     PACK MOVES S1 TO TEXT FFE4, TOP FFEE
  ;     D GETS BLK FFEE TEXT FFF1 "SSSSSSSSSS"
  ;
  ; --------------------------------------------------

R_TEST_999_035_COUNT            EQU R13

P_TEST_999_035:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13

  CALL P_STNG_007_010_HEAP_INIT

  ;-- FILL: 253 BLOCKS OF LEN 255
  LDI 253
  PLO R_TEST_999_035_COUNT

L_TEST_999_035_FILL:
  LDI $0F
  STXD
  LDI $E0
  STXD
  LDI $FF
  STXD
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX                               ; RC (CONSUMED)
  LBNZ L_TEST_999_035_FILL_ERR
  IRX                               ; DISCARD TEXT ADDR.1
  IRX                               ; DISCARD TEXT ADDR.0
  ;--
  DEC R_TEST_999_035_COUNT
  GLO R_TEST_999_035_COUNT
  LBNZ L_TEST_999_035_FILL

  ;-- ONE BLOCK OF LEN 228 -> TOP FFE1
  LDI $0F
  STXD
  LDI $E0
  STXD
  LDI 228
  STXD
  CALL P_STNG_007_020_ALLOCATE
  ;--
  IRX
  LDX
  LBNZ L_TEST_999_035_FILL_ERR
  IRX
  IRX

  CALL P_TEST_999_032_TOP           ; EXPECT FFE1

  ;-- F: OWNER 0F80, LEN 8, 'F'
  LDI $0F
  STXD
  LDI $80
  STXD
  LDI $08
  STXD
  LDI 'F'
  STXD
  CALL P_TEST_999_032_ALLOC         ; EXPECT TEXT FFE4

  ;-- S1: OWNER 0F20, LEN 10, 'S'
  LDI $0F
  STXD
  LDI $20
  STXD
  LDI $0A
  STXD
  LDI 'S'
  STXD
  CALL P_TEST_999_032_ALLOC         ; EXPECT TEXT FFEF

  CALL P_TEST_999_032_TOP           ; EXPECT FFF9

  ;-- FREE F
  LDI $FF
  STXD
  LDI $E4
  STXD
  CALL P_TEST_999_029_FREE

  ;-- D <- S1 (MUST PACK)
  LDI $0F
  STXD
  LDI $00
  STXD
  LDI $0F
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_034_ASSIGN

  CALL P_TEST_999_032_TOP           ; EXPECT FFFB
  ;--
  LDI $0F
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; S1 -> FFE4
  LDI $0F
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_031_SHOW_CELL     ; D  -> FFF1

  LBR L_TEST_999_035_EXIT

L_TEST_999_035_FILL_ERR:

  STXD                              ; RC
  CALL P_UART_002_200_PRINTF
  BYTE $01
  TEXT 'TEST 035 FILL FAILED RC: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_035_EXIT:

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13

  RETN


  ; --------------------------------------------------
  ;
  ; P_TEST_999_036
  ;
  ; --------------------------------------------------

  
P_TEST_999_036:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13

  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_VARS_PG
  BYTE $FF

  CALL P_STNG_007_120_TEMP_RESET

  LDI $00
  PLO R13                           ; CALL NUMBER

L_TEST_999_036_LOOP:

  ; GUARD AGAINST NEVER FULL
  INC R13
  GLO R13
  XRI $28
  LBZ L_TEST_999_036_FAIL

  CALL P_STNG_007_130_TEMP_ALLOC
  ;--
  IRX
  LDX                               ; RC
  LBNZ L_TEST_999_036_FULL
  ;--
  IRX
  LDXA
  PHI R11
  LDX
  PLO R11

  ; PRINT CALL#, CELL, TYPE, TEXT ADDR, LEN
  GLO R13
  STXD
  GHI R11
  STXD
  GLO R11
  STXD
  ;--
  GLO R11
  ADI VARS_CELL_TYPE
  PLO R11
  ;--
  LDA R11                           ; TYPE
  STXD
  LDA R11                           ; PAGE
  STXD
  LDA R11                           ; ADDR H
  STXD
  LDA R11                           ; ADDR L
  STXD
  INC R11                           ; SKIP LEN H
  LDN R11                           ; LEN L
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $08
  TEXT 'TEST 036 ALLOC '
  BYTE UART_ESC_BYTE
  TEXT ' CELL: '
  BYTE UART_ESC_WORD
  TEXT ' TYPE: '
  BYTE UART_ESC_BYTE
  TEXT ' TEXT: '
  BYTE UART_ESC_BYTE
  TEXT '-'
  BYTE UART_ESC_WORD
  TEXT ' LEN: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  LBR L_TEST_999_036_LOOP

L_TEST_999_036_FULL:

  GLO R13
  STXD
  CALL P_UART_002_200_PRINTF
  BYTE $01
  TEXT 'TEST 036 FULL ON CALL '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; RESET, THEN THE NEXT ALLOC MUST BE F800
  CALL P_STNG_007_120_TEMP_RESET
  CALL P_STNG_007_130_TEMP_ALLOC
  ;--
  IRX
  LDX                               ; RC
  LBNZ L_TEST_999_036_FAIL
  ;--
  IRX
  LDXA
  PHI R11
  LDX
  PLO R11
  ;--
  GHI R11
  STXD
  GLO R11
  STXD
  CALL P_UART_002_200_PRINTF
  BYTE $02
  TEXT 'TEST 036 AFTER RESET CELL: '
  BYTE UART_ESC_WORD
  WORD UART_CRLF
  BYTE UART_NUL

  LBR L_TEST_999_036_EXIT

L_TEST_999_036_FAIL:

  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT 'TEST 036 FAILED'
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_036_EXIT:

  ; LEAVE ALL SLOTS FREE
  CALL P_STNG_007_120_TEMP_RESET

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11

  RETN
  
  ; --------------------------------------------------
  ;
  ; P_TEST_999_037
  ;
  ; --------------------------------------------------
  
  
  ; HELPER: PUSH DEST H,L, SRC H,L
  ; CALLS APPEND, PRINTS RC AND DEST LENGTH

P_TEST_999_037_APP:

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R11
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_SAVE_R12
  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R11_R12  

  SEP R_INTR_FAST
  BYTE S_UTIL_SET_PAGES
  BYTE MMU_ARG_R11 + MYB_USR_VARS_PG
  BYTE $FF

  ; POP SRC (R12), DEST (R11)
  IRX
  LDXA
  PLO R12
  LDXA
  PHI R12
  LDXA
  PLO R11
  LDX
  PHI R11

  ; CALL APPEND
  GHI R11
  STXD
  GLO R11
  STXD
  GHI R12
  STXD
  GLO R12
  STXD
  ;--
  CALL P_STNG_007_140_APPEND
  ;--
  IRX
  LDX
  PLO R12                           ; RC

  ; PRINT SRC CELL, RC, DEST LENGTH
  GLO R11
  ADI VARS_CELL_LENGTH_L
  PLO R11
  ;--
  GLO R12
  STXD
  LDN R11
  STXD
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $02
  TEXT 'TEST 037 APPEND RC: '
  BYTE UART_ESC_BYTE
  TEXT ' DEST LEN: '
  BYTE UART_ESC_BYTE
  WORD UART_CRLF
  BYTE UART_NUL

  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R12
  ; SEP R_INTR_FAST
  ; BYTE S_UTIL_RESTORE_R11
  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R11_R12  

  RETN


P_TEST_999_037:

  SEP R_INTR_FAST
  BYTE S_UTIL_SAVE_R13

  ; T1 = F800, T2 = F820 (STAYS EMPTY)
  CALL P_STNG_007_120_TEMP_RESET
  CALL P_STNG_007_130_TEMP_ALLOC
  IRX
  LDX
  LBNZ L_TEST_999_037_FAIL
  IRX
  IRX                               ; DISCARD CELL (F800)
  ;--
  CALL P_STNG_007_130_TEMP_ALLOC
  IRX
  LDX
  LBNZ L_TEST_999_037_FAIL
  IRX
  IRX                               ; DISCARD CELL (F820)

  ; 1. T1 += A (VARIABLE)         -> RC 00 LEN 05
  LDI $F8
  STXD
  LDI $00
  STXD
  LDI $00
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_037_APP

  ; 2. T1 += LITERAL              -> RC 00 LEN 0A
  LDI $F8
  STXD
  LDI $00
  STXD
  LDI $00
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_037_APP

  ; 3. T1 += T2 (EMPTY TEMP)      -> RC 00 LEN 0A
  LDI $F8
  STXD
  LDI $00
  STXD
  LDI $F8
  STXD
  LDI $20
  STXD
  CALL P_TEST_999_037_APP

  ; 4. SHOW T1 TEXT               -> HELLOHELLO
  LDI $F8
  STXD
  LDI $00
  STXD
  CALL P_STNG_007_110_PRINT_CELL
  ;--
  CALL P_UART_002_200_PRINTF
  BYTE $00
  WORD UART_CRLF
  BYTE UART_NUL

  ; 5. T1 += T1, FIVE TIMES
  ;    -> 14, 28, 50, A0, THEN RC 04 LEN A0
  LDI $05
  PLO R13

L_TEST_999_037_DOUBLE:

  LDI $F8
  STXD
  LDI $00
  STXD
  LDI $F8
  STXD
  LDI $00
  STXD
  CALL P_TEST_999_037_APP
  ;--
  DEC R13
  GLO R13
  LBNZ L_TEST_999_037_DOUBLE

  LBR L_TEST_999_037_EXIT

L_TEST_999_037_FAIL:

  CALL P_UART_002_200_PRINTF
  BYTE $00
  TEXT 'TEST 037 ALLOC FAILED'
  WORD UART_CRLF
  BYTE UART_NUL

L_TEST_999_037_EXIT:

  CALL P_STNG_007_120_TEMP_RESET

  SEP R_INTR_FAST
  BYTE S_UTIL_RESTORE_R13

  RETN