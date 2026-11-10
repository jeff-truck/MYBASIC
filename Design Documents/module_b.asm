;=========================================================
; MODULE B — UART I/O + VT100 LINE EDITOR + MAIN LOOP
;=========================================================

;---------------------------------------------------------
; UART OUTPUT — PUTCHAR
;   Input: D = byte to send
;---------------------------------------------------------
PUTCHAR:
            OUT 1
            DB  UART_ADDR
PUTCHAR_WAIT:
            BN3 PUTCHAR_WAIT
            OUT 6
            SEP R3


;---------------------------------------------------------
; UART INPUT — GETCHAR
;   Output: D = received byte
;---------------------------------------------------------
GETCHAR:
            OUT 1
            DB  UART_ADDR
GETCHAR_WAIT:
            BN2 GETCHAR_WAIT
            INP 6
            SEP R3


;---------------------------------------------------------
; PRINT_STR — print zero-terminated string at R5
;---------------------------------------------------------
PRINT_STR:
PS_LOOP:
            SEX R5
            LDN R5
            LBZ  PS_DONE
            STR R6
            SEX R6
            SEP R7          ; PUTCHAR
            INC R5
            LBR  PS_LOOP
PS_DONE:
            SEP R3


;=========================================================
; VT100 LINE EDITOR
;=========================================================
; R6 = buffer start (bank 5)
; R5 = cursor pointer
; R4 = end pointer
;=========================================================

GETLINE:
            ; Initialize cursor (R5) = buffer start (R6)
            GLO R6
            PLO R5
            GHI R6
            PHI R5

            ; Initialize end pointer (R4) = R6
            GLO R6
            PLO R4
            GHI R6
            PHI R4

GL_MAIN:
            SEP R7          ; GETCHAR
            ; D now holds input char

            ; Check CR
            LDI 0Dh
            XOR
            LBZ  GL_FINISH

            ; Check ESC
            LDN R6
            LDI 1Bh
            XOR
            LBZ  GL_ESC

            ; Backspace?
            LDN R6
            LDI 08h
            XOR
            LBZ  GL_BACKSPACE

            LDN R6
            LDI 7Fh
            XOR
            LBZ  GL_BACKSPACE

            ; Printable → insert
            LBR GL_INSERT_CHAR


;---------------------------------------------------------
; ESCAPE SEQUENCE HANDLER
;---------------------------------------------------------
GL_ESC:
            SEP R7          ; GETCHAR (expect '[')
            LDN R6
            LDI '['
            XOR
            LBNZ GL_MAIN

            SEP R7          ; GETCHAR (final code)
            LDN R6

            ; Left arrow ESC [ D
            LDI 'D'
            XOR
            LBZ  GL_LEFT

            ; Right arrow ESC [ C
            LDI 'C'
            XOR
            LBZ  GL_RIGHT

            LBR GL_MAIN


;---------------------------------------------------------
; LEFT ARROW
;---------------------------------------------------------
GL_LEFT:
            ; If R5 > R6
            GLO R5
            GLO R6
            SD
            LBDF GL_MAIN

            DEC R5

            ; Emit ESC [ D
            LDI 1Bh
            STR R6
            SEX R6
            SEP R7
            LDI '['
            STR R6
            SEX R6
            SEP R7
            LDI 'D'
            STR R6
            SEX R6
            SEP R7

            LBR GL_MAIN


;---------------------------------------------------------
; RIGHT ARROW
;---------------------------------------------------------
GL_RIGHT:
            ; If R5 < R4
            GLO R4
            GLO R5
            SD
            LBDF GL_MAIN

            INC R5

            ; Emit ESC [ C
            LDI 1Bh
            STR R6
            SEX R6
            SEP R7
            LDI '['
            STR R6
            SEX R6
            SEP R7
            LDI 'C'
            STR R6
            SEX R6
            SEP R7

            LBR GL_MAIN


;---------------------------------------------------------
; BACKSPACE
;---------------------------------------------------------
GL_BACKSPACE:
            ; If at start, ignore
            GLO R5
            GLO R6
            SD
            LBDF GL_MAIN

            ; Move cursor left
            DEC R5

            ; ESC [ D
            LDI 1Bh
            STR R6
            SEX R6
            SEP R7
            LDI '['
            STR R6
            SEX R6
            SEP R7
            LDI 'D'
            STR R6
            SEX R6
            SEP R7

            ; Shift text left
            SEX R5
GL_BS_SHIFT:
            LDN R5
            STR R5
            INC R5
            GLO R5
            GLO R4
            XOR
            LBNZ GL_BS_SHIFT

            DEC R4

            LBR GL_REDRAW


;---------------------------------------------------------
; INSERT CHARACTER
;---------------------------------------------------------
GL_INSERT_CHAR:
            ; Shift right
            SEX R4
GL_INS_SHIFT:
            DEC R4
            LDN R4
            INC R4
            STR R4
            GLO R4
            GLO R5
            XOR
            LBNZ GL_INS_SHIFT

            ; Store new char
            SEX R5
            LDN R6
            STR R5

            INC R5
            INC R4

            LBR GL_REDRAW


;---------------------------------------------------------
; REDRAW TAIL
;---------------------------------------------------------
GL_REDRAW:
            ; Save cursor in R7 temporarily
            GLO R5
            PLO R7
            GHI R5
            PHI R7

            ; Print from R5 to R4
            SEX R5
GL_RD_LOOP:
            GLO R5
            GLO R4
            XOR
            LBZ  GL_RD_DONE
            LDN R5
            STR R6
            SEX R6
            SEP R7
            INC R5
            LBR GL_RD_LOOP

GL_RD_DONE:
            ; Print space to erase leftover
            LDI ' '
            STR R6
            SEX R6
            SEP R7

            ; Move cursor back to saved R7
            ; Compute distance: R4 - R7
            GLO R4
            GLO R7
            SD
            PLO R5

            ; ESC [
            LDI 1Bh
            STR R6
            SEX R6
            SEP R7
            LDI '['
            STR R6
            SEX R6
            SEP R7

GL_RD_BACK:
            GLO R5
            LBZ  GL_MAIN
            LDI 'D'
            STR R6
            SEX R6
            SEP R7
            DEC R5
            LBR GL_RD_BACK


;---------------------------------------------------------
; FINISH LINE
;---------------------------------------------------------
GL_FINISH:
            ; Null-terminate
            SEX R4
            LDI 00h
            STR R4

            ; CR/LF
            LDI 0Dh
            STR R6
            SEX R6
            SEP R7
            LDI 0Ah
            STR R6
            SEX R6
            SEP R7

            SEP R3


;=========================================================
; READY PROMPT
;=========================================================
READY_STR:
            DB 'R','E','A','D','Y',0Dh,0Ah,00h


;=========================================================
; BASIC_START — initialize pointers and enter main loop
;=========================================================
BASIC_START:
            ; R6 = input buffer
            LDI HIGH INPUT_BASE
            PHI R6
            LDI LOW INPUT_BASE
            PLO R6

            ; R4 = program pointer (start of program area)
            LDI HIGH PROGRAM_BASE
            PHI R4
            LDI LOW PROGRAM_BASE
            PLO R4

            ; R5 = MAIN_LOOP entry
            LDI HIGH MAIN_LOOP
            PHI R5
            LDI LOW MAIN_LOOP
            PLO R5

            SEP R3


;=========================================================
; MAIN LOOP
;=========================================================
MAIN_LOOP:
            ; Print READY
            LDI HIGH READY_STR
            PHI R5
            LDI LOW READY_STR
            PLO R5
            SEP R7          ; PRINT_STR

            ; Read line
            SEP R7          ; GETLINE

            ; Skip spaces
            SEX R6
ML_SKIP:
            LDN R6
            LBZ  MAIN_LOOP
            LDI ' '
            XOR
            LBNZ ML_FIRST
            INC R6
            LBR ML_SKIP

ML_FIRST:
            LDN R6

            ; Digit?
            LDI '0'
            SD
            LBDF ML_NOT_DIGIT
            LDN R6
            LDI '9'
            SD
            LBDF ML_IS_DIGIT

ML_NOT_DIGIT:
            LBR EXEC_IMMEDIATE

ML_IS_DIGIT:
            LBR TOKENIZE_LINE
