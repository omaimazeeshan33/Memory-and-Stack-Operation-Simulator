org 100h

;================ MAIN =================

main:
    call loop_menu
    ret


;================ MENU =================

loop_menu:
    ; Header - 25 + 55 = 80
    mov dx,offset menu1
    mov ah,09h
    int 21h

    mov cx,55
    call pad_spaces

    ; Menu line 1 - 43 + 37 = 80
    mov dx,offset menu2
    mov ah,09h
    int 21h

    mov cx,37
    call pad_spaces

    ; Menu line 2 - 64 + 16 = 80
    mov dx,offset menu3
    mov ah,09h
    int 21h

    mov cx,16
    call pad_spaces

    ; Choice
    mov dx,offset choice_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    mov user_input,al

    mov al,user_input

    cmp al,'1'
    je option1
    cmp al,'2'
    je option2
    cmp al,'3'
    je option3
    cmp al,'4'
    je option4
    cmp al,'5'
    je option5
    cmp al,'6'
    je option6
    cmp al,'7'
    je option7
    cmp al,'8'
    je option8

    mov dx,offset invalid_msg
    mov ah,09h
    int 21h

    mov cx,66
    call pad_spaces

    jmp loop_menu


;================ MENU OPTIONS =================

option1:
    call count_forward
    jmp loop_menu

option2:
    call count_backward
    jmp loop_menu

option3:
    call sum_numbers
    jmp loop_menu

option4:
    call even_numbers
    jmp loop_menu

option5:
    call odd_numbers
    jmp loop_menu

option6:
    call multiplication
    jmp loop_menu

option7:
    call factorial
    jmp loop_menu

option8:
    ret


;================ FORWARD COUNT =================

count_forward:
    mov dx,offset forward_msg
    mov ah,09h
    int 21h

    mov cx,67
    call pad_spaces

    mov bx,1
    mov cx,10

forward_loop:
    mov ax,bx
    call print_num_line
    inc bx
    loop forward_loop

    ret


;================ BACKWARD COUNT =================

count_backward:
    mov dx,offset backward_msg
    mov ah,09h
    int 21h

    mov cx,66
    call pad_spaces

    mov bx,10
    mov cx,10

backward_loop:
    mov ax,bx
    call print_num_line
    dec bx
    loop backward_loop

    ret


;================ SUM =================

sum_numbers:
    mov dx,offset sum_msg
    mov ah,09h
    int 21h

    mov cx,59
    call pad_spaces

    mov bx,1
    mov dx,0
    mov cx,10

sum_loop:
    add dx,bx
    inc bx
    loop sum_loop

    mov ax,dx
    call print_num_line
    ret


;================ EVEN NUMBERS =================

even_numbers:
    mov dx,offset even_msg
    mov ah,09h
    int 21h

    mov cx,68
    call pad_spaces

    mov bx,2
    mov cx,10

even_loop:
    mov ax,bx
    call print_num_line
    add bx,2
    loop even_loop

    ret


;================ ODD NUMBERS =================

odd_numbers:
    mov dx,offset odd_msg
    mov ah,09h
    int 21h

    mov cx,69
    call pad_spaces

    mov bx,1
    mov cx,10

odd_loop:
    mov ax,bx
    call print_num_line
    add bx,2
    loop odd_loop

    ret


;================ MULTIPLICATION TABLE =================

multiplication:
    mov dx,offset table_msg
    mov ah,09h
    int 21h

    mov cx,60
    call pad_spaces

    mov dx,offset input_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    mov user_input,al

    mov cx,58
    call pad_spaces

    mov al,user_input

    cmp al,'0'
    jb invalid_table
    cmp al,'9'
    ja invalid_table

    sub al,'0'
    mov ah,0
    mov table_num,ax

    mov bx,1
    mov cx,10

table_loop:
    mov line_len,0

    mov ax,table_num
    call print_num
    mov al,digit_count
    add line_len,al

    mov dx,offset times_msg
    mov ah,09h
    int 21h
    add line_len,3

    mov ax,bx
    call print_num
    mov al,digit_count
    add line_len,al

    mov dx,offset equal_msg
    mov ah,09h
    int 21h
    add line_len,3

    mov ax,table_num
    mul bx
    call print_num
    mov al,digit_count
    add line_len,al

    push cx
    mov cx,80
    mov al,line_len
    sub cl,al
    call pad_spaces
    pop cx

    inc bx
    loop table_loop

    ret

invalid_table:
    mov dx,offset error_msg
    mov ah,09h
    int 21h

    mov cx,67
    call pad_spaces
    ret


;================ FACTORIAL =================

factorial:
    mov dx,offset factorial_msg
    mov ah,09h
    int 21h

    mov cx,71
    call pad_spaces

    mov dx,offset input_msg
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    mov user_input,al

    mov cx,58
    call pad_spaces

    mov al,user_input

    cmp al,'0'
    jb invalid_factorial
    cmp al,'8'
    ja invalid_factorial

    sub al,'0'
    mov ah,0
    mov cx,ax

    mov ax,1
    mov bx,1

factorial_loop:
    cmp cx,0
    je factorial_done

    mul bx
    inc bx
    loop factorial_loop

factorial_done:
    mov dx,offset result_msg
    mov ah,09h
    int 21h

    mov cx,62
    call pad_spaces

    call print_num_line
    ret

invalid_factorial:
    mov dx,offset error_msg
    mov ah,09h
    int 21h

    mov cx,67
    call pad_spaces
    ret


;================ PRINT NUMBER LINE =================

print_num_line:
    push ax
    call print_num

    push cx
    mov cx,80
    mov al,digit_count
    sub cl,al
    call pad_spaces
    pop cx

    pop ax
    ret


;================ PRINT NUMBER =================

print_num:
    push bx
    push cx
    push dx

    mov bx,10
    mov cx,0

convert_loop:
    mov dx,0
    div bx
    push dx
    inc cx
    cmp ax,0
    jne convert_loop

    mov digit_count,cl

print_loop:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop print_loop

    pop dx
    pop cx
    pop bx
    ret


;================ FAST SPACE PADDING =================

pad_spaces:
    push ax
    push bx
    push cx
    push dx

    ; Find the position where padding should end
    mov bx,offset spaces
    add bx,cx

    ; Temporarily place '$' at that position
    mov dl,36
    mov [bx],dl

    ; Print all spaces in one interrupt
    mov dx,offset spaces
    mov ah,09h
    int 21h

    ; Restore the space character
    mov dl,32
    mov [bx],dl

    pop dx
    pop cx
    pop bx
    pop ax
    ret


;================ DATA =================

menu1 db 'LOOP MANAGEMENT SIMULATOR','$'
menu2 db '1. Forward Count  2. Backward Count  3. Sum','$'
menu3 db '4. Even Numbers  5. Odd Numbers  6. Table  7. Factorial  8. Exit','$'

choice_msg db 'Enter Choice: ','$'
invalid_msg db 'Invalid Choice','$'

forward_msg db 'Count Forward','$'
backward_msg db 'Count Backward','$'
sum_msg db 'Sum of Numbers (1-10)','$'
even_msg db 'Even Numbers','$'
odd_msg db 'Odd Numbers','$'
table_msg db 'Multiplication Table','$'
factorial_msg db 'Factorial','$'

input_msg db 'Enter a single digit: ','$'
result_msg db 'Factorial Result: ','$'
error_msg db 'Invalid Input','$'

times_msg db ' x ','$'
equal_msg db ' = ','$'

digit_count db 0
line_len db 0
table_num dw 0
user_input db 0

spaces db 81 dup(32),'$'
