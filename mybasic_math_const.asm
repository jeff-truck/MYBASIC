  PAGE

; --------------------------------------------------
;
; BASE 10 CONSTANTS
;
MYB_MATH_BASE10_VALUES:
  WORD $0000, $0001               ;             1  0
  WORD $0000, $000A               ;            10  1
  WORD $0000, $0064               ;           100  2
  WORD $0000, $03E8               ;         1,000  3
  WORD $0000, $2710               ;        10,000  4
  WORD $0001, $86A0               ;       100,000  5
  WORD $000F, $4240               ;     1,000,000  6
  WORD $0098, $9680               ;    10,000,000  7
  WORD $05F5, $E100               ;   100,000,000  8
  WORD $3B9A, $CA00               ; 1,000,000,000  9
  
; -----------------------------------------------------------------------------
; FLOATING POINT CONSTANTS TABLE
; -----------------------------------------------------------------------------
; ALL VALUES ARE IEEE 754 SINGLE-PRECISION, BIG-ENDIAN.
; LOAD WITH FP_PUSH_LIT OR BY POINTING R10 AT THE LABEL AND CALLING FP_PUSH.
; -----------------------------------------------------------------------------

FP_CONST_ZERO:      BYTE  $00,$00,$00,$00  ; 0.0
FP_CONST_ONE:       BYTE  $3F,$80,$00,$00  ; 1.0
FP_CONST_NEGONE:    BYTE  $BF,$80,$00,$00  ; -1.0
FP_CONST_TWO:       BYTE  $40,$00,$00,$00  ; 2.0
FP_CONST_HALF:      BYTE  $3F,$00,$00,$00  ; 0.5

FP_CONST_PI:        BYTE  $40,$49,$0F,$DB  ; 3.14159265
FP_CONST_TWOPI:     BYTE  $40,$C9,$0F,$DB  ; 6.28318530
FP_CONST_HALFPI:    BYTE  $3F,$C9,$0F,$DB  ; 1.57079632
FP_CONST_QUARTERPI: BYTE  $3F,$49,$0F,$DB  ; 0.78539816

FP_CONST_E:         BYTE  $40,$2D,$F8,$54  ; 2.71828182
FP_CONST_LN2:       BYTE  $3F,$31,$72,$18  ; 0.69314718
FP_CONST_LN10:      BYTE  $41,$13,$5D,$8E  ; 2.30258509
FP_CONST_LOG2E:     BYTE  $3F,$B8,$AA,$3B  ; 1.44269504  (LOG2(E))
FP_CONST_LOG10E:    BYTE  $3E,$DE,$5F,$DD  ; 0.43429448  (LOG10(E))
FP_CONST_SQRT2:     BYTE  $3F,$B5,$04,$F3  ; 1.41421356
FP_CONST_INVSQRT2:  BYTE  $3F,$35,$04,$F3  ; 0.70710678  (1/SQRT(2))

; MINIMAX POLYNOMIAL COEFFICIENTS FOR SIN(X), X IN [-PI/4, PI/4]
; SIN(X) ~ X - X^3/6 + X^5/120 - X^7/5040
; STORED AS: C1 (X COEFF), C3 (X^3 COEFF), C5 (X^5 COEFF), C7 (X^7 COEFF)
FP_SIN_C1:          BYTE  $3F,$80,$00,$00  ;  1.00000000
FP_SIN_C3:          BYTE  $BE,$AA,$AA,$AB  ; -0.16666667 (-1/6)
FP_SIN_C5:          BYTE  $3C,$88,$88,$89  ;  0.00833333 (1/120)
FP_SIN_C7:          BYTE  $BA,$B6,$C1,$6C  ; -0.00019841 (-1/5040)

; MINIMAX POLYNOMIAL COEFFICIENTS FOR COS(X), X IN [-PI/4, PI/4]
; COS(X) ~ 1 - X^2/2 + X^4/24 - X^6/720
FP_COS_C0:          BYTE  $3F,$80,$00,$00  ;  1.00000000
FP_COS_C2:          BYTE  $BF,$00,$00,$00  ; -0.50000000 (-1/2)
FP_COS_C4:          BYTE  $3D,$88,$88,$89  ;  0.04166667 (1/24)
FP_COS_C6:          BYTE  $BB,$B6,$C1,$6C  ; -0.00138889 (-1/720)

; COEFFICIENTS FOR EXP(X), X IN [-LN2/2, LN2/2]
; EXP(X) ~ 1 + X + X^2/2 + X^3/6 + X^4/24 + X^5/120
FP_EXP_C0:          BYTE  $3F,$80,$00,$00  ;  1.00000000
FP_EXP_C1:          BYTE  $3F,$80,$00,$00  ;  1.00000000
FP_EXP_C2:          BYTE  $3F,$00,$00,$00  ;  0.50000000
FP_EXP_C3:          BYTE  $3E,$AA,$AA,$AB  ;  0.16666667
FP_EXP_C4:          BYTE  $3D,$88,$88,$89  ;  0.04166667
FP_EXP_C5:          BYTE  $3C,$88,$88,$89  ;  0.00833333

; COEFFICIENTS FOR LN(X), X IN [SQRT(2)/2, SQRT(2)]
; USES LN(X) = 2*ATANH((X-1)/(X+1)); ATANH(Y) ~ Y + Y^3/3 + Y^5/5 + Y^7/7
FP_LN_C1:           BYTE  $40,$00,$00,$00  ;  2.00000000
FP_LN_C3:           BYTE  $40,$55,$55,$55  ;  0.66666667 (2/3)
FP_LN_C5:           BYTE  $3F,09H,$99,$9A   ;  0.40000000 (2/5)
FP_LN_C7:           BYTE  $3F,$24,$92,$49  ;  0.28571429 (2/7)

FP_CONST_TEN:
  BYTE $41,$20,$00,$00       ; 10.0 = 0x41200000

; DECIMAL EXPONENT LOOKUP TABLE
; INDEX = UNBIASED BINARY EXPONENT + 126
; ENTRY = FLOOR(E * LOG10(2)) = MINIMUM DECIMAL EXPONENT FOR THAT BINARY EXPONENT
; 254 ENTRIES COVERING UNBIASED EXPONENTS -126 TO +127
;
; USAGE:
;   UNBIASED_EXP = BIASED_EXP - 127
;   INDEX = UNBIASED_EXP + 126
;   D = FP_DECEXP_TAB[INDEX]   (SIGNED BYTE, TWO'S COMPLEMENT)
;   IF ACTUAL VALUE >= 10^(D+1): D = D + 1  (SCALING CORRECTION)
;
FP_DECEXP_TAB:
  BYTE $DA, $DA, $DA, $DA, $DB, $DB, $DB, $DC    ; E=-126 TO -119
  BYTE $DC, $DC, $DD, $DD, $DD, $DD, $DE, $DE    ; E=-118 TO -111
  BYTE $DE, $DF, $DF, $DF, $E0, $E0, $E0, $E0    ; E=-110 TO -103
  BYTE $E1, $E1, $E1, $E2, $E2, $E2, $E3, $E3    ; E=-102 TO  -95
  BYTE $E3, $E4, $E4, $E4, $E4, $E5, $E5, $E5    ; E= -94 TO  -87
  BYTE $E6, $E6, $E6, $E7, $E7, $E7, $E7, $E8    ; E= -86 TO  -79
  BYTE $E8, $E8, $E9, $E9, $E9, $EA, $EA, $EA    ; E= -78 TO  -71
  BYTE $EA, $EB, $EB, $EB, $EC, $EC, $EC, $ED    ; E= -70 TO  -63
  BYTE $ED, $ED, $ED, $EE, $EE, $EE, $EF, $EF    ; E= -62 TO  -55
  BYTE $EF, $F0, $F0, $F0, $F0, $F1, $F1, $F1    ; E= -54 TO  -47
  BYTE $F2, $F2, $F2, $F3, $F3, $F3, $F3, $F4    ; E= -46 TO  -39
  BYTE $F4, $F4, $F5, $F5, $F5, $F6, $F6, $F6    ; E= -38 TO  -31
  BYTE $F6, $F7, $F7, $F7, $F8, $F8, $F8, $F9    ; E= -30 TO  -23
  BYTE $F9, $F9, $F9, $FA, $FA, $FA, $FB, $FB    ; E= -22 TO  -15
  BYTE $FB, $FC, $FC, $FC, $FC, $FD, $FD, $FD    ; E= -14 TO   -7
  BYTE $FE, $FE, $FE, $FF, $FF, $FF, $00, $00    ; E=  -6 TO    1
  BYTE $00, $00, $01, $01, $01, $02, $02, $02    ; E=   2 TO    9
  BYTE $03, $03, $03, $03, $04, $04, $04, $05    ; E=  10 TO   17
  BYTE $05, $05, $06, $06, $06, $06, $07, $07    ; E=  18 TO   25
  BYTE $07, $08, $08, $08, $09, $09, $09, $09    ; E=  26 TO   33
  BYTE $0A, $0A, $0A, $0B, $0B, $0B, $0C, $0C    ; E=  34 TO   41
  BYTE $0C, $0C, $0D, $0D, $0D, $0E, $0E, $0E    ; E=  42 TO   49
  BYTE $0F, $0F, $0F, $0F, $10, $10, $10, $11    ; E=  50 TO   57
  BYTE $11, $11, $12, $12, $12, $12, $13, $13    ; E=  58 TO   65
  BYTE $13, $14, $14, $14, $15, $15, $15, $15    ; E=  66 TO   73
  BYTE $16, $16, $16, $17, $17, $17, $18, $18    ; E=  74 TO   81
  BYTE $18, $18, $19, $19, $19, $1A, $1A, $1A    ; E=  82 TO   89
  BYTE $1B, $1B, $1B, $1B, $1C, $1C, $1C, $1D    ; E=  90 TO   97
  BYTE $1D, $1D, $1E, $1E, $1E, $1F, $1F, $1F    ; E=  98 TO  105
  BYTE $1F, $20, $20, $20, $21, $21, $21, $22    ; E= 106 TO  113
  BYTE $22, $22, $22, $23, $23, $23, $24, $24    ; E= 114 TO  121
  BYTE $24, $25, $25, $25, $25, $26              ; E= 122 TO  127  
  
; ; POWERS OF 5 TABLE FOR FLOAT-TO-DECIMAL SCALING
; ; EACH ENTRY IS 4 BYTES BIG-ENDIAN, 5^1 THROUGH 5^13
; ; 5^13 = 1,220,703,125 IS THE LARGEST POWER OF 5 FITTING IN 32 BITS
; ; FOR D > 13: APPLY 5^13 FIRST, THEN REMAINDER FROM THIS TABLE
; ; FOR D > 26: APPLY 5^13 TWICE, THEN REMAINDER FROM THIS TABLE
; ;
; FP_POW5_TAB:
  ; BYTE $00,$00,$00,$05    ; 5^ 1 =            5
  ; BYTE $00,$00,$00,$19    ; 5^ 2 =           25
  ; BYTE $00,$00,$00,$7D    ; 5^ 3 =          125
  ; BYTE $00,$00,$02,$71    ; 5^ 4 =          625
  ; BYTE $00,$00,$0C,$35    ; 5^ 5 =         3125
  ; BYTE $00,$00,$3D,$09    ; 5^ 6 =        15625
  ; BYTE $00,$01,$31,$2D    ; 5^ 7 =        78125
  ; BYTE $00,$05,$F5,$E1    ; 5^ 8 =       390625
  ; BYTE $00,$1D,$CD,$65    ; 5^ 9 =      1953125
  ; BYTE $00,$95,$02,$F9    ; 5^10 =      9765625
  ; BYTE $02,$E9,$0E,$DD    ; 5^11 =     48828125
  ; BYTE $0E,$8D,$4A,$51    ; 5^12 =    244140625
  ; BYTE $48,$C2,$73,$95    ; 5^13 =   1220703125
  
FP_POW10_TAB:
  BYTE $3F,$80,$00,$00   ; 10^ 0 = 1.0
  BYTE $41,$20,$00,$00   ; 10^ 1 = 10.0
  BYTE $42,$C8,$00,$00   ; 10^ 2 = 100.0
  BYTE $44,$7A,$00,$00   ; 10^ 3 = 1000.0
  BYTE $46,$1C,$40,$00   ; 10^ 4
  BYTE $47,$C3,$50,$00   ; 10^ 5
  BYTE $49,$74,$24,$00   ; 10^ 6
  BYTE $4B,$18,$96,$80   ; 10^ 7
  BYTE $4C,$BE,$BC,$20   ; 10^ 8
  BYTE $4E,$6E,$6B,$28   ; 10^ 9
  BYTE $50,$15,$02,$F9   ; 10^10
  BYTE $51,$BA,$43,$B7   ; 10^11
  BYTE $53,$68,$D4,$A5   ; 10^12
  BYTE $55,$11,$84,$E7   ; 10^13
  BYTE $56,$B5,$E6,$21   ; 10^14
  BYTE $58,$63,$5F,$A9   ; 10^15
  BYTE $5A,$0E,$1B,$CA   ; 10^16
  BYTE $5B,$B1,$A2,$BC   ; 10^17
  BYTE $5D,$5E,$0B,$6B   ; 10^18
  BYTE $5F,$0A,$C7,$23   ; 10^19
  BYTE $60,$AD,$78,$EC   ; 10^20
  BYTE $62,$58,$D7,$27   ; 10^21
  BYTE $64,$07,$86,$78   ; 10^22
  BYTE $65,$A9,$68,$16   ; 10^23
  BYTE $67,$53,$C2,$1C   ; 10^24
  BYTE $69,$04,$59,$51   ; 10^25
  BYTE $6A,$A5,$6F,$A6   ; 10^26
  BYTE $6C,$4E,$CB,$8F   ; 10^27
  BYTE $6E,$01,$3F,$39   ; 10^28
  BYTE $6F,$A1,$8F,$08   ; 10^29
  BYTE $71,$49,$F2,$CA   ; 10^30
  BYTE $72,$FC,$6F,$7C   ; 10^31
  BYTE $74,$9D,$C5,$AE   ; 10^32
  BYTE $76,$45,$37,$19   ; 10^33
  BYTE $77,$F6,$84,$DF   ; 10^34
  BYTE $79,$9A,$13,$0C   ; 10^35
  BYTE $7B,$40,$97,$CE   ; 10^36
  BYTE $7C,$F0,$BD,$C2   ; 10^37
  BYTE $7E,$96,$76,$99   ; 10^38

; FP_POW10N_TAB:
  ; BYTE $3D,$CC,$CC,$CD   ; 10^-1
  ; BYTE $3C,$23,$D7,$0A   ; 10^-2
  ; BYTE $3A,$83,$12,$6F   ; 10^-3
  ; BYTE $38,$D1,$B7,$17   ; 10^-4
  ; BYTE $37,$27,$C5,$AC   ; 10^-5
  ; BYTE $35,$86,$37,$BD   ; 10^-6
  ; BYTE $33,$D6,$BF,$95   ; 10^-7
  ; BYTE $32,$2B,$CC,$77   ; 10^-8
  ; BYTE $30,$89,$70,$5F   ; 10^-9
  ; BYTE $2E,$DB,$E6,$FF   ; 10^-10
  ; BYTE $2D,$2F,$EB,$FF   ; 10^-11
  ; BYTE $2B,$8C,$BC,$CC   ; 10^-12
  ; BYTE $29,$E1,$2E,$13   ; 10^-13
  ; BYTE $28,$34,$24,$DC   ; 10^-14
  ; BYTE $26,$90,$1D,$7D   ; 10^-15
  ; BYTE $24,$E6,$95,$95   ; 10^-16
  ; BYTE $23,$38,$77,$AA   ; 10^-17
  ; BYTE $21,$93,$92,$EF   ; 10^-18
  ; BYTE $1F,$EC,$1E,$4A   ; 10^-19
  ; BYTE $1E,$3C,$E5,$08   ; 10^-20
  ; BYTE $1C,$97,$1D,$A0   ; 10^-21
  ; BYTE $1A,$F1,$C9,$01   ; 10^-22
  ; BYTE $19,$41,$6D,$9A   ; 10^-23
  ; BYTE $17,$9A,$BE,$15   ; 10^-24
  ; BYTE $15,$F7,$96,$88   ; 10^-25
  ; BYTE $14,$46,$12,$06   ; 10^-26
  ; BYTE $12,$9E,$74,$D2   ; 10^-27
  ; BYTE $10,$FD,$87,$B6   ; 10^-28
  ; BYTE $0F,$4A,$D2,$F8   ; 10^-29
  ; BYTE $0D,$A2,$42,$60   ; 10^-30
  ; BYTE $0C,$01,$CE,$B3   ; 10^-31
  ; BYTE $0A,$4F,$B1,$1F   ; 10^-32
  ; BYTE $08,$A6,$27,$4C   ; 10^-33
  ; BYTE $07,$04,$EC,$3D   ; 10^-34
  ; BYTE $05,$54,$AD,$2E   ; 10^-35
  ; BYTE $03,$AA,$24,$25   ; 10^-36
  ; BYTE $02,$08,$1C,$EA   ; 10^-37
  ; BYTE $00,$6C,$E3,$EE   ; 10^-38
  
; FP_DIGIT_TAB:
  ; BYTE $00,$00,$00,$00   ; 0.0
  ; BYTE $3F,$80,$00,$00   ; 1.0
  ; BYTE $40,$00,$00,$00   ; 2.0
  ; BYTE $40,$40,$00,$00   ; 3.0
  ; BYTE $40,$80,$00,$00   ; 4.0
  ; BYTE $40,$A0,$00,$00   ; 5.0
  ; BYTE $40,$C0,$00,$00   ; 6.0
  ; BYTE $40,$E0,$00,$00   ; 7.0
  ; BYTE $41,$00,$00,$00   ; 8.0
  ; BYTE $41,$10,$00,$00   ; 9.0  
  
  ; --------------------------------------------------
  ;
  ; FP_X10_LO / FP_X10_HI
  ;
  ; MULTIPLY-BY-10 LOOKUP TABLES FOR FP_PRINT (380)
  ;   FP_X10_LO[B] = LOW(B * 10)
  ;   FP_X10_HI[B] = HIGH(B * 10)   (0..9)
  ;
  ; MUST BE IN THE CODE PAGE (READ VIA R10 MAPPED
  ; TO MYB_INT_CODE_PG) AND EACH TABLE MUST START
  ; ON A $xx00 BOUNDARY. FP_X10_HI MUST FOLLOW
  ; FP_X10_LO DIRECTLY (FP_X10_LO + $100).
  ;
  ; PLACE WHERE NOTHING CAN FALL THROUGH INTO IT
  ; (E.G. WITH THE OTHER FP CONSTANT TABLES).
  ; --------------------------------------------------

  PAGE

FP_X10_LO:
  BYTE $00,$0A,$14,$1E,$28,$32,$3C,$46,$50,$5A,$64,$6E,$78,$82,$8C,$96   ; 00-0F
  BYTE $A0,$AA,$B4,$BE,$C8,$D2,$DC,$E6,$F0,$FA,$04,$0E,$18,$22,$2C,$36   ; 10-1F
  BYTE $40,$4A,$54,$5E,$68,$72,$7C,$86,$90,$9A,$A4,$AE,$B8,$C2,$CC,$D6   ; 20-2F
  BYTE $E0,$EA,$F4,$FE,$08,$12,$1C,$26,$30,$3A,$44,$4E,$58,$62,$6C,$76   ; 30-3F
  BYTE $80,$8A,$94,$9E,$A8,$B2,$BC,$C6,$D0,$DA,$E4,$EE,$F8,$02,$0C,$16   ; 40-4F
  BYTE $20,$2A,$34,$3E,$48,$52,$5C,$66,$70,$7A,$84,$8E,$98,$A2,$AC,$B6   ; 50-5F
  BYTE $C0,$CA,$D4,$DE,$E8,$F2,$FC,$06,$10,$1A,$24,$2E,$38,$42,$4C,$56   ; 60-6F
  BYTE $60,$6A,$74,$7E,$88,$92,$9C,$A6,$B0,$BA,$C4,$CE,$D8,$E2,$EC,$F6   ; 70-7F
  BYTE $00,$0A,$14,$1E,$28,$32,$3C,$46,$50,$5A,$64,$6E,$78,$82,$8C,$96   ; 80-8F
  BYTE $A0,$AA,$B4,$BE,$C8,$D2,$DC,$E6,$F0,$FA,$04,$0E,$18,$22,$2C,$36   ; 90-9F
  BYTE $40,$4A,$54,$5E,$68,$72,$7C,$86,$90,$9A,$A4,$AE,$B8,$C2,$CC,$D6   ; A0-AF
  BYTE $E0,$EA,$F4,$FE,$08,$12,$1C,$26,$30,$3A,$44,$4E,$58,$62,$6C,$76   ; B0-BF
  BYTE $80,$8A,$94,$9E,$A8,$B2,$BC,$C6,$D0,$DA,$E4,$EE,$F8,$02,$0C,$16   ; C0-CF
  BYTE $20,$2A,$34,$3E,$48,$52,$5C,$66,$70,$7A,$84,$8E,$98,$A2,$AC,$B6   ; D0-DF
  BYTE $C0,$CA,$D4,$DE,$E8,$F2,$FC,$06,$10,$1A,$24,$2E,$38,$42,$4C,$56   ; E0-EF
  BYTE $60,$6A,$74,$7E,$88,$92,$9C,$A6,$B0,$BA,$C4,$CE,$D8,$E2,$EC,$F6   ; F0-FF

FP_X10_HI:
  BYTE $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00   ; 00-0F
  BYTE $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01   ; 10-1F
  BYTE $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01   ; 20-2F
  BYTE $01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02   ; 30-3F
  BYTE $02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03   ; 40-4F
  BYTE $03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03   ; 50-5F
  BYTE $03,$03,$03,$03,$03,$03,$03,$04,$04,$04,$04,$04,$04,$04,$04,$04   ; 60-6F
  BYTE $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04   ; 70-7F
  BYTE $05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05   ; 80-8F
  BYTE $05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$06,$06,$06,$06,$06,$06   ; 90-9F
  BYTE $06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06   ; A0-AF
  BYTE $06,$06,$06,$06,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07   ; B0-BF
  BYTE $07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$08,$08,$08   ; C0-CF
  BYTE $08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08   ; D0-DF
  BYTE $08,$08,$08,$08,$08,$08,$08,$09,$09,$09,$09,$09,$09,$09,$09,$09   ; E0-EF
  BYTE $09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09   ; F0-FF