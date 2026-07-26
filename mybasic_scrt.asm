
  PAGE
  
  ; --------------------------------------------------
  ; 
  ; SCRT CALL ROUTINE
  ; 
  ; D IS PRESERVED 
  ;
  ; --------------------------------------------------

  SEP R_INTR_PC
  
P_SCRT_001_001_CALL:

  SEX R_INTR_PARM_STACK         ; SAVE D TO PARM STACK
  ;--
  STXD

  SEX R_INTR_CALL_STACK         ; SAVE LINK TO CALL STACK
  ;--
  GHI R_SCRT_LINK
  STXD
  GLO R_SCRT_LINK
  STXD
  
  GHI R_INTR_PC                 ; SET LINK TO INTR PC
  PHI R_SCRT_LINK
  GLO R_INTR_PC
  PLO R_SCRT_LINK
  
  LDA R_SCRT_LINK               ; SET NEW INTR PC FROM
  PHI R_INTR_PC                 ; LINK ADDRESS VALUE
  LDA R_SCRT_LINK
  PLO R_INTR_PC
  
  SEX R_INTR_PARM_STACK         ; RESTORE D FROM PARM STACK
  ;--
  IRX
  ;--
  LDX
  
  BR P_SCRT_001_001_CALL-1      ; GO TO CALL EXIT

  ; --------------------------------------------------
  ; 
  ; SCRT RETN ROUTINE
  ; 
  ; D IS PRESERVED 
  ;
  ; --------------------------------------------------

  SEP R_INTR_PC 

P_SCRT_001_002_RETN:

  SEX R_INTR_PARM_STACK         ; SAVE D TO PARM STACK
  ;--
  STXD
  
  GHI R_SCRT_LINK               ; COPY LINK TO INTR PC
  PHI R_INTR_PC
  GLO R_SCRT_LINK
  PLO R_INTR_PC
  
  SEX R_INTR_CALL_STACK        ; RESTORE LINK FROM CALL STACK
  ;--
  IRX
  ;--
  LDXA
  PLO R_SCRT_LINK
  LDX
  PHI R_SCRT_LINK

  SEX R_INTR_PARM_STACK         ; RESTORE D FROM PARM STACK
  ;--
  IRX
  ;--
  LDX
  
  BR P_SCRT_001_002_RETN-1      ; GO TO RETN EXIT
  