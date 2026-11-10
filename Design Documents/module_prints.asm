;=========================================================
; PRINT_VALUE_HEX — print R4 as 4 hex digits
;   R4 = 16-bit value
;   Uses R5 as scratch
;=========================================================

PRINT_VALUE_HEX:
            ; Print high byte first
            GHI R4
            PLO R5           ; R5.low = byte
            LDI 00h
            PHI R5           ; R5.high = 0
            LBR PVH_PRINT_BYTE

PVH_NEXT_BYTE:
            ; Print low byte
            GLO R4
            PLO R5
            LDI 00h
            PHI R5
            LBR PVH_PRINT_BYTE


;---------------------------------------------------------
; Print one byte in R5.low as two hex digits
;---------------------------------------------------------
PVH_PRINT_BYTE:
            ; High nibble
            LDN R5
            SHR
            SHR
            SHR
            SHR
            LBR PVH_CONVERT

PVH_AFTER_HIGH:
            ; Low nibble
            LDN R5
            ANI 0Fh
            LBR PVH_CONVERT


;---------------------------------------------------------
; Convert nibble in D to ASCII hex
;---------------------------------------------------------
PVH_CONVERT:
            PHI R5           ; save nibble in R5.high

            ; Compare nibble with 10
            LDI 0Ah
            SD
            LBDF PVH_LETTER   ; nibble >= 10

            ; Digit 0..9
            LDI 0Ah
            ADD              ; restore nibble
            LDI '0'
            ADD
            LBR PVH_OUTPUT

PVH_LETTER:
            ; nibble >= 10 → A..F
            LDI 'A'
            ADD

PVH_OUTPUT:
            STR R6
            SEX R6
            SEP R7           ; PUTCHAR

            ; Determine if we printed high or low nibble
            GHI R5
            LBZ  PVH_DO_LOW   ; 0 = high nibble

            ; Low nibble done → return
            SEP R3

PVH_DO_LOW:
            ; Mark low nibble phase
            LDI 01h
            PHI R5

            ; Extract low nibble
            LDN R5
            ANI 0Fh
            LBR PVH_CONVERT



;=========================================================
; PRINT_NEWLINE — print CR/LF
;=========================================================
PRINT_NEWLINE:
            ; CR
            LDI 0Dh
            STR R6
            SEX R6
            SEP R7

            ; LF
            LDI 0Ah
            STR R6
            SEX R6
            SEP R7

            SEP R3
