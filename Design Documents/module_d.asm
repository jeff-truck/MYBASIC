;=========================================================
; MODULE D — RUNTIME EXECUTION
;=========================================================

T_PRINT      EQU 80h
T_GOTO       EQU 81h
T_CONST      EQU 90h

PROGRAM_BASE EQU 2000h

;---------------------------------------------------------
; Keyword for RUN
;---------------------------------------------------------
KW_RUN:
            DB 'R','U','N',00h


;=========================================================
; EXEC_IMMEDIATE — handle immediate commands (RUN)
;=========================================================
EXEC_IMMEDIATE:
            ; Try to match "RUN" at R6
            LDI HIGH KW_RUN
            PHI R5
            LDI LOW KW_RUN
            PLO R5

            LBR MATCH_KEYWORD
EXEC_RUN_RET:
            LBZ  DO_RUN       ; D==0 => match

            ; Unknown immediate command → ignore
            LBR MAIN_LOOP

DO_RUN:
            LBR RUN_PROGRAM



;=========================================================
; RUN_PROGRAM — walk program and execute each line
;  Uses: R4 as program pointer
;=========================================================
RUN_PROGRAM:
            ; Reset R4 to start of program area
            LDI HIGH PROGRAM_BASE
            PHI R4
            LDI LOW PROGRAM_BASE
            PLO R4

RP_NEXT_LINE:
            ; Check for end-of-program marker [00][00]
            SEX R4
            LDN R4           ; line_lo
            LBZ  RP_CHECK_HI
            LBR  RP_HAVE_LINE

RP_CHECK_HI:
            INC R4
            LDN R4           ; line_hi
            LBZ  RP_DONE
            DEC R4
            LBR  RP_HAVE_LINE

RP_HAVE_LINE:
            ; Skip line number (2 bytes)
            INC R4
            INC R4

            ; Skip placeholder byte
            INC R4

            ; Set R5 = token pointer
            GLO R4
            PLO R5
            GHI R4
            PHI R5

            LBR EXEC_LINE

RP_AFTER_LINE:
            ; R5 now at 00 terminator
            INC R5
            GLO R5
            PLO R4
            GHI R5
            PHI R4
            LBR RP_NEXT_LINE

RP_DONE:
            LBR MAIN_LOOP



;=========================================================
; FIND_LINE — search for line number in R6/R5? No: line in R4
;  Input:  R4 = desired line number (16-bit)
;  Output: R4 = pointer to matching line header or [00][00]
;=========================================================
FIND_LINE:
            LDI HIGH PROGRAM_BASE
            PHI R5           ; R5 = scan pointer
            LDI LOW PROGRAM_BASE
            PLO R5

FL_NEXT:
            SEX R5
            LDN R5           ; line_lo
            LBZ  FL_CHECK_HI
            LBR  FL_COMPARE

FL_CHECK_HI:
            INC R5
            LDN R5           ; line_hi
            LBZ  FL_DONE
            DEC R5
            LBR  FL_COMPARE

FL_COMPARE:
            ; Compare low byte
            LDN R5
            GLO R4
            XOR
            LBNZ FL_SKIP_LINE

            ; Compare high byte
            INC R5
            LDN R5
            GHI R4
            XOR
            LBNZ FL_SKIP_LINE

            ; Match found — leave R5 pointing at header start
            DEC R5
            GLO R5
            PLO R4
            GHI R5
            PHI R4
            SEP R3

FL_SKIP_LINE:
            ; Skip hi byte
            INC R5

            ; Skip placeholder
            INC R5

            ; Skip tokens until 00
FL_SKIP_TOKENS:
            INC R5
            LDN R5
            LBNZ FL_SKIP_TOKENS

            ; Move to next line header
            INC R5
            LBR FL_NEXT

FL_DONE:
            ; No match — R4 points to [00][00] sentinel
            GLO R5
            PLO R4
            GHI R5
            PHI R4
            SEP R3



;=========================================================
; EXEC_LINE — execute tokens in a single line
;  Input: R5 = pointer to first token
;=========================================================
EXEC_LINE:
EL_NEXT:
            SEX R5
            LDN R5           ; token
            LBZ  EL_DONE

            LDI T_PRINT
            XOR
            LBZ  EL_DO_PRINT

            LDN R5
            LDI T_GOTO
            XOR
            LBZ  EL_DO_GOTO

            ; Unknown token → skip
            INC R5
            LBR EL_NEXT



;---------------------------------------------------------
; PRINT
;---------------------------------------------------------
EL_DO_PRINT:
            INC R5           ; move to argument
            SEX R5
            LDN R5           ; D = next token

            ; CONST?
            LDI T_CONST
            XOR
            LBZ  EL_PRINT_CONST

            ; Otherwise variable
            LBR EL_PRINT_VAR


; PRINT constant
EL_PRINT_CONST:
            INC R5           ; skip T_CONST
            SEX R5
            LDN R5           ; low
            PLO R4
            INC R5
            LDN R5           ; high
            PHI R4
            INC R5

            LBR PRINT_VALUE_HEX
EL_PRINT_CONST_RET:
            LBR PRINT_NEWLINE
EL_PRINT_CONST_NL_RET:
            LBR EL_NEXT


; PRINT variable
EL_PRINT_VAR:
            ; D currently holds variable index 0..25 from token
            LBR LOAD_VAR
EL_PRINT_VAR_LOADED:
            LBR PRINT_VALUE_HEX
EL_PRINT_VAR_PRINTED:
            LBR PRINT_NEWLINE
EL_PRINT_VAR_NL_RET:
            LBR EL_NEXT



;---------------------------------------------------------
; GOTO
;---------------------------------------------------------
EL_DO_GOTO:
            INC R5
            SEX R5
            LDN R5           ; expect T_CONST
            LDI T_CONST
            XOR
            LBNZ EL_NEXT      ; malformed

            INC R5
            SEX R5
            LDN R5           ; low
            PLO R4
            INC R5
            LDN R5           ; high
            PHI R4
            INC R5

            LBR FIND_LINE
EL_GOTO_RET:
            ; If R4 points to [00][00], end program (back to MAIN_LOOP)
            SEX R4
            LDN R4
            LBZ  EL_GOTO_CHECK_HI
            LBR  EL_GOTO_JUMP

EL_GOTO_CHECK_HI:
            INC R4
            LDN R4
            LBZ  RP_DONE      ; hit sentinel
            DEC R4

EL_GOTO_JUMP:
            ; R4 = header of line
            ; Skip line number (2 bytes) and placeholder
            INC R4
            INC R4
            INC R4

            ; R5 = new token pointer
            GLO R4
            PLO R5
            GHI R4
            PHI R5

            LBR EXEC_LINE



;---------------------------------------------------------
; End of line
;---------------------------------------------------------
EL_DONE:
            LBR RP_AFTER_LINE
