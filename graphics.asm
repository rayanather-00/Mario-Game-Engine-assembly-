section .data.                                                                  ;pre defined section by assembler for data
   ;tiles
    %include "brick.inc"
    %include "brksnw.inc"
    %include "coin.inc"
    %include "ques.inc"
    %include "ques_snw.inc"
    %include "pipeTop.inc"
    %include "pipeBot.inc"
    %include "stair.inc"
    %include "grass.inc"
    %include "flagTop.inc"
    %include "flagBot.inc"
    %include "emptyQue.inc"
    %include "castleUp.inc"
    %include "castleTp.inc"


    ;characters
    %include "mario.inc"
    %include "mariospr.inc"
    %include "santa.inc"
    %include "santaspr.inc"
    %include "bat.inc"
    %include "bat_j.inc"
    %include "dino.inc"
    %include "dino_elf.inc"
    %include "dino_cry.inc"
    %include "dinoec.inc"
    %include "turtle.inc"
    %include "trtlsnw.inc"
    %include "shroom.inc"
    %include "shrmelf.inc"
    %include "shell.inc"
    %include "shellsnw.inc"
    %include "spr_djk.inc"
    %include "yjhspr.inc"
    %include "yjhs.inc"
    %include "djk.inc"





    ;maps
    %include "tileMap1.inc"

    ;data
    map_cols  equ 60          ;faster than declaring variable as constant, simply places value where in code
    map_rows equ 12
    map_size  equ 720   
    orig_map  equ tile_Map    ;duplicate map
    camera_max equ 640;this is for scrolling
    cam_col: dw 0
    cam_x:   dw 0

    work_map: times 720 db 0     ;map we will be using
    frame_segment: dw 0
    last_tick: dw 0
    max_enemies equ 6
enemy_count: dw max_enemies

is_paused: db 0



enemy_list:
    ; 4 goombas
    db 1, -1
    dw 192, 168
    db 1, -1
    dw 368, 168
    db 1, -1
    dw 528, 168
    db 1, -1
    dw 720, 168

    ; 2 koopas
    db 2, -1
    dw 448, 168
    db 2, -1
    dw 656, 168

;--------------------------------------------------------------------------------
;--------------------------------------------------------------------------------



functions:

;------------------------------
sky_palette:
    mov dx, 03C8h
    mov al, 250 ;index 250 is used for our sky color
    out dx, al

    color_sky:
        inc dx
        mov al, 46
        out dx, al
        mov al, 63
        out dx, al
        mov al, 60
        out dx, al
        ret

;------------------------------

draw_map:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov ax, [cam_x]
    cmp ax, camera_max
    jbe .valid
    mov ax, camera_max

.valid:
    mov bx, ax
    and bx, 0fh
    neg bx

    shr ax, 4
    mov si, work_map
    add si, ax

    mov di, map_rows
    mov dx, 8

.row_loop:
    push bx
    mov cx, 21

.col_loop:
    xor ah, ah
    mov al, [si]

    push cx
    push dx
    push bx
    push ax
    call DrawTile
    add sp, 8

    inc si
    add bx, 16
    loop .col_loop

    pop bx
    add si, 39
    add dx, 16
    dec di
    jnz .row_loop

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret

;------------------------------
  
make_segment:
    push ax
    push bx
    push es

    push cs
    pop es
    mov ah, 4Ah
    mov bx, 1000h
    int 21h

    mov ah, 48h
    mov bx, 1000h
    int 21h
    jnc .got_seg

    mov ax, cs
    add ax, 1000h

.got_seg:
    mov [frame_segment], ax
    pop es
    pop bx
    pop ax
    ret

    wait_tick:  
        push ax
        push es
        mov ax, 0040h
        mov es, ax

    .loop_tick:
        mov ax, [es:006Ch]
        cmp ax, [last_tick]
        je .loop_tick
        mov [last_tick], ax
        pop es
        pop ax
        ret



;------------------------------

get_tile:
    push bp
    mov bp, sp
    push bx
    push cx
    push dx
    push si

    mov ax, [bp+4]
    cmp ax, 0
    jl .oob
    cmp ax, map_rows * 16
    jge .oob
    shr ax, 4
    mov cx, ax

    mov ax, [bp+6]
    cmp ax, 0
    jl .oob
    cmp ax, map_cols * 16
    jge .oob
    shr ax, 4
    mov si, ax

    mov ax, cx
    mov dx, map_cols
    mul dx
    add si, ax

    mov bx, work_map
    mov al, [bx + si]
    jmp .done

.oob:
    xor al, al

.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop bp
    ret

;------------------------------

DrawTile:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si

    mov al, [bp+4]
    mov bx, [bp+6]
    mov dx, [bp+8]

    cmp al, 0
    jne not_zero                               
    jmp near exit_draw

not_zero:
    cmp al, 1                              
    jne .chk_stair
    mov si, grass_block
    call draw_16x16
    jmp near exit_draw

.chk_stair:
    cmp al, 2                              
    jne .chk_coin
    mov si, Stair_block
    call draw_16x16
    jmp near exit_draw

.chk_coin:
    cmp al, 3                            
    jne .chk_ques
    mov si, coin
    call draw_16x16
    jmp near exit_draw

.chk_ques:
    cmp al, 4                              
    jne .chk_brick
    mov si, question
    call draw_16x16
    jmp near exit_draw

.chk_brick:
    cmp al, 5                             
    jne .chk_pipe
    mov si, brick
    call draw_16x16
    jmp near exit_draw

.chk_pipe:
    cmp al, 6
    jne .chk_pipe_top
    mov si, pipe_Bottom
    call draw_32x16
    jmp near exit_draw

.chk_pipe_top:
    cmp al, 11
    jne .chk_castle_bot
    mov si, Pipe_top
    call draw_32x16          
    jmp near exit_draw

.chk_castle_bot:
    cmp al, 7
    jne .chk_castle_top
    mov si, castle_Bottom
    call draw_16x16
    jmp near exit_draw

.chk_castle_top:
    cmp al, 8
    jne .chk_flag
    mov si, castle_Top
    call draw_16x16
    jmp near exit_draw

.chk_flag:
    cmp al, 9
    jne .chk_flag_top
    mov si, flag_Bottom
    call draw_16x16
    jmp near exit_draw

.chk_flag_top:
    cmp al, 12
    jne .chk_used
    mov si, flag_Top
    call draw_16x16           
    jmp near exit_draw

.chk_used:
    cmp al, 13
    jne .chk_gate
    mov si, Empty_question
    call draw_16x16
    jmp near exit_draw

.chk_gate:
    cmp al, 10
    jne near exit_draw

    push ax
    push bx
    push cx
    push dx
    push di
    push bp

    mov bp, 16
.gate_row:
    cmp dx, 0
    jl .gate_next_row
    cmp dx, 200
    jge .gate_next_row

    mov cx, 16
    mov ax, bx
.gate_col:
    cmp ax, 0
    jl .gate_skip_px
    cmp ax, 320
    jge .gate_skip_px

    push ax
    push cx
    push dx
    mov cx, ax
    mov ax, 320
    mul dx
    add ax, cx
    mov di, ax
    mov byte [es:di], 0
    pop dx
    pop cx
    pop ax

.gate_skip_px:
    inc ax
    loop .gate_col

.gate_next_row:
    inc dx
    dec bp
    jnz .gate_row

    pop bp
    pop di
    pop dx
    pop cx
    pop bx
    pop ax

exit_draw:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret
    

;------------------------------

map_reset:
    push ax
    push cx
    push si
    push di
    push es

    push ds
    pop es

    mov si, orig_map
    mov di, work_map
    mov cx, map_size
    cld
    rep movsb

    pop es
    pop di
    pop si
    pop cx
    pop ax
    ret

;------------------------------

draw_16x16:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    mov bp, 16
    cld
.row_loop:
    push si

    cmp dx, 0
    jl .next_row
    cmp dx, 200
    jge .next_row

    mov cx, 16
    mov ax, bx
    cmp ax, 0
    jge .check_right

    neg ax
    cmp ax, cx
    jge .next_row
    add si, ax
    sub cx, ax
    xor ax, ax
    jmp .calc_offset

.check_right:
    cmp ax, 320
    jge .next_row
    mov di, ax
    add di, cx
    cmp di, 320
    jle .calc_offset
    mov cx, 320
    sub cx, ax

.calc_offset:
    push cx
    mov cx, ax
    push dx
    mov ax, 320
    mul dx
    add ax, cx
    mov di, ax
    pop dx
    pop cx

.col_loop:
    lodsb
    test al, al
    jz .skip_pixel
    mov [es:di], al
.skip_pixel:
    inc di
    loop .col_loop

.next_row:
    pop si
    add si, 16
    inc dx
    dec bp
    jnz .row_loop

    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

;------------------------------

draw_16x32:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    mov bp, 32
    cld
.row_loop:
    push si

    cmp dx, 0
    jl .next_row
    cmp dx, 200
    jge .next_row

    mov cx, 16
    mov ax, bx
    cmp ax, 0
    jge .check_right

    neg ax
    cmp ax, cx
    jge .next_row
    add si, ax
    sub cx, ax
    xor ax, ax
    jmp .calc_offset

.check_right:
    cmp ax, 320
    jge .next_row

.calc_offset:
    push cx
    mov cx, ax
    push dx
    mov ax, 320
    mul dx
    add ax, cx
    mov di, ax
    pop dx
    pop cx

.col_loop:
    lodsb
    test al, al
    jz .skip_pixel
    mov [es:di], al
.skip_pixel:
    inc di
    loop .col_loop

.next_row:
    pop si
    add si, 16
    inc dx
    dec bp
    jnz .row_loop

    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


draw_32x16:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    mov bp, 16
    cld
.row_loop:
    push si

    cmp dx, 0
    jl .next_row
    cmp dx, 200
    jge .next_row

    mov cx, 32
    mov ax, bx
    cmp ax, 0
    jge .check_right

    neg ax
    cmp ax, cx
    jge .next_row
    add si, ax
    sub cx, ax
    xor ax, ax
    jmp .calc_offset

.check_right:
    cmp ax, 320
    jge .next_row
    mov di, ax
    add di, cx
    cmp di, 320
    jle .calc_offset
    mov cx, 320
    sub cx, ax

.calc_offset:
    push cx
    mov cx, ax
    push dx
    mov ax, 320
    mul dx
    add ax, cx
    mov di, ax
    pop dx
    pop cx

.col_loop:
    lodsb
    test al, al
    jz .skip_pixel
    mov [es:di], al
.skip_pixel:
    inc di
    loop .col_loop

.next_row:
    pop si
    add si, 32
    inc dx
    dec bp
    jnz .row_loop

    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


update_camera:
    push ax
    push cx
    push dx

    cmp word [MARIO_X], 160
    jbe .done

    mov ax, [MARIO_X]
    sub ax, 160

    mov cx, [cam_x]
    add cx, ax
    cmp cx, camera_max
    jbe .check_forward
    mov cx, camera_max

.check_forward:
    cmp cx, [cam_x]
    jbe .done

    mov dx, cx
    sub dx, [cam_x]
    mov [cam_x], cx
    sub word [MARIO_X], dx

    mov ax, cx
    shr ax, 4
    mov [cam_col], ax

.done:
    pop dx
    pop cx
    pop ax
    ret


draw_enemies:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov cx, [enemy_count]
    test cx, cx
    jz .done
    mov di, enemy_list

.loop_enemy:
    mov al, [di]            ; type
    cmp al, 0
    je .next

    mov bx, [di+2]          
    sub bx, [cam_x]       
    cmp bx, -16
    jl .next
    cmp bx, 320
    jge .next

    mov dx, [di+4]      

    cmp al, 1
    jne .chk_koopa
    mov si, dino
    jmp .draw_now

.chk_koopa:
    cmp al, 2
    jne .chk_shell
    mov si, turtle
    jmp .draw_now

.chk_shell:
    cmp al, 3
    jne .next
    mov si, shell 

.draw_now:
    push cx
    push di
    call draw_16x16
    pop di
    pop cx

.next:
    add di, 6
    loop .loop_enemy

.done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

load_level:
    push ax
    call map_reset
    mov word [cam_x], 0
    mov word [cam_col], 0
    pop ax
    ret

draw_coin_pop:
    CMP BYTE [COIN_POP_ACTIVE], 0
    JE .DONE

    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    MOV SI, coin
    MOV BX, [COIN_POP_X]
    SUB BX, [cam_x]
    MOV DX, [COIN_POP_Y]

    CALL draw_16x16

    POP SI
    POP DX
    POP BX
    POP AX

.DONE:
    RET

DRAW_HUD_CHAR:
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP

    MOV [HUD_X], BX
    MOV [HUD_Y], DX

    XOR AH, AH
    SHL AX, 3
    MOV SI, hud_font
    ADD SI, AX

    MOV DI, DX
    SHL DI, 6
    MOV AX, DX
    SHL AX, 8
    ADD DI, AX
    ADD DI, BX

    MOV BP, 8

.ROW:
    MOV AL, [SI]
    MOV AH, 80H
    MOV CX, 8

.COL:
    TEST AL, AH
    JZ .SKIP_PIXEL
    MOV BYTE [ES:DI], 4 ;for color red

.SKIP_PIXEL:
    SHR AH, 1
    INC DI
    LOOP .COL

    ADD DI, 312
    INC SI
    DEC BP
    JNZ .ROW

    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET

DRAW_HUD_NUMBER:
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV [HUD_X], BX
    MOV [HUD_Y], DX
    MOV BYTE [HUD_DIGIT_COUNT], 0

    CMP AX, 0
    JNE .CONVERT

    PUSH WORD 0
    MOV BYTE [HUD_DIGIT_COUNT], 1
    JMP .DRAW

.CONVERT:
    XOR DX, DX
    MOV CX, 10
    DIV CX
    PUSH DX
    INC BYTE [HUD_DIGIT_COUNT]
    CMP AX, 0
    JNE .CONVERT

.DRAW:
    XOR CX, CX
    MOV CL, [HUD_DIGIT_COUNT]

.NEXT_DIGIT:
    POP AX
    MOV BX, [HUD_X]
    MOV DX, [HUD_Y]
    CALL DRAW_HUD_CHAR
    ADD WORD [HUD_X], 8
    LOOP .NEXT_DIGIT

    POP DX
    POP CX
    POP BX
    POP AX
    RET

DRAW_HUD:
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH CX

    ; HP LABEL
    MOV AL, 10
    MOV BX, 240
    MOV DX, 5
    CALL DRAW_HUD_CHAR

    MOV AL, 11
    MOV BX, 248
    MOV DX, 5
    CALL DRAW_HUD_CHAR

    ; THREE HEARTS
    MOV CX, 3
    MOV BX, 264

.HEART_LOOP:
    MOV AL, 15
    CMP CL, [MARIO_HEALTH]
    JG .EMPTY_HEART

    MOV AL, 14

.EMPTY_HEART:
    MOV DX, 5
    CALL DRAW_HUD_CHAR

    ADD BX, 10
    LOOP .HEART_LOOP
    ; DRAW TIMER LABEL (S)
    MOV AL, 13
    MOV BX, 5
    MOV DX, 5
    CALL DRAW_HUD_CHAR

    ; DRAW TIMER VALUE
    MOV AX, [GAME_TIME]
    MOV BX, 15
    MOV DX, 5
    CALL DRAW_HUD_NUMBER
    ; COIN LABEL
    MOV AL, 12
    MOV BX, 240
    MOV DX, 17
    CALL DRAW_HUD_CHAR

    MOV AX, [COIN_COUNT]
    MOV BX, 250
    MOV DX, 17
    CALL DRAW_HUD_NUMBER

    ; SCORE LABEL
    MOV AL, 13
    MOV BX, 240
    MOV DX, 29
    CALL DRAW_HUD_CHAR

    MOV AX, [SCORE]
    MOV BX, 250
    MOV DX, 29
    CALL DRAW_HUD_NUMBER

    POP CX
    POP DX
    POP BX
    POP AX
    RET
;------------------------------
dim_frame:
    push ax
    push bx
    push dx
    push di
    push es

    mov ax, [frame_segment]
    mov es, ax

    mov dx, 0
.y_loop:
    test dx, 1
    jz .next_row

    mov bx, 0
.x_loop:
    push dx
    mov ax, 320
    mul dx
    add ax, bx
    mov di, ax
    pop dx

    mov byte [es:di], 0

    inc bx
    cmp bx, 320
    jl .x_loop

.next_row:
    inc dx
    cmp dx, 200
    jl .y_loop

    pop es
    pop di
    pop dx
    pop bx
    pop ax
    ret

;------------------------------
print_pause_text:
    push ax
    push bx
    push dx
    push si


    mov ah, 02h
    mov bh, 0
    mov dh, 11
    mov dl, 17
    int 10h
    mov si, msg_paused
    call .print_z

    mov ah, 02h
    mov bh, 0
    mov dh, 13
    mov dl, 14
    int 10h
    mov si, msg_cont
    call .print_z

    pop si
    pop dx
    pop bx
    pop ax
    ret

.print_z:
    mov ah, 0Eh
    mov bh, 0
    mov bl, 15
.ch_loop:
    lodsb
    test al, al
    jz .ch_done
    int 10h
    jmp .ch_loop
.ch_done:
    ret

;------------------------------
draw_pause_box:

    push ax
    push bx
    push cx
    push dx
    push di
    push es

    mov ax, [frame_segment]
    mov es, ax

    mov dx, 75
.row_loop:
    mov bx, 96
    mov cx, 120

.col_loop:
    push ax
    push cx
    push dx
    mov ax, 320
    mul dx
    add ax, bx
    mov di, ax

    cmp dx, 75
    je .border
    cmp dx, 124
    je .border
    cmp bx, 96
    je .border
    cmp bx, 215
    je .border

    mov byte [es:di], 0     
    jmp .px_done

.border:
    mov byte [es:di], 15     

.px_done:
    pop dx
    pop cx
    pop ax
    inc bx
    loop .col_loop

    inc dx
    cmp dx, 125
    jl .row_loop

    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret



;------------------------------
handle_pause_state:
    push ax

    cmp byte [is_paused], 1
    je .paused_state

    cmp byte [P_KEY], 1
    jne .done

    mov byte [P_KEY], 0
    mov byte [is_paused], 1
    call dim_frame
    call draw_pause_box
    jmp .done

.paused_state:
    cmp byte [ENTER_KEY], 1
    jne .done

    mov byte [ENTER_KEY], 0
    mov byte [is_paused], 0

.done:
    pop ax
    ret
prog_end:


; FOR THE END OF THE GAME 
print_end_text:
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    MOV AH, 02H
    MOV BH, 0
    MOV DH, 9
    MOV DL, 16
    INT 10H

    MOV SI, msg_level_complete
    CALL .PRINT

    MOV AH, 02H
    MOV BH, 0
    MOV DH, 11
    MOV DL, 13
    INT 10H

    MOV SI, msg_level_finished
    CALL .PRINT

    MOV AH, 02H
    MOV BH, 0
    MOV DH, 13
    MOV DL, 12
    INT 10H

    MOV SI, msg_end_exit
    CALL .PRINT

    POP SI
    POP DX
    POP BX
    POP AX
    RET

.PRINT:
    MOV AH, 0EH
    MOV BH, 0
    MOV BL, 15

.NEXT:
    LODSB
    CMP AL, 0
    JE .DONE
    INT 10H
    JMP .NEXT

.DONE:
    RET
draw_end_box:
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH ES

    MOV AX, [frame_segment]
    MOV ES, AX

    MOV DX, 55

.ROW:
    MOV BX, 64
    MOV CX, 192

.COL:
    MOV AL, 1

    ; GOLDEN BORDER
    CMP DX, 55
    JE .BORDER
    CMP DX, 144
    JE .BORDER
    CMP BX, 64
    JE .BORDER
    CMP BX, 255
    JE .BORDER

    JMP SHORT .DRAW

.BORDER:
    MOV AL, 14

.DRAW:
    PUSH AX
    MOV AX, 320
    MUL DX
    ADD AX, BX
    MOV DI, AX
    POP AX

    MOV [ES:DI], AL

    INC BX
    LOOP .COL

    INC DX
    CMP DX, 145
    JB .ROW

    POP ES
    POP DI
    POP DX
    POP CX
    POP BX
    POP AX
    RET




GET_CHAR_SPRITE:
    push ax
    push bx

    cmp byte [SELECTED_CHAR], 1
    jne .not_santa
    jmp near .char_santa
.not_santa:
    cmp byte [SELECTED_CHAR], 2
    jne .not_dokja
    jmp near .char_dokja
.not_dokja:
    cmp byte [SELECTED_CHAR], 3
    jne .char_mario
    jmp near .char_yjh
.char_mario:

    ; --- 0: MARIO ---
    cmp byte [ON_GROUND], 0
    jne .mario_not_jump
    jmp near .mario_jump
.mario_not_jump:
    cmp word [VELOCITY_X], 0
    je .mario_idle
    call .check_step
    cmp byte [ANIM_FRAME], 0
    je .mario_idle
    cmp byte [FACING_DIRECTION], 0
    je .mario_run_l
    mov si, mario_run
    jmp near .done
.mario_run_l:
    mov si, mario_run_left
    jmp near .done
.mario_jump:
    cmp byte [FACING_DIRECTION], 0
    je .mario_jump_l
    mov si, mario_jump
    jmp near .done
.mario_jump_l:
    mov si, mario_jump_left
    jmp near .done
.mario_idle:
    cmp byte [FACING_DIRECTION], 0
    je .mario_idle_l
    mov si, mario
    jmp near .done
.mario_idle_l:
    mov si, mario_left
    jmp near .done

    ; --- 1: SANTA ---
.char_santa:
    cmp byte [ON_GROUND], 0
    jne .santa_not_jump
    jmp near .santa_jump
.santa_not_jump:
    cmp word [VELOCITY_X], 0
    je .santa_idle
    call .check_step
    cmp byte [ANIM_FRAME], 0
    je .santa_idle
    cmp byte [FACING_DIRECTION], 0
    je .santa_run_l
    mov si, santa_run
    jmp near .done
.santa_run_l:
    mov si, santa_run_left
    jmp near .done
.santa_jump:
    cmp byte [FACING_DIRECTION], 0
    je .santa_jump_l
    mov si, santa_jump
    jmp near .done
.santa_jump_l:
    mov si, santa_jump_left
    jmp near .done
.santa_idle:
    cmp byte [FACING_DIRECTION], 0
    je .santa_idle_l
    mov si, santa
    jmp near .done
.santa_idle_l:
    mov si, santa_left
    jmp near .done

    ; --- 2: DOKJA ---
.char_dokja:
    cmp byte [ON_GROUND], 0
    jne .dokja_not_jump
    jmp near .dokja_jump
.dokja_not_jump:
    cmp word [VELOCITY_X], 0
    je .dokja_idle
    call .check_step
    cmp byte [ANIM_FRAME], 0
    je .dokja_idle
    cmp byte [FACING_DIRECTION], 0
    je .dokja_run_l
    mov si, dokja_run
    jmp near .done
.dokja_run_l:
    mov si, dokja_run_left
    jmp near .done
.dokja_jump:
    cmp byte [FACING_DIRECTION], 0
    je .dokja_jump_l
    mov si, dokja_jump
    jmp near .done
.dokja_jump_l:
    mov si, dokja_jump_left
    jmp near .done
.dokja_idle:
    cmp byte [FACING_DIRECTION], 0
    je .dokja_idle_l
    mov si, dokja
    jmp near .done
.dokja_idle_l:
    mov si, dokja_left
    jmp near .done

    ; --- 3: YJH ---
.char_yjh:
    cmp byte [ON_GROUND], 0
    jne .yjh_not_jump
    jmp near .yjh_jump
.yjh_not_jump:
    cmp word [VELOCITY_X], 0
    je .yjh_idle
    call .check_step
    cmp byte [ANIM_FRAME], 0
    je .yjh_idle
    cmp byte [FACING_DIRECTION], 0
    je .yjh_run_l
    mov si, yjh_run
    jmp near .done
.yjh_run_l:
    mov si, yjh_run_left
    jmp near .done
.yjh_jump:
    cmp byte [FACING_DIRECTION], 0
    je .yjh_jump_l
    mov si, yjh_jump
    jmp near .done
.yjh_jump_l:
    mov si, yjh_jump_left
    jmp near .done
.yjh_idle:
    cmp byte [FACING_DIRECTION], 0
    je .yjh_idle_l
    mov si, yjh
    jmp near .done
.yjh_idle_l:
    mov si, yjh_left
    jmp near .done

.check_step:
    mov ax, [MARIO_X]
    add ax, [cam_x]
    mov bx, ax
    sub ax, [LAST_ANIM_X]
    jns .abs_ok
    neg ax
.abs_ok:
    cmp ax, 5
    jb .step_done
    mov [LAST_ANIM_X], bx
    xor byte [ANIM_FRAME], 1
.step_done:
    ret

.done:
    pop bx
    pop ax
    ret

DRAW_CHAR_SELECT:
    push ax
    push bx
    push dx
    push si
    push es

    ; Clear offscreen buffer to sky color (250)
    mov ax, [frame_segment]
    mov es, ax
    xor di, di
    mov cx, 32000
    mov ah, 250
    mov al, 250
    cld
    rep stosw

    ; Draw preview sprite in center
    mov byte [ON_GROUND], 1
    mov word [VELOCITY_X], 0
    call GET_CHAR_SPRITE
    mov bx, 152
    mov dx, 95
    call draw_16x16

    ; Copy buffer to VGA memory (0A000h)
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

    ; Print menu text via BIOS teletype
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 11
    int 10h
    mov si, msg_char_menu
    call .print_str

    mov ah, 02h
    mov bh, 0
    mov dh, 8
    mov dl, 14
    int 10h
    mov si, msg_char_0
    call .print_str

    mov ah, 02h
    mov bh, 0
    mov dh, 9
    mov dl, 14
    int 10h
    mov si, msg_char_1
    call .print_str

    mov ah, 02h
    mov bh, 0
    mov dh, 10
    mov dl, 14
    int 10h
    mov si, msg_char_2
    call .print_str

    mov ah, 02h
    mov bh, 0
    mov dh, 11
    mov dl, 14
    int 10h
    mov si, msg_char_3
    call .print_str

    ; Show active selection index at bottom
    mov ah, 02h
    mov bh, 0
    mov dh, 17
    mov dl, 4
    int 10h
    mov si, msg_char_hint
    call .print_str

    pop es
    pop si
    pop dx
    pop bx
    pop ax
    ret

.print_str:
    mov ah, 0Eh
    mov bh, 0
    mov bl, 15
.next_ch:
    lodsb
    test al, al
    jz .str_done
    int 10h
    jmp .next_ch
.str_done:
    ret