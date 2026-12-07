UI_RECT_COLOR db 0
DRAW_CHAR_SELECT:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov ax, [frame_segment]
    mov es, ax

    ; BACKGROUND
    mov bx, 0
    mov dx, 0
    mov cx, 320
    mov si, 200
    mov al, 250
    call UI_DRAW_RECT

    ; HEADER
    mov bx, 0
    mov dx, 0
    mov cx, 320
    mov si, 48
    mov al, 24
    call UI_DRAW_RECT

    ; FOOTER
    mov bx, 0
    mov dx, 174
    mov cx, 320
    mov si, 26
    mov al, 24
    call UI_DRAW_RECT

    ; CARD 0
    mov bx, 24
    mov al, 40
    cmp byte [SELECTED_CHAR], 0
    jne .card0
    mov al, 14
.card0:
    call UI_DRAW_CARD

    ; CARD 1
    mov bx, 96
    mov al, 40
    cmp byte [SELECTED_CHAR], 1
    jne .card1
    mov al, 14
.card1:
    call UI_DRAW_CARD

    ; CARD 2
    mov bx, 168
    mov al, 40
    cmp byte [SELECTED_CHAR], 2
    jne .card2
    mov al, 14
.card2:
    call UI_DRAW_CARD

    ; CARD 3
    mov bx, 240
    mov al, 40
    cmp byte [SELECTED_CHAR], 3
    jne .card3
    mov al, 14
.card3:
    call UI_DRAW_CARD

    ; CHARACTER PREVIEW
    mov byte [ON_GROUND], 1
    mov word [VELOCITY_X], 0
    call GET_CHAR_SPRITE

    xor bx, bx
    mov bl, [SELECTED_CHAR]
    mov ax, bx
    shl bx, 6
    shl ax, 3
    add bx, ax
    add bx, 48

    mov dx, 98
    call draw_16x16

    ; COPY BUFFER TO VGA
    push ds
    mov ax, [frame_segment]
    mov ds, ax
    xor si, si
    mov ax, 0A000h
    mov es, ax
    xor di, di
    mov cx, 32000
    cld
    rep movsw
    pop ds

    ; TITLE - CENTERED
    mov ah, 02h
    mov bh, 0
    mov dh, 3 ;FOR THE TITLE ROW
    mov dl, 14 ;FOR THE TITLE COL
    int 10h
    mov si, msg_char_menu
    mov bl, 14
    call UI_PRINT_STR

    ; SELECTED CHARACTER NAME
    mov ah, 02h
    mov bh, 0
    mov dh, 20 ;CHAR NAME ROW
    mov dl, 17 ;CHAR NAME COL
    int 10h

    xor bx, bx
    mov bl, [SELECTED_CHAR]

    cmp bl, 0
    je .name_mario
    cmp bl, 1
    je .name_santa
    cmp bl, 2
    je .name_dokja

    mov si, msg_char_3
    jmp .print_name

.name_mario:
    mov si, msg_char_0
    jmp .print_name

.name_santa:
    mov si, msg_char_1
    jmp .print_name

.name_dokja:
    mov si, msg_char_2

.print_name:
    mov bl, 15
    call UI_PRINT_STR

    ; ENTER TO START
    mov ah, 02h
    mov bh, 0
    mov dh, 23 ;ENTER TO START ROW
    mov dl, 15 ;ENTER TO START COL
    int 10h

    mov si, .start_text
    mov bl, 11
    call UI_PRINT_STR

    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

.start_text:
    db 'ENTER TO START', 0



; DRAW CHARACTER CARD
; BX = X POSITION
; AL = BORDER COLOR

UI_DRAW_CARD:
    push ax
    push bx
    push cx
    push dx
    push si

    mov dx, 72
    mov cx, 64
    mov si, 72
    call UI_DRAW_RECT

    add bx, 2
    mov dx, 74
    mov cx, 60
    mov si, 68
    mov al, 16
    call UI_DRAW_RECT

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; DRAW FILLED RECTANGLE
; BX = X
; DX = Y
; CX = WIDTH
; SI = HEIGHT
; AL = COLOR

UI_DRAW_RECT:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    mov [UI_RECT_COLOR], al
    mov bp, cx

    mov ax, dx
    mov cx, 320
    mul cx
    add ax, bx
    mov di, ax

    mov dx, si
    mov al, [UI_RECT_COLOR]

.rect_row:
    mov cx, bp
    rep stosb
    add di, 320
    sub di, bp
    dec dx
    jnz .rect_row

    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


; PRINT STRING
; SI = STRING
; BL = COLOR

UI_PRINT_STR:
    push ax
    push bx
    push si

.print_next:
    lodsb
    or al, al
    jz .print_done

    mov ah, 0Eh
    mov bh, 0
    int 10h
    jmp .print_next

.print_done:
    pop si
    pop bx
    pop ax
    ret







; FOR THE ENDING OF THE GAME 
GAME_OVER_SCREEN:
    ; SET FRAME BUFFER
    mov ax, [frame_segment]
    mov es, ax

    ; BACKGROUND
    mov bx, 0
    mov dx, 0
    mov cx, 320
    mov si, 200
    mov al, 1
    call UI_DRAW_RECT

    ; OUTER PANEL
    mov bx, 35
    mov dx, 48
    mov cx, 250
    mov si, 105
    mov al, 14
    call UI_DRAW_RECT

    ; INNER PANEL
    mov bx, 39
    mov dx, 52
    mov cx, 242
    mov si, 97
    mov al, 24
    call UI_DRAW_RECT

    ; COPY TO VGA
    push ds
    mov ax, [frame_segment]
    mov ds, ax
    xor si, si
    mov ax, 0A000h
    mov es, ax
    xor di, di
    mov cx, 32000
    cld
    rep movsw
    pop ds

    ; GAME OVER TITLE
    mov ah, 02h
    mov bh, 0
    mov dh, 8 ;FOR ROW
    mov dl, 15 ;FR COOL
    int 10h
    mov si, .game_over_text
    mov bl, 12
    call UI_PRINT_STR

    ; MESSAGE
    mov ah, 02h
    mov bh, 0
    mov dh, 12
    mov dl, 8
    int 10h
    mov si, .message
    mov bl, 15
    call UI_PRINT_STR

    ; EXIT INSTRUCTION
    mov ah, 02h
    mov bh, 0
    mov dh, 17
    mov dl, 9
    int 10h
    mov si, .exit_text
    mov bl, 14
    call UI_PRINT_STR

.wait:
    call wait_tick

    cmp byte [ENTER_KEY], 1
    je .exit

    cmp byte [ESC_KEY], 1
    je .exit

    jmp .wait

.exit:
    mov byte [ENTER_KEY], 0
    mov byte [ESC_KEY], 0
    jmp EXIT_GAME

.game_over_text:
    db 'GAME OVER', 0

.message:
    db 'YOUR JOURNEY ENDS HERE', 0

.exit_text:
    db 'PRESS ENTER TO EXIT', 0






;NOW WHEN MARIO COMPLETES THE LEVEL

VICTORY_SCREEN:
    ; SET FRAME BUFFER
    mov ax, [frame_segment]
    mov es, ax

    ; BACKGROUND
    mov bx, 0
    mov dx, 0
    mov cx, 320
    mov si, 200
    mov al, 250
    call UI_DRAW_RECT

    ; OUTER PANEL
    mov bx, 30
    mov dx, 45
    mov cx, 260
    mov si, 115
    mov al, 14
    call UI_DRAW_RECT

    ; INNER PANEL
    mov bx, 34
    mov dx, 49
    mov cx, 252
    mov si, 107
    mov al, 24
    call UI_DRAW_RECT

    ; COPY TO VGA
    push ds
    mov ax, [frame_segment]
    mov ds, ax
    xor si, si
    mov ax, 0A000h
    mov es, ax
    xor di, di
    mov cx, 32000
    cld
    rep movsw
    pop ds

    ; VICTORY TITLE
    mov ah, 02h
    mov bh, 0
    mov dh, 8       ; ROW: increase = DOWN, decrease = UP
    mov dl, 17    ; COLUMN: increase = RIGHT, decrease = LEFT
    int 10h
    mov si, .title
    mov bl, 14
    call UI_PRINT_STR

    ; COMPLETION MESSAGE
    mov ah, 02h
    mov bh, 0
    mov dh, 12      ; ROW
    mov dl, 10    ; COLUMN
    int 10h
    mov si, .message
    mov bl, 15
    call UI_PRINT_STR

    ; EXIT INSTRUCTION
    mov ah, 02h
    mov bh, 0
    mov dh, 17      ; ROW
    mov dl, 12   ; COLUMN
    int 10h
    mov si, .exit_text
    mov bl, 11
    call UI_PRINT_STR

.wait:
    call wait_tick

    cmp byte [ENTER_KEY], 1
    je .exit

    cmp byte [ESC_KEY], 1
    je .exit

    jmp .wait

.exit:
    mov byte [ENTER_KEY], 0
    mov byte [ESC_KEY], 0
    jmp EXIT_GAME

.title:
    db 'VICTORY!', 0

.message:
    db 'YOU FINISHED THE LEVEL!', 0

.exit_text:
    db 'PRESS ENTER TO EXIT', 0
