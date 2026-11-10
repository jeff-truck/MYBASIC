;=========================================================
; UNIFIED BASIC INTERPRETER FOR RCA 1802
;  - Code resides in bank 2
;  - OS enters with R3 as PC, mapped to bank 2
;  - R1 reserved for interrupts (unused)
;  - R2 reserved as stack pointer (unused)
;=========================================================

        ORG 0000h

;---------------------------------------------------------
; CONSTANTS AND BASE ADDRESSES
;---------------------------------------------------------
MMU_ADDR     EQU 3Ch
UART_ADDR    EQU 02h          ; adjust if your UART differs

PROGRAM_BASE EQU 2000h        ; Bank 3: tokenized BASIC program
INPUT_BASE   EQU 0100h        ; Bank 5: line input buffer
VAR_BASE     EQU 0000h        ; Bank 4: A..Z variables (16-bit)

T_PRINT      EQU 80h
T_GOTO       EQU 81h
T_CONST      EQU 90h

;---------------------------------------------------------
; REGISTER ROLES (FINAL)
;---------------------------------------------------------
; R0  - unused / DMA
; R1  - RESERVED for interrupt code (do not touch)
; R2  - RESERVED as stack pointer (do not touch)
; R3  - INTERPRETER PC (OS-provided, code in bank 2)
; R4  - Program pointer (walks program in bank 3)
; R5  - Token pointer / scratch (bank 6)
; R6  - Input buffer pointer (bank 5)
; R7  - UART I/O routines (bank 2)
;---------------------------------------------------------


;=========================================================
; MODULE A — MMU INITIALIZATION (OS-COMPATIBLE)
;=========================================================
; Assumptions:
;  - OS has already mapped R3 → bank 2 for interpreter code.
;  - We do NOT touch R1 or R2.
;  - We configure only R4, R5, R6, R7.
;=========================================================

MMU_INIT:

            SEX R3
            
            ;---------------------------------------------
            ; R4 → bank 4 (variables A..Z)
            ;---------------------------------------------
            OUT 1
            DB  MMU_ADDR
            OUT 7
            DB  44h          ; (4 << 4) | 4
            OUT 4
            DB  00h

            ;---------------------------------------------
            ; R5 → bank 6 (token pointer / scratch)
            ;---------------------------------------------
            OUT 1
            DB  MMU_ADDR
            OUT 7
            DB  56h          ; (5 << 4) | 6
            OUT 4
            DB  00h

            ;---------------------------------------------
            ; R6 → bank 5 (input buffer)
            ;---------------------------------------------
            OUT 1
            DB  MMU_ADDR
            OUT 7
            DB  65h          ; (6 << 4) | 5
            OUT 4
            DB  00h

            ;---------------------------------------------
            ; R7 → bank 2 (UART routines + helpers)
            ;  Code is in bank 2, same as R3's bank.
            ;---------------------------------------------
            OUT 1
            DB  MMU_ADDR
            OUT 7
            DB  72h          ; (7 << 4) | 2
            OUT 4
            DB  00h

            ;---------------------------------------------
            ; Jump into BASIC_START using R3 as PC
            ;  (OS already uses R3 as PC; we now redirect it)
            ;---------------------------------------------
            ; LDI  HIGH BASIC_START
            ; PHI  R3
            ; LDI  LOW  BASIC_START
            ; PLO  R3
            ; SEP  R3
            
            LBR BASIC_START
