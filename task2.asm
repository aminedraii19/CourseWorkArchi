.model tiny
.code
org 100h

start:
    mov ax, cs
    mov ds, ax
    
    mov ah, 09h
    mov dx, offset msg_installed
    int 21h
    
    mov ax, 3509h
    int 21h
    mov word ptr [old_keyboard_int], bx
    mov word ptr [old_keyboard_int+2], es
    
    mov ax, 2509h
    mov dx, offset keyboard_handler
    int 21h
    
    mov dx, offset resident_end
    add dx, 15
    mov cl, 4
    shr dx, cl
    mov ax, 3100h
    int 21h

keyboard_handler proc far
    push ax
    push bx
    push ds
    
    in al, 60h
    
    cmp al, 3Bh
    jne not_f1
    
    call generate_sound
    
    in al, 61h
    mov ah, al
    or al, 80h
    out 61h, al
    mov al, ah
    out 61h, al
    
    mov al, 20h
    out 20h, al
    
    pop ds
    pop bx
    pop ax
    iret
    
not_f1:

    pop ds
    pop bx
    pop ax
    jmp dword ptr cs:[old_keyboard_int]
keyboard_handler endp

generate_sound proc
    push ax
    push bx
    push cx
    push dx
    
    mov al, 0B6h
    out 43h, al
    
    mov ax, 896
    out 42h, al
    mov al, ah
    out 42h, al
    
    in al, 61h
    or al, 03h
    out 61h, al
    
    mov cx, 4000h
delay_loop:
    nop
    loop delay_loop
    

    in al, 61h
    and al, 0FCh
    out 61h, al 
    pop dx
    pop cx
    pop bx
    pop ax
    ret
generate_sound endp

msg_installed db 'Keyboard handler installed! F1 -> F2 replacement active.',13,10
              db 'Program is now resident in memory.',13,10
              db 'To unload: restart computer or use special unloader.',13,10,'$'
old_keyboard_int dd ?

resident_end:
end start
