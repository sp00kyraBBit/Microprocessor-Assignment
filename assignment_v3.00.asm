.MODEL SMALL
.STACK 100H

.DATA
MSG1 DB "NUMBER OF ITEMS: $"
MSG2 DB 0AH,0DH,"NAME: $"
MSG3 DB 0AH,0DH,"PRICE: $"
MSG4 DB 0AH,0DH,"SORTED LIST: $"
MSG5 DB 0AH,0DH,"BINARY SEARCHED LIST: $" 
NW DB 0AH,0DH,"$"

ITM_NM DB 256 DUP(?)
PRICE DW 256 DUP(?)
INDEX DW 256 DUP(?)
ITER DW ?      


.CODE

MAIN PROC
    ;importing all the variables to data segment
    MOV AX, @DATA
    MOV DS, AX
    
    ;clearing all the general register and pointers
    XOR AX, AX
    XOR BX, BX
    XOR CX, CX
    XOR DX, DX
    XOR SI, SI
    XOR DI, DI
    
    ;Number of items prompt
    LEA DX, MSG1
    MOV AH, 9 
    INT 21H
    
    ;Take number of items input
    CALL INDEC
    MOV ITER, AX   ;Store number of items in ITER variable
    
    XOR AX, AX    ; Clear AX register
    
    MOV INDEX[0], 0   ; Initialize the index array

;Asking For item name    
    IN_PROMPT:
    MOV AH,9
    LEA DX, MSG2
    INT 21H

;Storitng Item Name    
    IN_STRING:
    MOV AH, 1
    INT 21H
    MOV ITM_NM[DI], AL  ;Storing each character one by one in ITM_NM array
    INC DI              ;Moving the pointer to the next array position
    CMP AL, 0DH         ;Comparing with enter
    JNE IN_STRING       ;iterate until enter pressed
    
;Storing Intial index of all the string
    ADD SI, 2
    MOV INDEX[SI], DI

;asking for price input   
    PRICE_INPUT:
    MOV AH, 9 
    LEA DX, MSG3
    INT 21H
    SUB SI, 2
    CALL INDEC  ;taking decimal input
    MOV PRICE[SI], AX   ;storing the input in PRICE array
    ADD SI, 2
    INC CX
    CMP CX, ITER        ; incrementing cx and checking with iter value
    JB IN_PROMPT         ;if below iterate again
;New Line   
    LEA DX, NW
    MOV AH, 9
    INT 21H
;Sorted List Prompt    
    LEA DX, MSG4
    MOV AH, 9
    INT 21H
    
    CALL BUBBLE_SORT   ;Sorting The Array
    CALL OUTPUT        ;Output The Sorted Array
;New Line   
    LEA DX, NW
    MOV AH, 9
    INT 21H
;Binary Search Prompt     
    LEA DX, MSG5
    MOV AH, 9
    INT 21H 
    
    CALL BINARY_SEARCH     ; Calling BInary Search Procedure
    
;Return Back To Dos
    MOV AH, 4CH
    INT 21H
    
    MAIN ENDP    
    
    BUBBLE_SORT PROC
    
    ;Clearing all registers and pointers
    XOR AX, AX
    XOR BX, BX
    XOR CX, CX
    XOR DX, DX
    XOR SI, SI
    XOR DI, DI
    
    MOV DX, ITER       ;num of iterations to be done
    SUB DX, 1
    
    ;check two adjacent element
    ;if below or equla keep it as it is
    ;else swap
    CMP_TWO:
    MOV AX, PRICE[SI]
    MOV BX, PRICE[SI+2]
    CMP AX, BX
    JBE AS_IT_IS
        
    INTERCHANGE:
    PUSH PRICE[SI]        ;swapping price through stack
    PUSH PRICE[SI+2]
    POP PRICE[SI]
    POP PRICE[SI+2]
    PUSH INDEX[SI]        ;swapping index through stack
    PUSH INDEX[SI+2]
    POP INDEX[SI]
    POP INDEX[SI+2]
    INC DI                ;move to next POINTER
    
    AS_IT_IS:
    INC CX
    ADD SI, 2             ;go to next two element
    
    CMP CX, DX            ;comparing the number of swap
    JB CMP_TWO
                          
    CMP DI, 0             ;CHECKING FOR INITIAL POINTER REACHED
    JE BUB_RETURN
    XOR CX, CX            
    XOR DI, DI            
    XOR SI, SI            
    JMP CMP_TWO
    
    BUB_RETURN:
    RET
    
    BUBBLE_SORT ENDP  
    
    BINARY_SEARCH PROC
        
        ;clear all general register and pointers
        XOR AX, AX
        XOR BX, BX
        XOR CX, CX
        XOR DX, DX
        XOR SI, SI
        XOR DI, DI
        
        CMP_20:
        CMP PRICE[SI], 20     ;compare price with 20 dollar
        JBE NEXT              ;if below or equal go to next
        JA BSPRINT            ;go for print
        
        NEXT:
        INC CX
        ADD SI, 2             ;move to next pointer location
        INC BX
        CMP BX, ITER          ;check if within the item limit
        JB CMP_20             ;if below go check for next item
        
        BSPRINT:              ;if found one greater than 20 the rest will
        SUB ITER, CX          ;be greater than 20 as well
        XOR CX, CX            ;as the list is sorted
        
        D1:
        MOV DI, INDEX[SI]     ;
        
        LEA DX, MSG2          ;print the NAME prompt
        MOV AH, 9
        INT 21H
        D2:
        MOV DL, ITM_NM[DI]    ;print the item name
        MOV AH, 2
        INT 21H
        INC DI
        CMP DX, 0DH
        JNE D2
        
        LEA DX, MSG3          ;print the price prompt
        MOV AH, 9
        INT 21H
        D3:
        MOV AX, PRICE[SI]
        CALL OUTDEC
        ADD SI, 2
        INC CX
        CMP CX, ITER
        JB D1
        
        RET
        
        BINARY_SEARCH ENDP 
    OUTPUT PROC
        
        ;Clearing CX and AX register and The stack Pointer
        XOR CX, CX
        XOR AX, AX
        XOR DI, DI
        XOR SI, SI
        
        POS1:
        MOV DI, INDEX[SI]   ;set the intial position of the string
;printing the name prompt        
        LEA DX, MSG2
        MOV AH, 9
        INT 21H
;printing the item name        
        POS2:
        MOV DL, ITM_NM[DI]
        MOV AH, 2
        INT 21H
        INC DI
        CMP DX, 0DH    ;comparing with enter if not equal iterate
        JNE POS2
;printing the price prompt        
        LEA DX, MSG3
        MOV AH, 9
        INT 21H
        
        MOV AX, PRICE[SI]
        CALL OUTDEC        ;Decimal output of the price
        ADD SI, 2           ;moving to the next stack pointer
        INC CX
        CMP CX, ITER       ; checking with the iteration value 
        JB POS1            ;if below iterate
        
        RET
        OUTPUT ENDP
    INDEC PROC
;Reads a number in range -32768 to 32767
;input : none
;output: AX - Binary Equvalent of Number
    PUSH BX
    PUSH CX     ;save registers used
    PUSH DX
    
@BEGIN:
;total = 0
    XOR BX, BX     ;holds total
;negative = false
    XOR CX, CX     ;holds sign
;read a character
    MOV AH, 1 
    INT 21H      ;CHARACTER IN AL
;case character of 
    CMP AL,'-'   ;minus sign?
    JE @MINUS    ;set sign
    CMP AL, '+'  ;plus sign
    JE @PLUS     ;set sign
    JMP @REPEAT2 ;process characters
@MINUS:
     MOV CX, 1   ;if negative true
@PLUS:
     INT 21H     ;read a character
     ;END CASE
@REPEAT2:
     ;IF CHARACTER IS BETWEEN 0 AND 9
     CMP AL, '0'         ; character is greater or equal 0
     JNGE @NOT_DIGIT     ;illegal character
     CMP AL, '9'         ;charcter less or equal 9
     JNLE @NOT_DIGIT     ;illegal charcter
     ;CONVERT CHARACTER TO A DIGIT
     AND AX, 000FH       ;convert to digit
     PUSH AX             ;save on stack
     ;TOTAL = TOTAL x 10 + DIGIT
     MOV AX, 10          ;get 10
     MUL BX              ;multiply with 10
     POP BX              ;retrieve digit
     ADD BX, AX          ;calculate total
     ;READ A CHARACTER
     MOV AH, 1
     INT 21H
     CMP AL, 0DH          ;carriage return
     JNE @REPEAT2         ;keep going
     ;UNTIL CR
     MOV AX, BX           ;store number in AX
     ;IF NEGATIVE
     OR CX,CX             ;negative number
     JE @EXIT             ;exit if equal
     NEG AX               ;else negate
@EXIT:
     POP DX               ;restore registers
     POP CX
     POP BX
     RET                  ;return
@NOT_DIGIT:
     MOV AH,2             ;if not a digit.. move cursor to a new line
     MOV DL,0DH
     INT 21H
     MOV DL, 0AH
     INT 21H
     JMP @BEGIN          ;start from beginning
INDEC ENDP


OUTDEC PROC
    ;print anything in AX
    PUSH AX
    PUSH BX       ;save registers
    PUSH CX
    PUSH DX
    
    ;IF AX<0
    OR AX, AX ;AX<0?
    JGE @END_IF1    ;no, > 0
    PUSH AX          ;save number
    MOV DL, '-'      ;get '-'
    MOV AH, 2        ;print char 
    INT 21H
    POP AX           ;get AX back
    NEG AX           ;negate AX
    
@END_IF1:
    ;GET DECIMAL DIGIT
    XOR CX, CX       ;Counts digit
    MOV BX, 10D      ;divisor sets as 10
    
@REPEAT1:
    XOR DX, DX       ;prepare high word of dividend
    DIV BX           ;
    PUSH DX          ;save remainder on stack
    INC CX           ;increment CX
    
    OR AX, AX        ;quotient 0??
    JNE @REPEAT1     ;if not keep going
    
    MOV AH, 2        ;print char function
@PRINT_LOOP:
    POP DX           ;digit in DL
    OR DL, 30H       ;convert to char
    INT 21H          ;print digit
    LOOP @PRINT_LOOP ;loop until done
    
    POP DX           ;restore registers
    POP CX
    POP BX
    POP AX
    RET
OUTDEC ENDP    
END MAIN