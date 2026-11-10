;=========================================================
; MODULE C — TOKENIZER
;=========================================================

T_PRINT     EQU 80h
T_GOTO      EQU 81h
T_CONST     EQU 90h

;---------------------------------------------------------
; Keyword strings
;---------------------------------------------------------
KW_PRINT:
            DB 'P','R','I','N','T',00h

KW_GOTO:
            DB 'G','O','T','O',00h


;=========================================================
; PARSE_NUMBER — parse a single digit 0–9
;  Input:  R6 -> digit
;  Output: R4 = value, R6 advanced
;=========================================================
PARSE_NUMBER:
            ; R4 = 0
            LDI 00h
            PHI R4
            PLO R4

            SEX R6
            LDN R6           ; D = char

            ; char < '0' ?
            LDI '0'
            SD
            LBDF PN_NOT_DIGIT

            ; char > '9' ?
            LDN R6
            LDI '9'
            SD
            LBDF PN_IS_DIGIT

PN_NOT_DIGIT:
            SEP R3

PN_IS_DIGIT:
            ; D = char - '0'
            LDN R6
            LDI '0'
            SD
            PLO R4
            LDI 00h
            PHI R4

            INC R6
            SEP R3


;=========================================================
; SKIP_SPACES — advance R6 past spaces
;=========================================================
SKIP_SPACES:
SS_LOOP:
            SEX R6
            LDN R6
            LBZ  SS_DONE
            LDI ' '
            XOR
            LBNZ SS_DONE
            INC R6
            LBR  SS_LOOP
SS_DONE:
            SEP R3


;=========================================================
; MATCH_KEYWORD
;  Input: R6=input, R5=keyword
;  Output: D=0 if match, R6 advanced
;=========================================================
MATCH_KEYWORD:
            ; Save R6 in R4
            GLO R6
            PLO R4
            GHI R6
            PHI R4

MK_LOOP:
            SEX R5
            LDN R5           ; keyword char
            LBZ  MK_MATCH

            SEX R6
            LDN R6           ; input char
            XOR
            LBNZ MK_FAIL

            INC R5
            INC R6
            LBR  MK_LOOP

MK_MATCH:
            LDI 00h
            SEP R3

MK_FAIL:
            ; restore R6
            GLO R4
            PLO R6
            GHI R4
            PHI R6
            LDI 01h
            SEP R3


;=========================================================
; TOKENIZE_LINE
;  Input: R6 -> first digit of line number
;         R4 -> program pointer (write location)
;=========================================================
TOKENIZE_LINE:
            ;---------------------------------------------
            ; 1) Parse line number
            ;---------------------------------------------
            LBR PARSE_NUMBER
TK_LNUM_RET:
            LBR SKIP_SPACES
TK_SKIP_AFTER_LNUM:

            ;---------------------------------------------
            ; 2) Write line header at R4
            ;---------------------------------------------
            SEX R4
            GLO R4           ; low byte of line number
            STR R4
            INC R4
            GHI R4           ; high byte
            STR R4
            INC R4

            ; Placeholder byte
            LDI 00h
            STR R4
            INC R4

            ;---------------------------------------------
            ; 3) Try PRINT
            ;---------------------------------------------
            LDI HIGH KW_PRINT
            PHI R5
            LDI LOW KW_PRINT
            PLO R5
            LBR MATCH_KEYWORD
TK_MATCH_PRINT:
            LBZ TK_IS_PRINT

            ;---------------------------------------------
            ; 4) Try GOTO
            ;---------------------------------------------
            LDI HIGH KW_GOTO
            PHI R5
            LDI LOW KW_GOTO
            PLO R5
            LBR MATCH_KEYWORD
TK_MATCH_GOTO:
            LBZ TK_IS_GOTO

            ; Unknown keyword → finish line
            LBR TK_DONE


;=========================================================
; PRINT
;=========================================================
TK_IS_PRINT:
            ; Emit T_PRINT
            SEX R4
            LDI T_PRINT
            STR R4
            INC R4

            LBR SKIP_SPACES
TK_PRINT_SKIP:

            ; Look at next char
            SEX R6
            LDN R6

            ; Digit?
            LDI '0'
            SD
            LBDF TK_PRINT_NOT_DIGIT
            LDN R6
            LDI '9'
            SD
            LBDF TK_PRINT_NUMBER

TK_PRINT_NOT_DIGIT:
            ; Variable A..Z?
            LDN R6
            LDI 'A'
            SD
            LBDF TK_DONE

            LDN R6
            LDI 'Z'
            SD
            LBDF TK_PRINT_VAR

            LBR TK_DONE


; PRINT variable
TK_PRINT_VAR:
            LDN R6
            LDI 'A'
            SD               ; D = index 0..25

            SEX R4
            STR R4           ; store variable token
            INC R4

            INC R6           ; consume variable
            LBR TK_DONE


; PRINT constant
TK_PRINT_NUMBER:
            LBR PARSE_NUMBER
TK_PRINT_NUMBER_RET:
            SEX R4
            LDI T_CONST
            STR R4
            INC R4

            GLO R4
            STR R4
            INC R4
            GHI R4
            STR R4
            INC R4

            LBR TK_DONE


;=========================================================
; GOTO
;=========================================================
TK_IS_GOTO:
            SEX R4
            LDI T_GOTO
            STR R4
            INC R4

            LBR SKIP_SPACES
TK_GOTO_SKIP:

            LBR PARSE_NUMBER
TK_GOTO_NUMBER_RET:
            SEX R4
            LDI T_CONST
            STR R4
            INC R4

            GLO R4
            STR R4
            INC R4
            GHI R4
            STR R4
            INC R4

            LBR TK_DONE


;=========================================================
; Finish line
;=========================================================
TK_DONE:
            SEX R4
            LDI 00h
            STR R4
            INC R4

            LBR MAIN_LOOP
