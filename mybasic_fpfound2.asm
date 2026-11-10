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
; On entry: R7 = FP stack pointer (TOS = operand to unpack)
; On exit:
;   R10.1   = sign (0x00 positive, 0x01 negative)
;   R12.1   = biased exponent (0x00-0xFF)
;   R13.1   = mantissa[22:16] with leading 1 restored (0x80-0xFF)
;   R13.0   = mantissa[15:8]
;   R14.1   = mantissa[7:0]
;   R14.0   = 0x00 (round/guard bits, cleared)
; Destroys: R11, R15
;
; Special cases:
;   Exponent=0xFF -> infinity or NaN: R15.1 set to 0xFF as error flag
;   Exponent=0x00 -> zero (denormals treated as zero): mantissa forced 0
; -----------------------------------------------------------------------------
FP_UNPACK:
            ; --- Set up R11 as walking pointer into TOS ---
            GHI     R7
            PHI     R11
            GLO     R7
            PLO     R11

            ; --- Byte 0: SEEEEEEE ---
            LDA     R11             ; D = byte 0, R11++
            PHI     R15             ; R15.1 = byte 0 (temp)

            ; Extract sign -> R10.1
            ANI     080H            ; isolate sign bit
            SHR                     ; shift to bit 0
            PHI     R10             ; R10.1 = sign (0 or 1)

            ; Extract biased exponent -> R12.1
            GHI     R15             ; restore byte 0
            ANI     07FH            ; isolate exponent[6:0] (low 7 bits)
            PLO     R15             ; save

            LDA     R11             ; D = byte 1, R11++
            PHI     R12             ; R12.1 = temp (byte 1 raw)
            ANI     080H            ; isolate exponent bit 7 (the high bit of byte 1)
            SHR                     ; -> bit 0
            ; R15.0 has exp[6:0], D has exp[7] in bit 0
            ; Combine: exponent = (exp[7] << 7) | exp[6:0]
            ; exp[7] is in D bit 0; shift left 7:
            SHL                     ; bit 0 -> bit 1
            SHL
            SHL
            SHL
            SHL
            SHL
            SHL                     ; bit 0 -> bit 7
            STR     R2              ; save to stack scratch
            GLO     R15             ; exp[6:0]
            OR                      ; combine
            PHI     R12             ; R12.1 = full biased exponent

            ; --- Check for special exponent values ---
            LDI     0FFH
            STR     R2
            GHI     R12
            SM                      ; D - [R2] = exponent - 0xFF
            LBZ     FP_UNPACK_INF   ; exponent == 0xFF -> Inf/NaN

            GHI     R12
            LBZ     FP_UNPACK_ZERO  ; exponent == 0x00 -> zero / denormal

            ; --- Normal number: restore leading 1 into mantissa ---
            ; Byte 1 low 7 bits = mantissa[22:16]
            GHI     R12             ; reuse? No -- we need byte 1 again.
            ; We already consumed byte 1 into R12. Recover mantissa[22:16]:
            ; byte 1 low 7 bits are mantissa[22:16].
            ; R12.1 holds the exponent. We saved byte 1 raw in R12.1 before
            ; overwriting -- actually we didn't save it cleanly. Use R11 which
            ; now points to byte 2. Back up one: we need byte 1's low 7 bits.
            ; Strategy: reread from R7+1.
            GHI     R7
            PHI     R11
            GLO     R7
            PLO     R11
            INC     R11             ; R11 -> byte 1
            LDA     R11             ; D = byte 1, R11 -> byte 2
            ANI     07FH            ; mantissa[22:16]
            ORI     080H            ; restore implied leading 1 -> bit 7
            PHI     R13             ; R13.1 = 1MMMMMMM

            ; Byte 2: mantissa[15:8]
            LDA     R11             ; D = byte 2, R11 -> byte 3
            PLO     R13             ; R13.0 = mantissa[15:8]

            ; Byte 3: mantissa[7:0]
            LDA     R11             ; D = byte 3
            PHI     R14             ; R14.1 = mantissa[7:0]

            ; Guard/round bits
            LDI     000H
            PLO     R14             ; R14.0 = 0x00

            ; Clear error flag
            PLO     R15             ; R15.0 = 0 (no error)
            PHI     R15             ; R15.1 = 0

            SEP     R5              ; RETURN

FP_UNPACK_ZERO:
            ; Zero (or denormal treated as zero)
            LDI     000H
            PHI     R10             ; sign = 0 (positive zero)
            PLO     R12
            PHI     R12             ; exponent = 0
            PLO     R13
            PHI     R13             ; mantissa = 0
            PLO     R14
            PHI     R14
            PLO     R15
            PHI     R15             ; no error flag
            SEP     R5

FP_UNPACK_INF:
            ; Infinity or NaN -- set error flag R15.1 = 0xFF
            LDI     0FFH
            PHI     R15             ; error flag
            LDI     000H
            PLO     R15
            SEP     R5              ; RETURN (caller checks R15.1)

; -----------------------------------------------------------------------------
; FP_PACK -- Pack unpacked value back to IEEE 754, push onto FP stack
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
; On exit:  packed IEEE 754 value pushed onto FP stack; R7 decremented by 4
; Destroys: R11, R15
;
; Uses RAM scratch area FP_PACK_BUF (4 bytes) to assemble result.
; -----------------------------------------------------------------------------

FP_PACK_BUF: DS  4              ; scratch buffer for pack

FP_PACK:
            ; --- Rounding ---
            ; Check R14.0 (guard bits) against 0x80
            GLO     R14             ; D = guard bits
            SMI     081H            ; D - 0x81; CF set if D < 0x81
            LBDF    FP_PACK_ROUND_UP    ; DF=1: D >= 0x81 -> round up
            ; D was < 0x81, check for exactly 0x80 (tie)
            GLO     R14
            SMI     080H
            LBNZ    FP_PACK_NO_ROUND    ; < 0x80 -> truncate
            ; Exactly 0x80: round up only if mantissa LSB (R14.1 bit 0) == 1
            GLO     R14             ; D = 0x80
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

            ; Mantissa overflowed (was 0x1FFFFFF -> 0x2000000):
            ; R13.1 is now 0x00 with carry out. Shift right and increment exp.
            LDI     080H
            PHI     R13             ; mantissa = 0x800000 (implicit 1)
            LDI     000H
            PLO     R13
            PHI     R14
            PLO     R14
            GHI     R12
            ADI     001H
            PHI     R12             ; exponent++
            ; Check overflow to infinity
            LBZ     FP_PACK_INF     ; exponent rolled to 0xFF+1=0x00? 
            SMI     0FFH
            LBZ     FP_PACK_INF

FP_PACK_NO_ROUND:
            ; --- Assemble byte 0: SEEEEEEE ---
            GHI     R10             ; D = sign (0 or 1)
            SHL                     ; -> bit 7
            STR     R2              ; save
            GHI     R12             ; D = biased exponent
            SHR                     ; exp bit 7 -> bit 6, bit 0 lost into DF
            ; We need exp[7:1] in bits [6:0] of byte 0 (plus sign in bit 7)
            ; Actually: byte0 = (sign<<7) | (exp>>1)
            ; DF now holds exp bit 0 (needed for byte 1)
            PHI     R15             ; R15.1 = exp>>1 (bits 6:0)
            LDI     000H
            PHI     R11             ; will hold exp[0] shifted
            GHI     R15
            ; Combine sign and exp[7:1]
            STR     R2
            GHI     R10
            SHL                     ; sign -> bit 7
            STR     R2              ; [R2] = sign<<7
            GHI     R15             ; exp>>1
            OR                      ; D = (sign<<7)|(exp>>1)
            PHI     R11             ; R11.1 = byte 0

            ; --- Assemble byte 1: EMMMMMMM ---
            ; E = exp bit 0 (DF from SHR above -- but we've lost it)
            ; Re-extract exp bit 0:
            GHI     R12
            ANI     001H            ; isolate exp[0]
            SHL                     ; -> bit 7 (the E bit of byte 1)
            STR     R2              ; save
            GHI     R13
            ANI     07FH            ; mantissa[22:16] (strip leading 1)
            OR                      ; combine with exp[0] in bit 7
            PLO     R11             ; R11.0 = byte 1

            ; --- Write bytes to FP_PACK_BUF ---
            LDI     HIGH(FP_PACK_BUF)
            PHI     R15
            LDI     LOW(FP_PACK_BUF)
            PLO     R15

            GHI     R11             ; byte 0
            STR     R15
            INC     R15
            GLO     R11             ; byte 1
            STR     R15
            INC     R15
            GLO     R13             ; byte 2: mantissa[15:8]
            STR     R15
            INC     R15
            GHI     R14             ; byte 3: mantissa[7:0]
            STR     R15

            ; --- Push buffer onto FP stack ---
            LDI     HIGH(FP_PACK_BUF)
            PHI     R10
            LDI     LOW(FP_PACK_BUF)
            PLO     R10
            SEP     R4
            DW      FP_PUSH         ; CALL FP_PUSH
            SEP     R5              ; RETURN

FP_PACK_INF:
            ; Pack +/- infinity
            GHI     R10             ; sign
            SHL
            ORI     07FH            ; byte 0 = S1111111
            PHI     R11
            LDI     080H            ; byte 1 = 10000000
            PLO     R11
            LDI     HIGH(FP_PACK_BUF)
            PHI     R15
            LDI     LOW(FP_PACK_BUF)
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
            LDI     HIGH(FP_PACK_BUF)
            PHI     R10
            LDI     LOW(FP_PACK_BUF)
            PLO     R10
            SEP     R4
            DW      FP_PUSH
            SEP     R5              ; RETURN

; -----------------------------------------------------------------------------
; FP_UNPACK2 -- Unpack two operands from FP stack (TOS and TOS-1)
; -----------------------------------------------------------------------------
; Convenience wrapper for binary operations (add, mul, etc.)
; Pops TOS into unpacked A, TOS-1 into unpacked B.
;
; On exit:
;   Operand A (original TOS):
;     R10.1 = sign_A
;     R12.1 = exp_A
;     R13   = mantissa_A high word
;     R14   = mantissa_A low word (R14.0=guard)
;
;   Operand B (original TOS-1) stored in FP_UNPACK2_B scratch area:
;     FP_U2_SIGN  DB   sign_B
;     FP_U2_EXP   DB   exp_B
;     FP_U2_MHHI  DB   mantissa_B[22:16] with leading 1
;     FP_U2_MHLO  DB   mantissa_B[15:8]
;     FP_U2_MLLO  DB   mantissa_B[7:0]
;
; Destroys: R11, R15
; -----------------------------------------------------------------------------
FP_U2_SIGN: DB  0
FP_U2_EXP:  DB  0
FP_U2_MHHI: DB  0
FP_U2_MHLO: DB  0
FP_U2_MLLO: DB  0

FP_UNPACK2:
            ; -----------------------------------------------------------------
            ; Step 1: Unpack TOS (operand A) into working registers.
            ;         FP_UNPACK reads from [R7] without modifying R7.
            ; -----------------------------------------------------------------
            SEP     R4
            DW      FP_UNPACK       ; R10.1=sign_A R12.1=exp_A R13:R14=mant_A

            ; -----------------------------------------------------------------
            ; Step 2: Save unpacked A onto the R2 stack before we disturb
            ;         anything.  STXD stores D at [R2] then decrements R2.
            ;
            ; Save in REVERSE restore order so that after 5 STXDs + 1 IRX,
            ; R2 points at sign_A (the first byte we want to restore).
            ; Restore uses LDXA x4 then LDX, leaving R2 at its original value.
            ;
            ; Memory layout after 5 STXDs (N = original R2):
            ;   N-4: sign_A        <- IRX leaves R2 here
            ;   N-3: exp_A
            ;   N-2: mant_A[22:16]
            ;   N-1: mant_A[15:8]
            ;   N:   mant_A[7:0]   <- LDX (no increment) reads this last
            ; -----------------------------------------------------------------
            GHI     R14             ; mant_A[7:0]   (saved first = highest addr)
            STXD
            GLO     R13             ; mant_A[15:8]
            STXD
            GHI     R13             ; mant_A[22:16] with leading 1
            STXD
            GHI     R12             ; exp_A
            STXD
            GHI     R10             ; sign_A        (saved last = lowest addr)
            STXD
            ; R2 now points one below sign_A (at N-5).

            ; -----------------------------------------------------------------
            ; Step 3: Advance R7 by 4 to discard TOS (operand A) from the
            ;         FP stack.  We do this directly rather than calling
            ;         FP_POP so that R10 is not disturbed.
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
            ; Step 4: Unpack new TOS (operand B) into working registers.
            ;         R7 now points at operand B.
            ; -----------------------------------------------------------------
            SEP     R4
            DW      FP_UNPACK       ; R10.1=sign_B R12.1=exp_B R13:R14=mant_B

            ; -----------------------------------------------------------------
            ; Step 5: Save unpacked B into the FP_U2 scratch area in RAM.
            ;         R11 walks through the 5 scratch bytes.
            ; -----------------------------------------------------------------
            LDI     HIGH(FP_U2_SIGN)
            PHI     R11
            LDI     LOW(FP_U2_SIGN)
            PLO     R11
            GHI     R10
            STR     R11             ; FP_U2_SIGN = sign_B
            INC     R11
            GHI     R12
            STR     R11             ; FP_U2_EXP  = exp_B
            INC     R11
            GHI     R13
            STR     R11             ; FP_U2_MHHI = mant_B[22:16]
            INC     R11
            GLO     R13
            STR     R11             ; FP_U2_MHLO = mant_B[15:8]
            INC     R11
            GHI     R14
            STR     R11             ; FP_U2_MLLO = mant_B[7:0]

            ; -----------------------------------------------------------------
            ; Step 6: Advance R7 by 4 to discard operand B from FP stack.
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
            ; Step 7: Restore unpacked A from the R2 stack.
            ;         IRX increments R2 to point at sign_A (lowest address).
            ;         LDXA loads and increments for first 4 bytes.
            ;         LDX (no increment) reads the last byte, leaving R2
            ;         pointing at mant_A[7:0] address N -- which is the
            ;         original R2 value before the STXDs. Stack restored. ✓
            ; -----------------------------------------------------------------
            IRX                     ; R2 = N-4, points at sign_A
            LDXA                    ; D = sign_A,        R2 = N-3
            PHI     R10
            LDXA                    ; D = exp_A,         R2 = N-2
            PHI     R12
            LDXA                    ; D = mant_A[22:16], R2 = N-1
            PHI     R13
            LDXA                    ; D = mant_A[15:8],  R2 = N
            PLO     R13
            LDX                     ; D = mant_A[7:0],   R2 = N (unchanged)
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

FP_CONST_ZERO:      DB  000H,000H,000H,000H  ; 0.0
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