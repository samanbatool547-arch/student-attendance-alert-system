
include 'emu8086.inc'
  .stack 100h
  .model small             
  .data
  
  
  .code
  main proc
   print 'Enter your character:'
    mov ah,01h ;data will be store AL
    int 21h
    mov bl,al
    mov dl,10 ; new line
    mov ah,02h 
    int 21h
    mov dl,13 ; c return
    
    int 21h
    print 'your character:'
    mov dl,bl;dl=bl
    mov ah,02h
    int 21h 
    
    main endp
  end main
   
    

