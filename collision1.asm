CHECK_SOLID_TILE:
    push bp
    mov bp, sp
    push bx
    push cx
    push dx
    push si

    ; Convert screen X into world X
    mov ax, [bp+6]
    add ax, [cam_x]
    push ax

    ; Convert screen Y into map Y
    mov ax, [bp+4]
    sub ax, 8
    push ax

    call get_tile
    add sp, 4

    ; Solid tile IDs
    cmp al, 1
    je .solid
    cmp al, 2
    je .solid
    cmp al, 4
    je .solid
    cmp al, 5
    je .solid
    cmp al, 6
    je .solid
    cmp al, 7
    je .solid
    cmp al, 8
    je .solid
    cmp al, 10
    je .solid
    cmp al, 11
    je .solid

    xor al, al
    jmp .done

.solid:
    mov al, 1

.done:
    pop si
    pop dx
    pop cx
    pop bx
    pop bp
    ret



COLLIDE_HORIZONTAL:
    push ax
    push bx
    cmp word [VELOCITY_X], 0
    je .done
    jl .check_left
    ; Check right upper corner
    mov ax, [MARIO_X]
    add ax, 15
    mov bx, [MARIO_Y]
    inc bx
    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    je .right_hit

    ; Check right lower corner
    mov ax, [MARIO_X]
    add ax, 15
    mov bx, [MARIO_Y]
    add bx, 14

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    jne .done

.right_hit:
    mov ax, [MARIO_X]
    add ax, [cam_x]
    add ax, 15
    and ax, 0FFF0h
    sub ax, 16
    sub ax, [cam_x]

    mov [MARIO_X], ax
    mov byte [MARIO_X_FRAC], 0
    mov word [VELOCITY_X], 0
    jmp .done

.check_left:
    ; Check left upper corner
    mov ax, [MARIO_X]
    mov bx, [MARIO_Y]
    inc bx

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    je .left_hit

    ; Check left lower corner
    mov ax, [MARIO_X]
    mov bx, [MARIO_Y]
    add bx, 14

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    jne .done

.left_hit:
    mov ax, [MARIO_X]
    add ax, [cam_x]
    and ax, 0FFF0h
    add ax, 16
    sub ax, [cam_x]

    mov [MARIO_X], ax
    mov byte [MARIO_X_FRAC], 0
    mov word [VELOCITY_X], 0

.done:
    pop bx
    pop ax
    ret




COLLIDE_VERTICAL:
    push ax
    push bx

    mov byte [ON_GROUND], 0

    cmp word [VELOCITY_Y], 0
    jl .check_up
    jg .check_down

    ; Mario has zero vertical velocity.
    ; Check one pixel below his feet.
    mov ax, [MARIO_X]
    inc ax
    mov bx, [MARIO_Y]
    add bx, 16

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    je .standing

    mov ax, [MARIO_X]
    add ax, 14
    mov bx, [MARIO_Y]
    add bx, 16

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    jne .done

.standing:
    mov byte [ON_GROUND], 1
    jmp .done

.check_down:
    ; Check below Mario
    mov ax, [MARIO_X]
    inc ax
    mov bx, [MARIO_Y]
    add bx, 15

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    je .land

    mov ax, [MARIO_X]
    add ax, 14
    mov bx, [MARIO_Y]
    add bx, 15

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    jne .done

.land:
    ; Place Mario on top of the tile
    mov ax, [MARIO_Y]
    add ax, 7
    and ax, 0FFF0h
    sub ax, 8

    mov [MARIO_Y], ax
    mov byte [MARIO_Y_FRAC], 0
    mov word [VELOCITY_Y], 0
    mov byte [ON_GROUND], 1
    mov byte [JUMP_HELDING], 0
    jmp .done

.check_up:
    ; Check above Mario
    mov ax, [MARIO_X]
    inc ax
    mov bx, [MARIO_Y]

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    je .hit_head

    mov ax, [MARIO_X]
    add ax, 14
    mov bx, [MARIO_Y]

    push ax
    push bx
    call CHECK_SOLID_TILE
    add sp, 4

    cmp al, 1
    jne .done

.hit_head:
    ; Push Mario below the ceiling tile
    mov ax, [MARIO_Y]
    sub ax, 8
    and ax, 0FFF0h
    add ax, 24

    mov [MARIO_Y], ax
    mov byte [MARIO_Y_FRAC], 0
    mov word [VELOCITY_Y], 0

.done:
    pop bx
    pop ax
    ret


    ;now for the collsion with the enemies


COLLIDE_ENEMIES:
    push ax
    push bx
    push cx
    push dx
    push di

    cmp byte [MARIO_DEAD], 1
    je .done

    mov cx, [enemy_count]
    mov di, enemy_list

.enemy_loop:
    cmp cx, 0
    je .done

    ; Skip defeated enemies
    cmp byte [di], 0
    je .next_enemy

    ; Mario world X
    mov ax, [MARIO_X]
    add ax, [cam_x]

    ; Enemy X
    mov bx, [di+2]

    ; Check horizontal overlap
    mov dx, ax
    add dx, 16
    cmp dx, bx
    jbe .next_enemy

    mov dx, bx
    add dx, 16
    cmp ax, dx
    jae .next_enemy

    ; Mario Y
    mov ax, [MARIO_Y]

    ; Enemy Y
    mov bx, [di+4]

    ; Check vertical overlap
    mov dx, ax
    add dx, 16
    cmp dx, bx
    jbe .next_enemy

    mov dx, bx
    add dx, 16
    cmp ax, dx
    jae .next_enemy

    ; Collision detected

    ; Check if Mario is falling
    cmp word [VELOCITY_Y], 0
    jle .player_hit

    ; Check if Mario is landing on enemy
    mov ax, [MARIO_Y]
    add ax, 16

    mov bx, [di+4]
    add bx, 8

    cmp ax, bx
    ja .player_hit

    ; Stomp detected
    cmp byte [di], 1
    je .kill_goomba

    cmp byte [di], 2
    je .turn_koopa

    ; Shell stomp
    jmp .bounce

.kill_goomba:
    mov byte [di], 0
    jmp .bounce

.turn_koopa:
    mov byte [di], 3
    jmp .bounce

.bounce:
    ; Place Mario above the enemy
    mov ax, [di+4]
    sub ax, 16
    mov [MARIO_Y], ax
    mov byte [MARIO_Y_FRAC], 0

    ; Bounce Mario upward
    mov word [VELOCITY_Y], 0FD00h
    mov byte [ON_GROUND], 0
    mov byte [JUMP_HELDING], 0
    jmp .done

.player_hit:
    ; Side collision
    mov byte [MARIO_DEAD], 1
    mov word [VELOCITY_X], 0
    mov word [VELOCITY_Y], 0
    jmp .done

.next_enemy:
    add di, 6
    dec cx
    jmp .enemy_loop

.done:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
