.model small
.stack 100h

.data
    ; First ordered list (must be sorted)
    list1 db "Ivanov A. A.$", 0
         db "Petrov B. B.$", 0
         db "Sidorov C. C.$", 0
         db 0  ; End marker
    
    ; Second ordered list (must be sorted)  
    list2 db "Amine$", 0              ; Add at beginning (A comes before K)
         db "Kozlov D. D.$", 0
         db "Morozov E. E.$", 0
         db "Popov F. F.$", 0
         db "Zakaria$", 0
         ; Add at end (Z comes after P)
         db 0  ; End marker
    
    ; Merged list buffer
    merged_list db 200 dup(0)
    
    ; Messages
    msg_list1 db "First list:", 13, 10, '$'
    msg_list2 db "Second list:", 13, 10, '$'
    msg_merged db "Merged list:", 13, 10, '$'
    crlf db 13, 10, '$'

.code

start:
    mov ax, @data
    mov ds, ax
    mov es, ax

    ; Display first list
    mov ah, 09h
    lea dx, msg_list1
    int 21h
    
    mov si, offset list1
    call print_list
    
    ; Display second list
    mov ah, 09h
    lea dx, msg_list2
    int 21h
    
    mov si, offset list2
    call print_list
    
    ; Merge the two lists
    mov si, offset list1
    mov di, offset list2
    mov bx, offset merged_list
    call merge_lists
    
    ; Display merged list
    mov ah, 09h
    lea dx, msg_merged
    int 21h
    
    mov si, offset merged_list
    call print_list
    
    ; Wait for key press
    mov ah, 01h
    int 21h
    
    ; Exit program
    mov ah, 4Ch
    int 21h

; Function: print a list
; Input: SI = list pointer
print_list proc
    push ax
    push dx
    push si
    
print_list_loop:
    cmp byte ptr [si], 0
    je print_list_done
    
    ; Print current name
    mov ah, 09h
    mov dx, si
    int 21h
    
    ; Print newline
    mov ah, 09h
    lea dx, crlf
    int 21h
    
    ; Find next string
    call skip_to_next_string
    jmp print_list_loop
    
print_list_done:
    mov ah, 09h
    lea dx, crlf
    int 21h
    pop si
    pop dx
    pop ax
    ret
print_list endp

; Function: skip to next string in list
; Input: SI = current string
; Output: SI = next string
skip_to_next_string proc
    push ax
skip_loop:
    mov al, [si]
    inc si
    cmp al, 0
    jne skip_loop
    pop ax
    ret
skip_to_next_string endp

; Function: compare two strings
; Input: SI = string1, DI = string2
; Output: CF=1 if string1 < string2, CF=0 otherwise
compare_strings proc
    push ax
    push si
    push di
    
compare_loop:
    mov al, [si]
    mov ah, [di]
    
    ; Check if either string ends
    cmp al, '$'
    je string1_end
    cmp ah, '$'
    je string2_end
    
    ; Compare characters
    cmp al, ah
    jb string1_less
    ja string1_greater
    
    ; Characters equal, move to next
    inc si
    inc di
    jmp compare_loop

string1_end:
    cmp ah, '$'
    je strings_equal
    stc
    jmp compare_done

string2_end:
    clc
    jmp compare_done

string1_less:
    stc
    jmp compare_done

string1_greater:
    clc
    jmp compare_done

strings_equal:
    clc

compare_done:
    pop di
    pop si
    pop ax
    ret
compare_strings endp

; Function: copy current string to destination
; Input: SI = source, DI = destination
; Output: DI points after copied string
copy_current_string proc
    push ax
    push si
copy_loop:
    mov al, [si]
    mov [di], al
    inc si
    inc di
    cmp al, 0
    jne copy_loop
    pop si
    pop ax
    ret
copy_current_string endp

; Function: merge two sorted lists
; Input: SI = list1, DI = list2, BX = destination
merge_lists proc
    push ax
    push si
    push di
    
    ; Save current positions
    mov ax, si  ; AX = current in list1
    mov cx, di  ; CX = current in list2
    mov dx, bx  ; DX = destination
    
merge_loop:
    ; Check if list1 is exhausted
    mov si, ax
    cmp byte ptr [si], 0
    je copy_rest_list2
    
    ; Check if list2 is exhausted
    mov si, cx
    cmp byte ptr [si], 0
    je copy_rest_list1
    
    ; Compare current strings from both lists
    mov si, ax
    mov di, cx
    call compare_strings
    jc copy_from_list1
    
    ; Copy from list2 (list2 is smaller)
    mov si, cx
    mov di, dx
    call copy_current_string
    mov dx, di  ; Update destination
    
    ; Advance list2
    mov si, cx
    call skip_to_next_string
    mov cx, si
    jmp merge_loop

copy_from_list1:
    ; Copy from list1 (list1 is smaller)
    mov si, ax
    mov di, dx
    call copy_current_string
    mov dx, di  ; Update destination
    
    ; Advance list1
    mov si, ax
    call skip_to_next_string
    mov ax, si
    jmp merge_loop

copy_rest_list1:
    ; Copy remaining from list1
    mov si, ax
    cmp byte ptr [si], 0
    je merge_done
    mov di, dx
    call copy_current_string
    mov dx, di
    
    ; Advance list1
    mov si, ax
    call skip_to_next_string
    mov ax, si
    jmp copy_rest_list1

copy_rest_list2:
    ; Copy remaining from list2
    mov si, cx
    cmp byte ptr [si], 0
    je merge_done
    mov di, dx
    call copy_current_string
    mov dx, di
    
    ; Advance list2
    mov si, cx
    call skip_to_next_string
    mov cx, si
    jmp copy_rest_list2

merge_done:
    pop di
    pop si
    pop ax
    ret
merge_lists endp

end start
