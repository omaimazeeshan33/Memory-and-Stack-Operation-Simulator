org 100h

    mov sz, 0 ;variable name size

menu: 
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    ;Print the whole menu text.
    lea dx, m_menu
    mov ah, 9
    int 21h
    ;Ask the user for one digit
    call get_dig
    ;comparing like if-else
    cmp al, 1 ;1 yes or no
    jne k2
    call do_create
    jmp menu
k2: cmp al, 2 ; 2yes or no
    jne k3
    call do_show
    jmp menu
k3: cmp al, 3 ;3 yes or no
    jne k4
    call do_update
    jmp menu
k4: cmp al, 4;4 yes or no
    jne k5
    call do_delete
    jmp menu
k5: cmp al, 5;5 yes or no
    jne k6
    call do_sort
    jmp menu
k6: cmp al, 6 ;6 yes or no
    jne k8
    call do_rev
    jmp menu
k8: cmp al, 0; yes or no
    jne bad
    ret
;wrong button handler
bad:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_bad
    mov ah, 9
    int 21h
    jmp menu

;1-Create
do_create:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_size;ask size
    mov ah, 9
    int 21h
    call get_dig ; user types the size, it comes back in AL
    cmp al, 1
    jb c_bad ; smaller than 1? error
    cmp al, 9
    ja c_bad ; bigger than 9? error
    mov sz, al;Remember the size
    mov cl, al; countdown = size loop
    mov ch, 0; clean the other half of the countdown so no error
    lea si, arr; finger on the first slot that is array

;print element
c_lp:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_elem
    mov ah, 9
    int 21h
    call get_dig ; user types a number
    mov [si], al ; put it in the array
    inc si   ; move to the next slot
    dec cx  ; countdown minus 1
    jnz c_lp  ; countdown not 0? repeat
    call do_show
    ret
c_bad:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_badsize
    mov ah, 9
    int 21h
    ret

;display
do_show: ;only reads
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    cmp sz, 0 ;reads if empty
    jne s_ok ;If it is not 0, skip the error and go to s_ok.
    lea dx, m_empty
    mov ah, 9
    int 21h
    ret
s_ok:  ;get ready
    lea dx, m_hdr ;prints array contents
    mov ah, 9
    int 21h
    lea si, arr ;SI = address of the first byte of arr.
    mov cl, sz ;count no. of elements
    mov ch, 0 ; clean the other half of the countdown so no error
    mov bl, 0 ;will print index0,index 1..
s_lp:;print one line
    lea dx, m_idx; print "Idx "
    mov ah, 9
    int 21h
    mov al, bl; print the index number
    mov dl, al
    add dl, '0' ;ascii
    mov ah, 2
    int 21h
    lea dx, m_col; print " : "
    mov ah, 9
    int 21h
    mov al, [si] ; print the element
    mov dl, al
    add dl, '0'
    mov ah, 2
    int 21h
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    inc si ;SI + 1, the next byte in memory.
    inc bl ;0 → 1 → 2...
    dec cx ;Countdown minus 1.
    jnz s_lp ;Not 0? Go back and print the next line.	
    ret

;update
do_update:
    call ask_idx;which index
    jb u_end;YES (error) → jump to u_end → ret → back to menu
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_val;Print "Value (0-9):".
    mov ah, 9
    int 21h
    call get_dig;Wait for the user to type the new number.
    mov [si], al;Write the new number into the arr. The old number is gone.
    call do_show;Show the updated array.
u_end: ;exit
    ret

;DELETE
do_delete:
    call ask_idx;which index
    jb d_end;if error leave
    lea si, arr;at arr 0
    mov cl, sz;no.of elements count
    mov ch, 0;//
    mov dl, 0;DL goes 0, 1, 2...
d_find: ;search loop
    cmp dl, al ;compare
    je d_shift ;if yes then shift
    inc si;if not then move further
    inc dl;//
    dec cx;keep searching
    jnz d_find;//
    jmp d_done;Never found it, skip shifting.
d_shift:
    mov cl, sz;CL = size.
    sub cl, dl;CL = size − position.
    dec cl;CL = how many elements are after the deleted one. Only those must move.
    cmp cl, 0;Deleted the last one? Nothing to move.
    je d_done;//
d_lp:;Start of the shift loop.
    mov dh, [si+1]
    mov [si], dh;number overwritten
    inc si;next
    dec cl
    jnz d_lp;if any no. left then repaet
d_done:
    dec sz
    call do_show;show new arr
d_end:
    ret

;SORT uses bubble sort
do_sort:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    cmp sz, 0;Is the array empty? If not, continue.
    jne o_ok;//
    lea dx, m_empty;empty leave
    mov ah, 9
    int 21h
    ret
o_ok:
    mov cl, sz;start with size
    dec cl;Bubble sort needs only n − 1 rounds.
    cmp cl, 0;Only one element? It is already sorted, skip.
    je o_end;//
o_out:
    push cx;uses again
    lea si, arr;reset to start
o_in: ;Compare neighbours and swap (the inner loop)
    mov al, [si] ;Read the left student's number.
    mov dl, [si+1] ;Read the right neighbour's number.
    cmp al, dl ;compare
    jbe o_no ;If left ≤ right, they are in order. Skip the swap.
    mov [si+1], al ;Left's number goes to the right seat.
    mov [si], dl ;Right's number goes to the left seat.
o_no:
    inc si
    dec cx
    jnz o_in;Pairs left? Repeat.
    pop cx;The stack gives back the saved CX.
    dec cx;CX − 1.
    jnz o_out;Rounds left? Start another walk.
o_end:
    lea dx, m_sorted
    mov ah, 9
    int 21h
    call do_show
    ret

;REVERSE
do_rev:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    cmp sz, 0;Is the array empty? If not, continue.
    jne v_ok;//
    lea dx, m_empty
    mov ah, 9
    int 21h
    ret
v_ok: ;arr not empty
    mov cl, sz;Start with the size
    shr cl, 1;Shifts the bits right by 1, which divides by 2.
    cmp cl, 0;0 swaps needed? Skip
    je v_end;//
    mov al, sz;start with size
    dec al;Indexes start at 0, so the last one is size − 1.
    mov ah, 0;Clean the upper half.
    mov di, ax ;Copies the whole AX.
    add di, offset arr;offset arr is the start address. DI now holds the real address of the last seat.
    lea si, arr;SI holds the address of the first seat.

v_lp:;Start of one swap.
    mov al, [si] ;Pick up the left number.
    mov dl, [di] ;Pick up the right number.
    mov [si], dl ;Put the right number on the left.
    mov [di], al ;Put the left number on the right.
    inc si ;Left moves one step right.
    dec di ;Right moves one step left.
    dec cl ;One swap done.
    jnz v_lp ;More swaps left? Repeat.
v_end: ;Reversing is done.
    lea dx, m_revd ;Print "Array Reversed!"
    mov ah, 9
    int 21h
    call do_show
    ret

;ASK FOR INDEX
ask_idx:
    cmp sz, 0;size not 0
    jne a_ok ;Not empty? Continue at a_ok.
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_empty ;print error: empty if empty
    mov ah, 9
    int 21h
    stc
    ret
a_ok:
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_idx_in
    mov ah, 9
    int 21h
    call get_dig;wait for user to enter
    mov bl, sz ;Copy the size into BL.
    cmp al, bl ;Compare index with size.
    jb a_ok2 ;Index below size? It's valid, go on.
    mov ah, 2
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    lea dx, m_badidx; print invalide index
    mov ah, 9
    int 21h
    stc
    ret
a_ok2: ;Index is valid.
    mov ah, 0 ;Clean the upper half of AX.
    add ax, offset arr ;AX = index + start of arr.Gives the real memory address.
    mov si, ax;Put that address in SI.
    clc;clc = Clear Carry. This means "all OK".
    ret

get_dig:
    mov ah, 1
    int 21h
    cmp al, 13
    je get_dig
    cmp al, '0'
    jb get_dig
    cmp al, '9'
    ja get_dig
    sub al, '0' ;Turn the code into a real number.
    mov ah, 0
    ret
;DATA SECTION
sz  db 0;A box for one byte, starting at 0. This is the "notice board" with the array size.
arr db 9 dup(0) ;9 seats in a row, all starting at 0. This is the array.
tmp_arr db 9 dup(0) ;Never used in this code. It is a leftover and can be deleted.
    db 100 dup(0) ;100 extra empty bytes.

m_menu db '--- ARRAY MENU ---', 13, 10
       db '1. Create Array', 13, 10
       db '2. Display Array', 13, 10
       db '3. Update Element', 13, 10
       db '4. Delete Element', 13, 10
       db '5. Sort Array', 13, 10
       db '6. Reverse Array', 13, 10
       db '0. Exit', 13, 10
       db 'Choice: $'

m_bad     db 'Invalid choice!$'
m_size    db 'Size (1-9): $'
m_elem    db 'Element: $'
m_val     db 'Value (0-9): $'
m_idx_in  db 'Index: $'
m_idx     db 'Idx $'
m_col     db ' : $'
m_empty   db 'ERROR: array is empty!$'
m_badidx  db 'ERROR: invalid index!$'
m_badsize db 'ERROR: size must be 1 to 9!$'
m_hdr     db '--- Array Contents ---$'
m_sorted  db '--- Array Sorted! ---$'
m_revd    db '--- Array Reversed! ---$'
