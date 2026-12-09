; ==================== START ====================

org 100h
jmp programStart

; ---------------- DATA SECTION ----------------

menuHeader db '==============================', 50 dup(32)
           db '        STACK SIMULATOR', 57 dup(32)
           db '==============================', 50 dup(32)
           db '1. PUSH', 73 dup(32)
           db '2. POP', 74 dup(32)
           db '3. DISPLAY STACK', 64 dup(32)
           db '4. DISPLAY COUNT', 64 dup(32)
           db '5. PEEK / TOP', 67 dup(32)
           db '6. CLEAR STACK', 66 dup(32)
           db '7. EXIT', 73 dup(32), '$'

choicePrompt db 'Enter choice: $'
valuePrompt db '  Enter value (0-9): $'

pushMessage db 'PUSH SUCCESSFUL!  Count: '
pushCount db '0', 17 dup(32), '$'

invalidValue db 'Invalid input!', 29 dup(32), '$'

emptyMessage db '  STACK EMPTY!', 51 dup(32), '$'
fullMessage db '  STACK FULL!', 52 dup(32), '$'
invalidChoice db '  Invalid input!', 49 dup(32), '$'

popMessage db '  POP SUCCESSFUL! Popped: '
poppedValue db '0'
            db '  Count: '
popCount db '0', 28 dup(32), '$'

countMessage db '  Stack Count: '
countDigit db '0', 49 dup(32), '$'

topMessage db '  Top Element: '
topDigit db '0'
          db '  Count: '
topCount db '0', 39 dup(32), '$'

clearMessage db '  Stack Cleared!  Count: '
clearCount db '0', 39 dup(32), '$'

displayMessage db '  Stack (Top to Bottom): '
displaySlots db 18 dup(32)
             db '  Count: '
displayCount db '0', 12 dup(32), '$'

exitMessage db '  Exiting Stack Simulator...', 37 dup(32), '$'

screenFullMessage db 'Screen full - press Run again to restart.', 39 dup(32), '$'

; STACK VARIABLES

stack db 9 dup(0)
stackCount db 0
rowCount db 0

; ---------------- PROGRAM START ----------------

programStart:
    mov ax,cs
    mov ds,ax

    mov dx,offset menuHeader
    mov ah,09h
    int 21h

; ---------------- MAIN LOOP ----------------

mainLoop:
    mov dx,offset choicePrompt
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h

    cmp al,'1'
    jne checkChoice2
    jmp pushOperation

checkChoice2:
    cmp al,'2'
    jne checkChoice3
    jmp popOperation

checkChoice3:
    cmp al,'3'
    jne checkChoice4
    jmp displayOperation

checkChoice4:
    cmp al,'4'
    jne checkChoice5
    mov dx,offset countMessage
    jmp showResult

checkChoice5:
    cmp al,'5'
    jne checkChoice6
    jmp peekOperation

checkChoice6:
    cmp al,'6'
    jne checkChoice7
    jmp clearOperation

checkChoice7:
    cmp al,'7'
    jne invalidInput
    jmp exitOperation

invalidInput:
    mov dx,offset invalidChoice

; ---------------- SHOW RESULT ----------------

showResult:
    call updateCount

    mov ah,09h
    int 21h

    inc rowCount
    cmp rowCount,14
    jae finishProgram

    jmp mainLoop

; ---------------- FINISH PROGRAM ----------------

finishProgram:
    mov dx,offset screenFullMessage
    mov ah,09h
    int 21h

    mov ax,4C00h
    int 21h

; ---------------- UPDATE COUNT ----------------

updateCount:
    mov al,stackCount
    add al,'0'

    mov pushCount,al
    mov popCount,al
    mov countDigit,al
    mov topCount,al
    mov clearCount,al
    mov displayCount,al

    ret

; ---------------- 1. PUSH OPERATION ----------------

pushOperation:
    cmp stackCount,9
    jb pushAllowed

    mov dx,offset fullMessage
    jmp showResult

pushAllowed:
    mov dx,offset valuePrompt
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h

    cmp al,'0'
    jb invalidValueInput

    cmp al,'9'
    ja invalidValueInput

    sub al,'0'

    mov bl,stackCount
    mov bh,0

    mov si,offset stack
    add si,bx

    mov [si],al

    inc stackCount

    mov dx,offset pushMessage
    jmp showResult

invalidValueInput:
    mov dx,offset invalidValue
    jmp showResult

; ---------------- 2. POP OPERATION ----------------

popOperation:
    cmp stackCount,0
    jne popAllowed

    mov dx,offset emptyMessage
    jmp showResult

popAllowed:
    dec stackCount

    mov bl,stackCount
    mov bh,0

    mov si,offset stack
    add si,bx

    mov al,[si]

    add al,'0'
    mov poppedValue,al

    mov dx,offset popMessage
    jmp showResult

; ---------------- 3. DISPLAY STACK ----------------

displayOperation:
    cmp stackCount,0
    jne displayAllowed

    mov dx,offset emptyMessage
    jmp showResult

displayAllowed:
    mov si,offset displaySlots
    mov cx,18
    mov al,32

clearDisplaySlots:
    mov [si],al
    inc si
    loop clearDisplaySlots

    mov bl,stackCount
    mov bh,0

    mov si,offset stack
    add si,bx

    mov di,offset displaySlots

    mov cl,stackCount
    mov ch,0

fillDisplaySlots:
    dec si

    mov al,[si]
    add al,'0'

    mov [di],al

    inc di
    inc di

    loop fillDisplaySlots

    mov dx,offset displayMessage
    jmp showResult

; ---------------- 5. PEEK / TOP ----------------

peekOperation:
    cmp stackCount,0
    jne peekAllowed

    mov dx,offset emptyMessage
    jmp showResult

peekAllowed:
    mov bl,stackCount
    mov bh,0

    dec bx

    mov si,offset stack
    add si,bx

    mov al,[si]
    add al,'0'

    mov topDigit,al

    mov dx,offset topMessage
    jmp showResult

; ---------------- 6. CLEAR STACK ----------------

clearOperation:
    mov stackCount,0

    mov dx,offset clearMessage
    jmp showResult

; ---------------- 7. EXIT ----------------

exitOperation:
    mov dx,offset exitMessage

    mov ah,09h
    int 21h

    mov ax,4C00h
    int 21h
