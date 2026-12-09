.MODEL SMALL
.STACK 100H

.DATA
    titleMsg    DB 13, 10, '==============================================='
                DB 13, 10, '        STUDENT ATTENDANCE ALERT SYSTEM        '
                DB 13, 10, '===============================================', 13, 10, '$'

    askStudents DB 13, 10, 'Enter number of students (1-9): $'
    askDays     DB 13, 10, 'Enter total days (1-9): $'
    
    askRoll     DB 13, 10, 13, 10, 'Enter Student Roll No (max 6 chars): $'
    dayPrompt   DB 13, 10, '  Day $'
    attPrompt   DB ' (1=Present, 0=Absent): $'
    
    tableHead   DB 13, 10, 13, 10, '==============================================='
                DB 13, 10, 'Roll No | Present | Percent | Status'
                DB 13, 10, '-----------------------------------------------$'
    
    colSep1     DB ' |    $'
    colSep2     DB '    |   $'
    pctSign     DB '%   | $'
    
    statusGood  DB 'GOOD ATTEND$'
    statusLow   DB 'LOW ATTEND$'
    
    tableEnd    DB 13, 10, '===============================================', 13, 10, '$'
    newLine     DB 13, 10, '$'

    numStudents DB ?
    numDays     DB ?
    presentArr  DB 10 DUP(0)        ; Stores present days for up to 10 students
    rollArr     DB 80 DUP(' ')      ; 10 students x 8 bytes each (padded with spaces)
    currStu     DB 0
    currDay     DB 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; Print Title
    LEA DX, titleMsg
    MOV AH, 09H
    INT 21H

    ; 1. Ask Number of Students
    LEA DX, askStudents
    MOV AH, 09H
    INT 21H

    MOV AH, 01H         ; Read single digit
    INT 21H
    SUB AL, 30H         ; Convert ASCII to number
    MOV numStudents, AL

    ; 2. Ask Number of Days
    LEA DX, askDays
    MOV AH, 09H
    INT 21H

    MOV AH, 01H
    INT 21H
    SUB AL, 30H
    MOV numDays, AL

    ; 3. Outer Loop: Take Roll No & Attendance for Each Student
    MOV CX, 0
    MOV CL, numStudents
    MOV currStu, 0

STUDENT_LOOP:
    PUSH CX             ; Save outer loop counter

    ; Ask for Specific Roll Number
    LEA DX, askRoll
    MOV AH, 09H
    INT 21H

    ; Calculate starting address in rollArr (currStu * 8)
    MOV AL, currStu
    MOV BL, 8
    MUL BL
    MOV SI, AX          ; SI points to current student's Roll No slot
    MOV CX, 6           ; Allow up to 6 characters for Roll No

READ_ROLL:
    MOV AH, 01H
    INT 21H
    CMP AL, 13          ; Check if user pressed Enter key
    JE DONE_ROLL
    MOV rollArr[SI], AL
    INC SI
    LOOP READ_ROLL

DONE_ROLL:
    ; Terminate Roll No string with '$' at the 8th byte (index 7) for aligned printing
    MOV AL, currStu
    MOV BL, 8
    MUL BL
    MOV SI, AX
    MOV rollArr[SI+7], '$'

    ; Inner Loop: Loop through each Day
    MOV CX, 0
    MOV CL, numDays
    MOV currDay, 1

DAY_LOOP:
    LEA DX, dayPrompt
    MOV AH, 09H
    INT 21H

    MOV DL, currDay
    ADD DL, 30H         ; Display Day number
    MOV AH, 02H
    INT 21H

    LEA DX, attPrompt
    MOV AH, 09H
    INT 21H

    ; Read 0 or 1
    MOV AH, 01H
    INT 21H
    SUB AL, 30H         ; Convert '0'/'1' to 0/1

    ; Add to student's present count
    MOV BX, 0
    MOV BL, currStu
    ADD presentArr[BX], AL

    INC currDay
    LOOP DAY_LOOP

    INC currStu
    POP CX              ; Restore outer loop counter
    LOOP STUDENT_LOOP

    ; 4. Display Results in Table Form
    LEA DX, tableHead
    MOV AH, 09H
    INT 21H

    MOV CX, 0
    MOV CL, numStudents
    MOV currStu, 0

PRINT_TABLE:
    PUSH CX

    ; New line for each row
    LEA DX, newLine
    MOV AH, 09H
    INT 21H

    ; Print Specific Roll Number (7 padded chars so columns stay aligned)
    MOV AL, currStu
    MOV BL, 8
    MUL BL
    LEA DX, rollArr
    ADD DX, AX
    MOV AH, 09H
    INT 21H

    LEA DX, colSep1
    MOV AH, 09H
    INT 21H

    ; Print Present Days
    MOV BX, 0
    MOV BL, currStu
    MOV DL, presentArr[BX]
    ADD DL, 30H
    MOV AH, 02H
    INT 21H

    LEA DX, colSep2
    MOV AH, 09H
    INT 21H

    ; Calculate Percentage: (Present * 100) / Total Days
    MOV BX, 0
    MOV BL, currStu
    MOV AL, presentArr[BX]
    MOV BL, 100
    MUL BL              ; AX = Present * 100
    DIV numDays         ; AL = Quotient (Percentage)

    MOV BL, AL          ; Save percentage in BL
    PUSH BX             ; Protect BX before calling PRINT_NUM
    CALL PRINT_NUM      ; Print percentage digits
    POP BX              ; Restore original percentage in BL

    LEA DX, pctSign
    MOV AH, 09H
    INT 21H

    ; 5. Check Attendance Condition (< 75% = LOW ATTEND, >= 75% = GOOD ATTEND)
    CMP BL, 75
    JL SHOW_LOW

    LEA DX, statusGood
    MOV AH, 09H
    INT 21H
    JMP NEXT_ROW

SHOW_LOW:
    LEA DX, statusLow
    MOV AH, 09H
    INT 21H

NEXT_ROW:
    INC currStu
    POP CX
    LOOP PRINT_TABLE

    ; Print Table Footer
    LEA DX, tableEnd
    MOV AH, 09H
    INT 21H

    ; Exit Program
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; Helper Procedure to Print Multi-Digit Numbers (0-100) in AL
PRINT_NUM PROC
    MOV AH, 0
    MOV CX, 0
    MOV BX, 10

DIV_LOOP:
    MOV DX, 0
    DIV BX              ; Divide AX by 10
    PUSH DX             ; Push remainder onto stack
    INC CX
    CMP AX, 0
    JNE DIV_LOOP

PRINT_DIGITS:
    POP DX
    ADD DL, 30H         ; Convert to ASCII
    MOV AH, 02H
    INT 21H
    LOOP PRINT_DIGITS
    RET
PRINT_NUM ENDP

END MAIN


