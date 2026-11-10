; =============================================================================
; FP_FOUNDATION.ASM
; IEEE 754 Single-Precision Floating Point Library -- Foundation Module
; Target: RCA CDP1802, TASM/A18 assembler
; =============================================================================
;
; REGISTER CONVENTIONS
;   R0        DMA pointer (system, do not touch)
;   R1        Interrupt PC (system, do not touch)
;   R2        Main stack pointer (system)
;   R3        Main program PC
;   R4        SCRT CALL register
;   R5        SCRT RETURN register
;   R6        SCRT temp (system)
;   R7        FP stack pointer (empty-descending, 4-byte slots)
;   R8-R9     Available to caller
;   R10-R14   FP library general purpose
;   R15       FP library scratch
;
; FP STACK (R7)
;   Empty-descending: R7 points to the next FREE slot.
;   PUSH: decrement R7 by 4, then write 4 bytes at R7.
;   POP:  read 4 bytes at R7, then increment R7 by 4.
;   Bytes are stored big-endian: [R7+0]=MSB ... [R7+3]=LSB
;
; IEEE 754 SINGLE PRECISION (32-bit, big-endian in memory)
;   Byte 0: SEEEEEEE
;   Byte 1: EMMMMMMM
;   Byte 2: MMMMMMMM
;   Byte 3: MMMMMMMM
;   S = sign (1 bit)
;   E = biased exponent (8 bits, bias=127)
;   M = mantissa (23 bits, implied leading 1 for normal numbers)
;
; UNPACKED FORMAT (used internally by all arithmetic routines)
;   R10.1     sign         (0x00 or 0x01)
;   R12.1     biased exponent (0x00-0xFF)
;   R12.0     unbiased exponent high byte (for 16-bit exp arithmetic)
;   R13       mantissa bits 31..16 (includes explicit leading 1 at bit 23)
;             R13.1 = 00MMM MMM  (top 7 mantissa bits, bit 23 = 1 implied)
;             Actually after restore: R13.1 bit 7 = 0, bit 6..0 = mant[22:16]
;             with leading 1 inserted: R13.1 = 0x00|0x80 merged below
;   R14       mantissa bits 15..0
;
;   More precisely after FP_UNPACK:
;   R13.1     = 1MMMMMMM  (leading 1 restored, plus mant[22:16])
;   R13.0     = MMMMMMMM  (mant[15:8])
;   R14.1     = MMMMMMMM  (mant[7:0])
;   R14.0     = 0x00      (guard/round space, cleared)
;   R10.1     = sign
;   R12.1     = biased exponent (raw, 0x00-0xFF)
;
; SCRT CALLING CONVENTION
;   CALL  addr   ->  SEP R4  (R4 executes, saves R3+1 in R6, jumps to addr)
;   RETURN       ->  SEP R5  (R5 restores R3 from R6)
;   Routines must preserve R2, R3, R4, R5, R7, R8, R9.
;   R10-R15 are scratch across FP library calls unless documented otherwise.
;
; =============================================================================

; -----------------------------------------------------------------------------
; EQUATES
; -----------------------------------------------------------------------------

BIAS        EQU     07FH        ; IEEE 754 exponent bias (127)
FP_STKTOP   EQU     0F000H      ; Initial FP stack top (adjust to your map)

; -----------------------------------------------------------------------------
; FP_INIT -- Initialize the FP stack pointer
; -----------------------------------------------------------------------------
; Call before using any FP routine.
; On entry: nothing
; On exit:  R7 = FP_STKTOP (stack empty)
; Destroys: R7
; -----------------------------------------------------------------------------
FP_INIT:
            LDI     HIGH(FP_STKTOP)
            PHI     R7
            LDI     LOW(FP_STKTOP)
            PLO     R7
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_PUSH -- Push 4-byte value onto FP stack from [R10]
; -----------------------------------------------------------------------------
; On entry: R10 = address of 4-byte source (big-endian IEEE 754)
; On exit:  value copied to FP stack; R7 decremented by 4
; Destroys: R10, R15
; -----------------------------------------------------------------------------
FP_PUSH:
            ; Decrement R7 by 4 to claim a slot
            GLO     R7
            SMI     04H
            PLO     R7
            BDF     FP_PUSH_1       ; DF=1: no borrow, high byte unchanged
            GHI     R7
            SMI     01H
            PHI     R7
FP_PUSH_1:
            ; Copy 4 bytes from [R10] to [R7]
            LDI     04H
            PLO     R15             ; R15.0 = byte counter
FP_PUSH_LP:
            LDA     R10             ; D = [R10], R10++
            STR     R7              ; [R7] = D
            INC     R7              ; R7++
            DEC     R15
            GLO     R15
            LBNZ    FP_PUSH_LP
            ; R7 now points 4 past slot start; restore to slot start
            GLO     R7
            SMI     04H
            PLO     R7
            BDF     FP_PUSH_2       ; DF=1: no borrow, high byte unchanged
            GHI     R7
            SMI     01H
            PHI     R7
FP_PUSH_2:
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_POP -- Pop 4-byte value from FP stack to [R10]
; -----------------------------------------------------------------------------
; On entry: R10 = address of 4-byte destination
; On exit:  value copied from FP stack; R7 incremented by 4
; Destroys: R10, R15
; -----------------------------------------------------------------------------
FP_POP:
            LDI     04H
            PLO     R15             ; R15.0 = byte counter
FP_POP_LP:
            LDA     R7              ; D = [R7], R7++
            STR     R10             ; [R10] = D
            INC     R10             ; R10++
            DEC     R15
            GLO     R15
            LBNZ    FP_POP_LP
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_PUSH_LIT -- Push inline 4-byte literal onto FP stack
; -----------------------------------------------------------------------------
; Used by constant-loading helpers. Caller places 4 bytes immediately after
; the SEP R4 / CALL instruction; R6 points to them on entry (SCRT convention).
; On exit:  literal pushed; R7 decremented by 4
; Destroys: R15
;
; Usage example:
;   CALL  FP_PUSH_LIT
;   DB    3FH, 80H, 00H, 00H    ; 1.0
; -----------------------------------------------------------------------------
FP_PUSH_LIT:
            ; R6 holds the return address == address of inline literal
            ; Decrement R7 by 4
            GLO     R7
            SMI     04H
            PLO     R7
            BDF     FP_PSHLIT_1     ; DF=1: no borrow, high byte unchanged
            GHI     R7
            SMI     01H
            PHI     R7
FP_PSHLIT_1:
            LDI     04H
            PLO     R15
FP_PSHLIT_LP:
            LDA     R6              ; D = [R6], R6++ (steps over literal bytes)
            STR     R7              ; [R7] = D
            INC     R7
            DEC     R15
            GLO     R15
            LBNZ    FP_PSHLIT_LP
            ; Restore R7 to slot start
            GLO     R7
            SMI     04H
            PLO     R7
            BDF     FP_PSHLIT_2     ; DF=1: no borrow, high byte unchanged
            GHI     R7
            SMI     01H
            PHI     R7
FP_PSHLIT_2:
            ; R6 now points past the 4 literal bytes -- correct return address
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_PEEK -- Read top-of-stack into [R10] without popping
; -----------------------------------------------------------------------------
; On entry: R10 = address of 4-byte destination
; On exit:  top-of-stack copied to [R10]; R7 unchanged
; Destroys: R10, R11, R15
; -----------------------------------------------------------------------------
FP_PEEK:
            ; Use R11 as a walking copy of R7
            GHI     R7
            PHI     R11
            GLO     R7
            PLO     R11
            LDI     04H
            PLO     R15
FP_PEEK_LP:
            LDA     R11             ; D = [R11], R11++
            STR     R10             ; [R10] = D
            INC     R10
            DEC     R15
            GLO     R15
            LBNZ    FP_PEEK_LP
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_UNPACK -- Unpack top-of-stack IEEE 754 value (does NOT pop)
; -----------------------------------------------------------------------------
; On entry: R7 = R7 stack pointer (TOS = operand to unpack)
; On exit:
;   R10.1   = sign (0x00 positive, 0x01 negative)
;   R12.1   = biased exponent (0x00-0xFF)
;   R13.1   = mantissa[22:16] with leading 1 restored (0x80-0xFF)
;   R13.0   = mantissa[15:8]
;   R14.1   = mantissa[7:0]
;   R14.0   = 0x00 (round/guard bits, cleared)
;   R15.1   = 0x00 normally; 0xFF if exponent is 0xFF (Inf/NaN error flag)
; Destroys: R11, R15
;
; Special cases:
;   Exponent=0xFF -> infinity or NaN: R15.1 set to 0xFF as error flag
;   Exponent=0x00 -> zero (denormals treated as zero): all fields set to 0
;
; Strategy: load byte 0 into R15.1 and byte 1 into R15.0 before extracting
; anything. Both bytes are then available throughout without re-reading memory.
; -----------------------------------------------------------------------------
FP_UNPACK:
            ; --- Set up R11 as walking pointer into TOS ---
            GHI     R7
            PHI     R11
            GLO     R7
            PLO     R11

            ; --- Load byte 0 and byte 1 into R15 before extracting anything ---
            LDA     R11             ; D = byte 0 (SEEEEEEE), R11 -> byte 1
            PHI     R15             ; R15.1 = byte 0
            LDA     R11             ; D = byte 1 (EMMMMMMM), R11 -> byte 2
            PLO     R15             ; R15.0 = byte 1
            ; R11 now points at byte 2. R15 holds both header bytes intact.

            ; --- Extract sign from byte 0 ---
            ; Sign is bit 7 of byte 0. Shift it into bit 0 via DF.
            GHI     R15             ; D = SEEEEEEE
            SHL                     ; S -> DF, D = EEEEEEE0
            LDI     000H
            SHLC                    ; D = 0000000S (DF into bit 0)
            PHI     R10             ; R10.1 = sign (0x00 or 0x01)

            ; --- Build biased exponent from byte 0 bits[6:0] and byte 1 bit[7] ---
            ; exponent = (byte0[6:0] << 1) | byte1[7]
            GHI     R15             ; D = SEEEEEEE
            ANI     07FH            ; D = 0EEEEEEE (exp[6:0])
            SHL                     ; D = EEEEEEE0, DF=0
            PLO     R12             ; R12.0 = EEEEEEE0 (save shifted low 7)
            GLO     R15             ; D = EMMMMMMM
            SHL                     ; E -> DF, D = MMMMMMM0
            LDI     000H
            SHLC                    ; D = 0000000E (exp[7] in bit 0)
            STR     R11             ; save temporarily at [R11] (byte 2 addr)
            GLO     R12             ; D = EEEEEEE0
            OR                      ; D = EEEEEEEE (full exponent)
            PHI     R12             ; R12.1 = biased exponent
            ; Restore byte 2 -- we used [R11] as scratch so reload it
            LDA     R11             ; D = byte 2, R11 -> byte 3
            PLO     R13             ; R13.0 = mantissa[15:8] (store for now)

            ; --- Check for special exponent values ---
            GHI     R12
            LBZ     FP_UNPACK_ZERO  ; exponent == 0x00 -> zero/denormal

            GHI     R12
            SMI     0FFH
            LBZ     FP_UNPACK_INF   ; exponent == 0xFF -> Inf/NaN

            ; --- Normal number: extract mantissa ---
            ; byte1[6:0] = mantissa[22:16]; restore implied leading 1
            GLO     R15             ; D = EMMMMMMM (byte 1 still intact in R15.0)
            ANI     07FH            ; D = 0MMMMMMM
            ORI     080H            ; D = 1MMMMMMM (restore implied leading 1)
            PHI     R13             ; R13.1 = mantissa[22:16] with leading 1
            ; R13.0 already holds mantissa[15:8] from the LDA above

            ; --- Byte 3: mantissa[7:0] ---
            LDN     R11             ; D = byte 3 (LDN = load without advance)
            PHI     R14             ; R14.1 = mantissa[7:0]

            ; --- Clear guard bits and error flag ---
            LDI     000H
            PLO     R14             ; R14.0 = 0x00 (guard bits)
            PLO     R15             ; R15.0 = 0
            PHI     R15             ; R15.1 = 0 (no error)

            SEP     R5              ; RETURN

FP_UNPACK_ZERO:
            ; Zero or denormal -- treat as positive zero
            LDI     000H
            PHI     R10             ; sign = 0
            PHI     R12             ; exponent = 0
            PLO     R12
            PHI     R13             ; mantissa = 0
            PLO     R13
            PHI     R14
            PLO     R14
            PHI     R15             ; no error flag
            PLO     R15
            SEP     R5              ; RETURN

FP_UNPACK_INF:
            ; Infinity or NaN -- set error flag
            LDI     0FFH
            PHI     R15             ; R15.1 = 0xFF (error flag)
            LDI     000H
            PLO     R15
            SEP     R5              ; RETURN (caller checks R15.1)

; -----------------------------------------------------------------------------
; FP_PACK -- Pack unpacked value back to IEEE 754, push onto R7 stack
; -----------------------------------------------------------------------------
; On entry:
;   R10.1   = sign (0x00 or 0x01)
;   R12.1   = biased exponent (0x00-0xFF)
;   R13.1   = mantissa[22:16] with leading 1 (will be masked off)
;   R13.0   = mantissa[15:8]
;   R14.1   = mantissa[7:0]
;   R14.0   = round/guard bits (used for round-to-nearest)
;
; Rounding: round-to-nearest, ties to even (IEEE default)
;   If R14.0 > 0x80  -> round up
;   If R14.0 == 0x80 -> round up only if mantissa LSB == 1 (ties to even)
;   If R14.0 < 0x80  -> truncate
;
; On exit:  packed IEEE 754 value pushed onto R7 stack; R7 decremented by 4
; Destroys: R11, R15
;
; Uses MYB_MATH_FP_BUF (4 bytes) to assemble result.
; Uses MYB_MATH_FP_T+0 as a single-byte scratch location.
; -----------------------------------------------------------------------------

FP_PACK:
            ; --- Rounding ---
            ; Check R14.0 (guard bits) against 0x80
            GLO     R14             ; D = guard bits
            SMI     081H            ; D - 0x81; DF=1 if D >= 0x81
            LBDF    FP_PACK_ROUND_UP    ; DF=1: D >= 0x81 -> round up
            ; D was < 0x81, check for exactly 0x80 (tie)
            GLO     R14
            SMI     080H
            LBNZ    FP_PACK_NO_ROUND    ; < 0x80 -> truncate
            ; Exactly 0x80: round up only if mantissa LSB (R14.1 bit 0) == 1
            GHI     R14             ; D = mantissa[7:0]
            ANI     001H            ; isolate LSB
            LBZ     FP_PACK_NO_ROUND    ; LSB==0 -> ties to even, truncate
            ; fall through to round up

FP_PACK_ROUND_UP:
            ; Add 1 to mantissa (R14.1, propagate through R13)
            GHI     R14
            ADI     001H
            PHI     R14
            LBNF    FP_PACK_NO_ROUND    ; no carry out of R14.1

            ; Carry into R13.0
            GLO     R13
            ADI     001H
            PLO     R13
            LBNF    FP_PACK_NO_ROUND

            ; Carry into R13.1
            GHI     R13
            ADI     001H
            PHI     R13
            LBNF    FP_PACK_NO_ROUND

            ; Mantissa overflowed: shift right 1, increment exponent
            LDI     080H
            PHI     R13             ; mantissa = 0x800000 (implicit 1)
            LDI     000H
            PLO     R13
            PHI     R14
            PLO     R14
            GHI     R12
            ADI     001H
            PHI     R12             ; exponent++
            LBZ     FP_PACK_INF     ; exponent wrapped to 0x00 -> overflow
            SMI     0FFH
            LBZ     FP_PACK_INF     ; exponent == 0xFF -> infinity range

FP_PACK_NO_ROUND:
            ; --- Assemble byte 0: SEEEEEEE ---
            ; byte0 = (sign << 7) | (exp >> 1)
            ; Use MYB_MATH_FP_T+0 as scratch byte instead of [R2]
            LDI     HIGH(MYB_MATH_FP_T)
            PHI     R15
            LDI     LOW(MYB_MATH_FP_T)
            PLO     R15

            GHI     R10             ; D = sign (0 or 1)
            SHL                     ; sign -> bit 7
            STR     R15             ; [FP_T+0] = sign << 7
            GHI     R12             ; D = biased exponent
            SHR                     ; D = exp >> 1 (exp[7:1] in bits[6:0])
            OR                      ; D = (sign<<7) | (exp>>1)
            PHI     R11             ; R11.1 = byte 0

            ; --- Assemble byte 1: EMMMMMMM ---
            ; E = exp[0] (bit 0 of exponent)
            GHI     R12
            ANI     001H            ; isolate exp[0]
            SHL                     ; -> bit 7
            STR     R15             ; [FP_T+0] = exp[0] << 7
            GHI     R13
            ANI     07FH            ; mantissa[22:16] (strip leading 1)
            OR                      ; D = (exp[0]<<7) | mant[22:16]
            PLO     R11             ; R11.0 = byte 1

            ; --- Write 4 bytes to MYB_MATH_FP_BUF ---
            LDI     HIGH(MYB_MATH_FP_BUF)
            PHI     R15
            LDI     LOW(MYB_MATH_FP_BUF)
            PLO     R15

            GHI     R11             ; byte 0: SEEEEEEE
            STR     R15
            INC     R15
            GLO     R11             ; byte 1: EMMMMMMM
            STR     R15
            INC     R15
            GLO     R13             ; byte 2: mantissa[15:8]
            STR     R15
            INC     R15
            GHI     R14             ; byte 3: mantissa[7:0]
            STR     R15

            ; --- Push MYB_MATH_FP_BUF onto R7 stack ---
            LDI     HIGH(MYB_MATH_FP_BUF)
            PHI     R10
            LDI     LOW(MYB_MATH_FP_BUF)
            PLO     R10
            SEP     R4
            DW      FP_PUSH         ; CALL FP_PUSH
            SEP     R5              ; RETURN

FP_PACK_INF:
            ; Pack +/- infinity
            ; byte0 = (sign<<7) | 0x7F,  byte1 = 0x80,  bytes 2-3 = 0x00
            GHI     R10             ; sign
            SHL                     ; -> bit 7
            ORI     07FH            ; byte 0 = S1111111
            PHI     R11
            LDI     080H            ; byte 1 = 10000000
            PLO     R11

            LDI     HIGH(MYB_MATH_FP_BUF)
            PHI     R15
            LDI     LOW(MYB_MATH_FP_BUF)
            PLO     R15
            GHI     R11
            STR     R15
            INC     R15
            GLO     R11
            STR     R15
            INC     R15
            LDI     000H
            STR     R15
            INC     R15
            STR     R15

            LDI     HIGH(MYB_MATH_FP_BUF)
            PHI     R10
            LDI     LOW(MYB_MATH_FP_BUF)
            PLO     R10
            SEP     R4
            DW      FP_PUSH
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_UNPACK2 -- Unpack two operands from R7 stack into dedicated RAM areas
; -----------------------------------------------------------------------------
; Convenience wrapper for binary operations (add, mul, div, etc.)
; Pops TOS (operand A) and TOS-1 (operand B) from the R7 application stack
; and stores both in dedicated RAM scratch areas.
;
; On exit:
;   Operand A (original TOS) in MYB_MATH_FP_A:
;     MYB_MATH_FP_A+0  = sign_A     (0x00 or 0x01)
;     MYB_MATH_FP_A+1  = exp_A      (biased)
;     MYB_MATH_FP_A+2  = mant_A[22:16] with leading 1
;     MYB_MATH_FP_A+3  = mant_A[15:8]
;     MYB_MATH_FP_A+4  = mant_A[7:0]
;
;   Operand B (original TOS-1) in MYB_MATH_FP_B:
;     MYB_MATH_FP_B+0  = sign_B
;     MYB_MATH_FP_B+1  = exp_B
;     MYB_MATH_FP_B+2  = mant_B[22:16] with leading 1
;     MYB_MATH_FP_B+3  = mant_B[15:8]
;     MYB_MATH_FP_B+4  = mant_B[7:0]
;
;   R7 advanced by 8 (both operands consumed from stack)
;   R10.1 = sign_A      (working registers loaded with operand A for
;   R12.1 = exp_A        immediate use by arithmetic routines)
;   R13   = mant_A[22:16] : mant_A[15:8]
;   R14.1 = mant_A[7:0]
;   R14.0 = 0x00 (guard bits cleared)
;
; Destroys: R11, R15
; R2 is not touched.
; -----------------------------------------------------------------------------
FP_UNPACK2:
            ; -----------------------------------------------------------------
            ; Step 1: Unpack TOS (operand A).
            ;         FP_UNPACK reads from [R7] without modifying R7.
            ; -----------------------------------------------------------------
            SEP     R4
            DW      FP_UNPACK       ; R10.1=sign_A R12.1=exp_A R13:R14=mant_A

            ; -----------------------------------------------------------------
            ; Step 2: Store unpacked A into MYB_MATH_FP_A.
            ;         R11 walks through the 5 bytes of the scratch area.
            ; -----------------------------------------------------------------
            LDI     HIGH(MYB_MATH_FP_A)
            PHI     R11
            LDI     LOW(MYB_MATH_FP_A)
            PLO     R11
            GHI     R10
            STR     R11             ; FP_A+0 = sign_A
            INC     R11
            GHI     R12
            STR     R11             ; FP_A+1 = exp_A
            INC     R11
            GHI     R13
            STR     R11             ; FP_A+2 = mant_A[22:16]
            INC     R11
            GLO     R13
            STR     R11             ; FP_A+3 = mant_A[15:8]
            INC     R11
            GHI     R14
            STR     R11             ; FP_A+4 = mant_A[7:0]

            ; -----------------------------------------------------------------
            ; Step 3: Advance R7 by 4 to discard operand A from R7 stack.
            ;         Done directly to avoid disturbing any working registers.
            ; -----------------------------------------------------------------
            GLO     R7
            ADI     04H
            PLO     R7
            LBDF    FP_U2_NOINC_A   ; DF=1: no carry into high byte
            GHI     R7
            ADI     01H
            PHI     R7
FP_U2_NOINC_A:

            ; -----------------------------------------------------------------
            ; Step 4: Unpack new TOS (operand B).
            ;         R7 now points at operand B.
            ; -----------------------------------------------------------------
            SEP     R4
            DW      FP_UNPACK       ; R10.1=sign_B R12.1=exp_B R13:R14=mant_B

            ; -----------------------------------------------------------------
            ; Step 5: Store unpacked B into MYB_MATH_FP_B.
            ; -----------------------------------------------------------------
            LDI     HIGH(MYB_MATH_FP_B)
            PHI     R11
            LDI     LOW(MYB_MATH_FP_B)
            PLO     R11
            GHI     R10
            STR     R11             ; FP_B+0 = sign_B
            INC     R11
            GHI     R12
            STR     R11             ; FP_B+1 = exp_B
            INC     R11
            GHI     R13
            STR     R11             ; FP_B+2 = mant_B[22:16]
            INC     R11
            GLO     R13
            STR     R11             ; FP_B+3 = mant_B[15:8]
            INC     R11
            GHI     R14
            STR     R11             ; FP_B+4 = mant_B[7:0]

            ; -----------------------------------------------------------------
            ; Step 6: Advance R7 by 4 to discard operand B from R7 stack.
            ; -----------------------------------------------------------------
            GLO     R7
            ADI     04H
            PLO     R7
            LBDF    FP_U2_NOINC_B   ; DF=1: no carry into high byte
            GHI     R7
            ADI     01H
            PHI     R7
FP_U2_NOINC_B:

            ; -----------------------------------------------------------------
            ; Step 7: Reload operand A into working registers from FP_A so
            ;         the calling arithmetic routine can use them immediately.
            ; -----------------------------------------------------------------
            LDI     HIGH(MYB_MATH_FP_A)
            PHI     R11
            LDI     LOW(MYB_MATH_FP_A)
            PLO     R11
            LDA     R11             ; D = sign_A
            PHI     R10
            LDA     R11             ; D = exp_A
            PHI     R12
            LDA     R11             ; D = mant_A[22:16]
            PHI     R13
            LDA     R11             ; D = mant_A[15:8]
            PLO     R13
            LDN     R11             ; D = mant_A[7:0]
            PHI     R14
            LDI     000H
            PLO     R14             ; guard bits = 0

            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; ROM CONSTANTS TABLE
; -----------------------------------------------------------------------------
; All values are IEEE 754 single-precision, big-endian.
; Load with FP_PUSH_LIT or by pointing R10 at the label and calling FP_PUSH.
; -----------------------------------------------------------------------------

; Decimal exponent lookup table
; Index = unbiased binary exponent + 126
; Entry = floor(E * log10(2)) = minimum decimal exponent for that binary exponent
; 254 entries covering unbiased exponents -126 to +127
;
; Usage:
;   unbiased_exp = biased_exp - 127
;   index = unbiased_exp + 126
;   D = FP_DECEXP_TAB[index]   (signed byte, two's complement)
;   if actual value >= 10^(D+1): D = D + 1  (scaling correction)
;
FP_DECEXP_TAB:
    DB  0DAH, 0DAH, 0DAH, 0DAH, 0DBH, 0DBH, 0DBH, 0DCH    ; E=-126 to -119
    DB  0DCH, 0DCH, 0DDH, 0DDH, 0DDH, 0DDH, 0DEH, 0DEH    ; E=-118 to -111
    DB  0DEH, 0DFH, 0DFH, 0DFH, 0E0H, 0E0H, 0E0H, 0E0H    ; E=-110 to -103
    DB  0E1H, 0E1H, 0E1H, 0E2H, 0E2H, 0E2H, 0E3H, 0E3H    ; E=-102 to  -95
    DB  0E3H, 0E4H, 0E4H, 0E4H, 0E4H, 0E5H, 0E5H, 0E5H    ; E= -94 to  -87
    DB  0E6H, 0E6H, 0E6H, 0E7H, 0E7H, 0E7H, 0E7H, 0E8H    ; E= -86 to  -79
    DB  0E8H, 0E8H, 0E9H, 0E9H, 0E9H, 0EAH, 0EAH, 0EAH    ; E= -78 to  -71
    DB  0EAH, 0EBH, 0EBH, 0EBH, 0ECH, 0ECH, 0ECH, 0EDH    ; E= -70 to  -63
    DB  0EDH, 0EDH, 0EDH, 0EEH, 0EEH, 0EEH, 0EFH, 0EFH    ; E= -62 to  -55
    DB  0EFH, 0F0H, 0F0H, 0F0H, 0F0H, 0F1H, 0F1H, 0F1H    ; E= -54 to  -47
    DB  0F2H, 0F2H, 0F2H, 0F3H, 0F3H, 0F3H, 0F3H, 0F4H    ; E= -46 to  -39
    DB  0F4H, 0F4H, 0F5H, 0F5H, 0F5H, 0F6H, 0F6H, 0F6H    ; E= -38 to  -31
    DB  0F6H, 0F7H, 0F7H, 0F7H, 0F8H, 0F8H, 0F8H, 0F9H    ; E= -30 to  -23
    DB  0F9H, 0F9H, 0F9H, 0FAH, 0FAH, 0FAH, 0FBH, 0FBH    ; E= -22 to  -15
    DB  0FBH, 0FCH, 0FCH, 0FCH, 0FCH, 0FDH, 0FDH, 0FDH    ; E= -14 to   -7
    DB  0FEH, 0FEH, 0FEH, 0FFH, 0FFH, 0FFH, 000H, 000H    ; E=  -6 to    1
    DB  000H, 000H, 001H, 001H, 001H, 002H, 002H, 002H    ; E=   2 to    9
    DB  003H, 003H, 003H, 003H, 004H, 004H, 004H, 005H    ; E=  10 to   17
    DB  005H, 005H, 006H, 006H, 006H, 006H, 007H, 007H    ; E=  18 to   25
    DB  007H, 008H, 008H, 008H, 009H, 009H, 009H, 009H    ; E=  26 to   33
    DB  00AH, 00AH, 00AH, 00BH, 00BH, 00BH, 00CH, 00CH    ; E=  34 to   41
    DB  00CH, 00CH, 00DH, 00DH, 00DH, 00EH, 00EH, 00EH    ; E=  42 to   49
    DB  00FH, 00FH, 00FH, 00FH, 010H, 010H, 010H, 011H    ; E=  50 to   57
    DB  011H, 011H, 012H, 012H, 012H, 012H, 013H, 013H    ; E=  58 to   65
    DB  013H, 014H, 014H, 014H, 015H, 015H, 015H, 015H    ; E=  66 to   73
    DB  016H, 016H, 016H, 017H, 017H, 017H, 018H, 018H    ; E=  74 to   81
    DB  018H, 018H, 019H, 019H, 019H, 01AH, 01AH, 01AH    ; E=  82 to   89
    DB  01BH, 01BH, 01BH, 01BH, 01CH, 01CH, 01CH, 01DH    ; E=  90 to   97
    DB  01DH, 01DH, 01EH, 01EH, 01EH, 01FH, 01FH, 01FH    ; E=  98 to  105
    DB  01FH, 020H, 020H, 020H, 021H, 021H, 021H, 022H    ; E= 106 to  113
    DB  022H, 022H, 022H, 023H, 023H, 023H, 024H, 024H    ; E= 114 to  121
    DB  024H, 025H, 025H, 025H, 025H, 026H               ; E= 122 to  127

FP_CONST_ONE:       DB  03FH,080H,000H,000H  ; 1.0
FP_CONST_NEGONE:    DB  0BFH,080H,000H,000H  ; -1.0
FP_CONST_TWO:       DB  040H,000H,000H,000H  ; 2.0
FP_CONST_HALF:      DB  03FH,000H,000H,000H  ; 0.5

FP_CONST_PI:        DB  040H,049H,00FH,0DBH  ; 3.14159265
FP_CONST_TWOPI:     DB  040H,0C9H,00FH,0DBH  ; 6.28318530
FP_CONST_HALFPI:    DB  03FH,0C9H,00FH,0DBH  ; 1.57079632
FP_CONST_QUARTERPI: DB  03FH,049H,00FH,0DBH  ; 0.78539816

FP_CONST_E:         DB  040H,02DH,0F8H,054H  ; 2.71828182
FP_CONST_LN2:       DB  03FH,031H,072H,018H  ; 0.69314718
FP_CONST_LN10:      DB  041H,013H,05DH,08EH  ; 2.30258509
FP_CONST_LOG2E:     DB  03FH,0B8H,0AAH,03BH  ; 1.44269504  (log2(e))
FP_CONST_LOG10E:    DB  03EH,0DEH,05FH,0DDH  ; 0.43429448  (log10(e))
FP_CONST_SQRT2:     DB  03FH,0B5H,004H,0F3H  ; 1.41421356
FP_CONST_INVSQRT2:  DB  03FH,035H,004H,0F3H  ; 0.70710678  (1/sqrt(2))

; Minimax polynomial coefficients for sin(x), x in [-pi/4, pi/4]
; sin(x) ~ x - x^3/6 + x^5/120 - x^7/5040
; Stored as: C1 (x coeff), C3 (x^3 coeff), C5 (x^5 coeff), C7 (x^7 coeff)
FP_SIN_C1:          DB  03FH,080H,000H,000H  ;  1.00000000
FP_SIN_C3:          DB  0BEH,0AAH,0AAH,0ABH  ; -0.16666667 (-1/6)
FP_SIN_C5:          DB  03CH,088H,088H,089H  ;  0.00833333 (1/120)
FP_SIN_C7:          DB  0BAH,0B6H,0C1H,06CH  ; -0.00019841 (-1/5040)

; Minimax polynomial coefficients for cos(x), x in [-pi/4, pi/4]
; cos(x) ~ 1 - x^2/2 + x^4/24 - x^6/720
FP_COS_C0:          DB  03FH,080H,000H,000H  ;  1.00000000
FP_COS_C2:          DB  0BFH,000H,000H,000H  ; -0.50000000 (-1/2)
FP_COS_C4:          DB  03DH,088H,088H,089H  ;  0.04166667 (1/24)
FP_COS_C6:          DB  0BBH,0B6H,0C1H,06CH  ; -0.00138889 (-1/720)

; Coefficients for exp(x), x in [-ln2/2, ln2/2]
; exp(x) ~ 1 + x + x^2/2 + x^3/6 + x^4/24 + x^5/120
FP_EXP_C0:          DB  03FH,080H,000H,000H  ;  1.00000000
FP_EXP_C1:          DB  03FH,080H,000H,000H  ;  1.00000000
FP_EXP_C2:          DB  03FH,000H,000H,000H  ;  0.50000000
FP_EXP_C3:          DB  03EH,0AAH,0AAH,0ABH  ;  0.16666667
FP_EXP_C4:          DB  03DH,088H,088H,089H  ;  0.04166667
FP_EXP_C5:          DB  03CH,088H,088H,089H  ;  0.00833333

; Coefficients for ln(x), x in [sqrt(2)/2, sqrt(2)]
; Uses ln(x) = 2*atanh((x-1)/(x+1)); atanh(y) ~ y + y^3/3 + y^5/5 + y^7/7
FP_LN_C1:           DB  040H,000H,000H,000H  ;  2.00000000
FP_LN_C3:           DB  040H,055H,055H,055H  ;  0.66666667 (2/3)
FP_LN_C5:           DB  03FH,09H,099H,09AH   ;  0.40000000 (2/5)
FP_LN_C7:           DB  03FH,024H,092H,049H  ;  0.28571429 (2/7)

; =============================================================================
; END FP_FOUNDATION.ASM
; =============================================================================