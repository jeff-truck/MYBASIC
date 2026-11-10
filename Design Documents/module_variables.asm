;=========================================================
; VARIABLE SYSTEM — A..Z stored in bank 4
;=========================================================
; VAR_BASE = 0000h in bank 4
; Each variable is 16 bits (2 bytes)
; A = VAR_BASE + 0
; B = VAR_BASE + 2
; ...
; Z = VAR_BASE + 50 (0x32)
;=========================================================

VAR_BASE    EQU 0000h        ; A=0000, B=0002, ..., Z=0032


;---------------------------------------------------------
; VAR_ADDR — compute address of variable index in D
;  Input:  D = variable index (0..25)
;  Output: R4 = VAR_BASE + (index * 2)
;  Notes:
;    - R4 is overwritten
;    - R5 is scratch
;---------------------------------------------------------
VAR_ADDR:
            ; Load base address
            LDI HIGH VAR_BASE
            PHI R4
            LDI LOW VAR_BASE
            PLO R4

            ; Multiply index by 2 (shift left)
            SHL               ; D = index * 2

            ; Add D to R4.low
            GLO R4
            ADD
            PLO R4

            ; Add carry to R4.high
            GHI R4
            ADC
            PHI R4

            SEP R3


;---------------------------------------------------------
; LOAD_VAR — load variable into R4
;  Input:  D = variable index (0..25)
;  Output: R4 = 16-bit value
;---------------------------------------------------------
LOAD_VAR:
            LBR VAR_ADDR
LOAD_VAR_RET:
            SEX R4
            LDN R4           ; low byte
            PLO R4
            INC R4
            LDN R4           ; high byte
            PHI R4
            SEP R3


;---------------------------------------------------------
; STORE_VAR — store R4 into variable
;  Input:  D = variable index (0..25)
;          R4 = 16-bit value to store
;---------------------------------------------------------
STORE_VAR:
            LBR VAR_ADDR
STORE_VAR_RET:
            SEX R4
            GLO R4
            STR R4           ; store low
            INC R4
            GHI R4
            STR R4           ; store high
            SEP R3
