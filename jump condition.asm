.model small
.stack 100h
.data
.code
main proc
    mov al,10
    mov bl,5
    cmp al,bl
    JE EQUAL
    JNE NOT-EQUAL
    JG GREATER
    JL LESS
    JGE GREATER-EQUAL
    JLE LESS-EQUAL
    JMP EXIT
    
    Equal:
    mov dl,'e'
    jmp exit
    
    greater:
    mov dl,'g'
    
    less:
    mov dl,'l'
    jmp exit
    
    greaterequal:
    mov dl,'1'
    jmp exit
    
    lessequal:
    mov dl,'2'
    jmp exit
    
    exit:
    mov ah ,02ch
    int 21h
    
    
     mov ah,4ch
     int 21h
     main endp

end main