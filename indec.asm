.MODEL SMALL
.STACK 
.CODE
MAIN PROC
    CALL INDEC
    PUSH AX
    
    MOV AH, 2
    MOV DL, 0DH
    INT 21H
    MOV DL, 0AH
    INT 21H
    
    POP AX
    CALL OUTDEC
    
    MOV AH, 4CH
    INT 21H
    MAIN ENDP


INDEC PROC
;reads a number in range -32768 to 32767
;input: none 
; output: AX • binary equivalent of number
    PUSH BX
    PUSH CX
    PUSH DX
    
;PRINT PROMT
@BEGIN:
    MOV AH, 2
    MOV DL, '?'
    INT 21H
;total = 0
    XOR BX, BX
;negative = false
    XOR CX, CX
;read a character
    MOV AH, 1 
    INT 21H      ;CHARACTER IN AL
;case character of 
    CMP AL,'-'   ;minus sign?
    JE @MINUS
    CMP AL, '+'
    JE @PLUS
    JMP @REPEAT2
@MINUS:
     MOV CX, 1
@PLUS:
     INT 21H
     ;END CASE
@REPEAT2:
     ;IF CHARACTER IS BETWEEN 0 AND 9
     CMP AL, '0'
     JNGE @NOT_DIGIT
     CMP AL, '9'
     JNLE @NOT_DIGIT
     ;CONVERT CHARACTER TO A DIGIT
     AND AX, 000FH
     PUSH AX
     ;TOTAL = TOTAL x 10 + DIGIT
     MOV AX, 10
     MUL BX
     POP BX
     ADD BX, AX
     ;READ A CHARACTER
     MOV AH, 1
     INT 21H
     CMP AL, 0DH
     JNE @REPEAT2
     ;UNTIL CR
     MOV AX, BX
     ;IF NEGATIVE
     OR CX,CX
     JE @EXIT
     NEG AX
@EXIT:
     POP DX
     POP CX
     POP BX
     RET
@NOT_DIGIT:
     MOV AH,2
     MOV DL,0DH
     INT 21H
     MOV DL, 0AH
     INT 21H
     JMP @BEGIN
INDEC ENDP


OUTDEC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    ;IF AX<0
    OR AX, AX ;AX<0?
    JGE @END_IF1
    PUSH AX
    MOV DL, '-'
    MOV AH, 2
    INT 21H
    POP AX
    NEG AX
    
@END_IF1:
    ;GET DECIMAL DIGIT
    XOR CX, CX
    MOV BX, 10D
    
@REPEAT1:
    XOR DX, DX 
    DIV BX
    PUSH DX
    INC CX
    
    OR AX, AX
    JNE @REPEAT1
    
    MOV AH, 2
@PRINT_LOOP:
    POP DX
    OR DL, 30H
    INT 21H
    LOOP @PRINT_LOOP
    
    POP DX
    POP CX
    POP BX
    POP AX
    RET
OUTDEC ENDP
END MAIN
    