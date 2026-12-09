.model small
.data
.code
main proc
     mov dl,65
     mov ah,02
     int 21h
     mov ah,4ch 
     int 21h
     main endp
end






