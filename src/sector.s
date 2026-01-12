[BITS 16]
[ORG 0x9000]

_start:

    cli
    
    mov byte [ds:SECTOR_BOOT_DRIVE],dl

    xor ax,ax
    mov es,ax
    mov ds,ax
    mov ss,ax

    mov sp,0xFFFE
    sti

    mov ax,0x0003
    int 0x10
    
    ; lea si,[DS : L1]
    ; call print

    lea si,[DS : L1]
    call print_vga

    lea si,[DS : L5]
    call print
    
    lea si,[DS : L6]
    call print

    call shell_main
    
    jmp global_hang

global_hang:

    hlt 

    jmp global_hang

print:

    pusha
    mov ah,0x0E

.putchar:

    lodsb
    or al,al
    jz .done
    int 0x10
    jmp .putchar

.done:

    popa
    ret

set_cur:

    mov ah,0x02
    xor bh,bh
    int 0x10
    ret

print_vga:

    pusha
    mov ax,0xB800
    xor bx,bx
    mov es,ax

.iter_putchar:

    lodsb
    
    cmp al,0x00
    je .done

    cmp al,0x0A
    je .newline

    cmp al,0x0D
    je .newline

    cmp al,0x08
    je .backspace

    mov word [es:bx],(0xF << 8)
    or byte [es:bx],al
    add bx,2
    
    inc word [ds:CURSOR_COL]
    cmp word [ds:CURSOR_COL],80
     
    jl .iter_putchar

.newline:

    mov word [ds:CURSOR_COL],0
    inc word [ds:CURSOR_ROW]
    jmp .update

.backspace:

    cmp word [ds:CURSOR_COL],0
    jne .backspace.process

    jmp .backspace.carried

.backspace.process:

    dec word [ds:CURSOR_COL]
    jmp .backspace.carried

.backspace.carried:

    mov ax,[ds:CURSOR_ROW]
    mov cx,80
    mul cx
    add ax,[DS:CURSOR_COL]
    shl ax,1
    mov cx,ax

    mov word [es:bx],0x0F20
    jmp .update

.update:

    mov dh,[ds:CURSOR_ROW]
    mov dl,[ds:CURSOR_COL]
    call set_cur
    jmp .iter_putchar
    
.done:

    popa
    ret

;   ----------------    
ITOA_STATIC_NEG_OFFSET: equ 0x05

itoa:

    push ax
    push di
    push bx

    mov ax,si
    mov word [es:ITOA_STATIC_BUFFER],0
    
    lea di,[ITOA_STATIC_BUFFER + ITOA_STATIC_NEG_OFFSET]
    mov byte [ds:di],0
    mov bx,10

.itoa_iter:

    dec di
    xor dx,dx
    div bx

    add dl,'0'
    mov byte [ds:di],dl

    test ax,ax
    jnz .itoa_iter
    
.itoa_done:

    pop bx
    pop ax
    mov ax,di
    pop di
    ret
; ----------------------;

shell_main:

    pusha

.shell_read:

    lea si,[L2]
    call print

    xor al,al
    lea di,[DS : CHAR_BUFFER]
    mov cx,32
    cld
    rep stosb

    mov word [DS : LENGTH_COUNTER],0
    
.shell_poll:

    xor ah,ah
    int 0x16
    
    cmp al,0
    je .detect_any_non_ansii_key

    cmp al,0x0D
    jne .shell_backspace

.shell_enter:

    lea di,[DS : CHAR_BUFFER]
    mov si,[DS : LENGTH_COUNTER]
    add di,si
    mov byte [di],0

    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_1]
    call strcmp
    
    test ax,ax
    jz .exec_commnd1

    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_2]
    call strcmp

    test ax,ax
    jz .exec_commnd2

    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_3]
    call strcmp

    test ax,ax
    jz .exec_commnd3

    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_4]
    call strcmp

    test ax,ax
    jz .exec_commnd4
    
    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_5]
    call strcmp
    
    test ax,ax
    jz .exec_commnd5
    
    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_6]
    call strcmp
    
    test ax,ax
    jz .exec_commnd6
    
    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_7]
    call strcmp

    test ax,ax
    jz .exec_commnd7

    lea si,[DS : CHAR_BUFFER]
    lea di,[DS : COMND_8]
    call strcmp
    
    test ax,ax
    jz .exec_commnd8

    jmp .exec_command_end

.exec_commnd1:

    lea si,[enter_char]
    call print

    lea si,[SHUT_MSG]
    call print

    mov ah,0x86
    mov cx,0x001F
    xor dx,dx
    int 0x15

    mov ax,0x2000
    mov dx,0x604
    out dx,ax
    
    jmp .shell_read

.exec_commnd2:

    lea si,[enter_char]
    call print

    lea si,[HELPER]
    call print

    lea si,[enter_char]
    call print

    jmp .shell_read
    
.exec_commnd3:

    lea si,[enter_char]
    call print
    lea si,[L3]
    call print
    lea si,[enter_char]
    call print

    jmp .shell_read

.exec_commnd4:

    mov ax,0x0003
    int 0x10

    jmp .shell_read

.exec_commnd5:

    lea si,[enter_char]
    call print

    lea si,[DS : L4]
    call print
    
    lea si,[enter_char]
    call print
    
    jmp .shell_read

.exec_commnd6:

    lea si,[enter_char]
    call print
    lea si,[NEXT_SECTOR_MSG]
    call print
    ; lea si,[SECTOR_SUCC]
    ; call print

    mov ah,0x86
    mov cx,0x000F
    xor dx,dx
    int 0x15
    
    mov ah,0x02
    mov al,NEXT_SECTOR_LOADU_MEMORY
    mov ch,NEXT_SECTOR_CYLINDER_COUNT
    mov cl,NEXT_SECTOR_NUMBER
    xor dh,dh
    
    mov dl,byte [ds:SECTOR_BOOT_DRIVE]
    mov bx,NEXT_SECTOR_SEGMENTATION
    
    mov es,bx
    mov bx,NEXT_SECTOR_OFFSET
    int 0x13

    jc .exec_commnd6.error_load_sector
    
    jmp NEXT_SECTOR_SEGMENTATION : NEXT_SECTOR_OFFSET
    
    jmp global_hang

.exec_commnd6.error_load_sector:

    lea si,[DS : ERR_LOAD_N_SEG]
    call print

    jmp .shell_read

.exec_commnd7:

    mov ah,0x53
    mov al,0x00
    xor bx,bx
    int 0x15

    jc .exec_commnd7.error

    mov ah,0x53
    mov al,0x01
    xor bx,bx
    int 0x15

    jc .exec_commnd7.connect_error

    mov ah,0x53
    mov al,0x08
    mov bx,0x0001
    mov cx,0x0001
    int 0x15

    mov ah,0x53
    mov al,0x07
    mov bx,0x0001
    mov cx,0x0003
    int 0x15

    jmp .exec_commnd7.error_all

.exec_commnd7.error:

    lea si,[DS : APM_ERR_1]
    call print

    jmp .shell_read

.exec_commnd7.connect_error:

    lea si,[DS : APM_ERR_2]
    call print

    jmp .shell_read

.exec_commnd7.error_all:

    lea si,[DS : APM_ERR_3]
    call print

    jmp .shell_read
    
.exec_commnd8:

    lea si,[DS : REBOOT]
    call print

    mov al,0xFE
    out 0x64,al

    jmp .shell_read

.exec_command_end:

    lea si,[DS : enter_char]
    call print
    
    lea si,[DS : CHAR_BUFFER]
    call print

    lea si,[DS : enter_char]
    call print

    jmp .shell_read

.shell_backspace:

    cmp al,0x08
    jne .detect_any_non_ansii_key
    
    cmp word [LENGTH_COUNTER],0
    je .shell_poll

    call backspace_handler
    jmp .shell_poll

.detect_any_non_ansii_key:

    cmp ah,0x47
    jne .shell_write_per_char

    mov ah,0x03
    xor bh,bh
    int 0x10

    mov word [ds:LENGTH_COUNTER],0
    
    mov ah,0x02
    xor bh,bh
    mov dl,8
    int 0x10

    jmp .shell_poll

.shell_write_per_char:

    lea di,[CHAR_BUFFER]
    mov cx,[DS : LENGTH_COUNTER]
    add di,cx
    mov byte [di],al

    inc word [DS : LENGTH_COUNTER]

    mov ah,0x0E
    int 0x10

.shell_return:

    jmp .shell_poll

shell_end:

    popa
    ret

backspace_handler:

    pusha
    cmp word [DS : LENGTH_COUNTER],0
    jbe .backspace_handler_done
    
.handling:

    dec word [DS : LENGTH_COUNTER]

    lea di,[DS : CHAR_BUFFER]
    add di,word [DS : LENGTH_COUNTER]
    mov byte [di],0

    mov al,0x08
    mov ah,0x0E
    int 0x10
    mov al,' '
    int 0x10
    mov al,0x08
    int 0x10

.backspace_handler_done:

    popa
    ret
    
strcmp:

.iter_check:

    mov al,[si]
    mov bl,[di]
    cmp al,bl
    jne .done_neq
    
    test al,al
    jz .done_eq 
    
    inc si
    inc di
    jmp .iter_check

.done_neq:

    mov ax,1
    jmp .strcmp_end

.done_eq:

    xor ax,ax
    jmp .strcmp_end

.strcmp_end:

    ret

%include "./include/static-data.s"

SECTOR_BOOT_DRIVE: db 0