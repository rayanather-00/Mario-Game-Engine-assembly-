
; EVERYTHING RELATED TO COLLISION in this file ignore the name of file
IS_SOLID_TILE:
    PUSH BP
    MOV BP, SP
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    ; GET WORLD X AND MAP Y
    MOV AX, [BP+6]
    ADD AX, [cam_x]
    MOV BX, AX

    MOV AX, [BP+4]
    SUB AX, 8
    MOV DX, AX

    ; CHECK CURRENT TILE
    PUSH BX
    PUSH DX
    CALL get_tile
    ADD SP, 4

    CMP AL, 1
    JE .SOLID
    CMP AL, 2
    JE .SOLID
    CMP AL, 4
    JE .SOLID
    CMP AL, 5
    JE .SOLID
    CMP AL, 6
    JE .SOLID
    CMP AL, 7
    JE .SOLID
    CMP AL, 8
    JE .SOLID
    CMP AL, 10
    JE .SOLID
    CMP AL, 11
    JE .SOLID
    CMP AL, 13
    JE .SOLID

    ; CHECK PREVIOUS TILE FOR THE SECOND HALF OF PIPES
    MOV AX, BX
    AND AX, 0FFF0H
    SUB AX, 16

    PUSH AX
    PUSH DX
    CALL get_tile
    ADD SP, 4

    CMP AL, 6
    JE .SOLID
    CMP AL, 11
    JE .SOLID

    XOR AL, AL
    JMP .DONE

.SOLID:
    MOV AL, 1

.DONE:
    POP SI
    POP DX
    POP CX
    POP BX
    POP BP
    RET



    CHECK_WALL_CONTACT:
        PUSH AX
        PUSH BX

        CMP WORD [VELOCITY_X], 0
        JNE .CHECK_DIRECTION
        JMP NEAR .DONE

    .CHECK_DIRECTION:
        JNL .SKIP_LEFT
        JMP NEAR .CHECK_LEFT
        .SKIP_LEFT:

        ; CHECK RIGHT UPPER CORNER
        MOV AX, [MARIO_X]
        ADD AX, 15
        MOV BX, [MARIO_Y]
        INC BX
        PUSH AX
        PUSH BX
        CALL IS_SOLID_TILE
        ADD SP, 4

        CMP AL, 1
        JE .RIGHT_HIT

        ; CHECK RIGHT LOWER CORNER
        MOV AX, [MARIO_X]
        ADD AX, 15
        MOV BX, [MARIO_Y]
        ADD BX, 14
        PUSH AX
        PUSH BX
        CALL IS_SOLID_TILE
        ADD SP, 4

        CMP AL, 1
        JE .RIGHT_HIT
        JMP NEAR .DONE

    .RIGHT_HIT:
    PUSH CX
    PUSH DX

    ; GET WORLD X OF MARIO'S RIGHT EDGE
    MOV AX, [MARIO_X]
    ADD AX, [cam_x]
    ADD AX, 15

    ; GET LEFT EDGE OF THE 16-PIXEL CELL
    AND AX, 0FFF0H
    MOV DX, AX

    ; CHECK THE TILE AT MARIO'S FEET
    MOV AX, [MARIO_Y]
    ADD AX, 14
    SUB AX, 8

    PUSH DX
    PUSH AX
    CALL get_tile
    ADD SP, 4

    ; IF CURRENT CELL IS EMPTY, CHECK PREVIOUS CELL
    CMP AL, 0
    JNE .RIGHT_SNAP

    MOV AX, DX
    SUB AX, 16

    MOV BX, [MARIO_Y]
    ADD BX, 14
    SUB BX, 8

    PUSH AX
    PUSH BX
    CALL get_tile
    ADD SP, 4

    ; PREVIOUS CELL CONTAINS THE PIPE
    CMP AL, 6
    JE .PIPE_SECOND_HALF

    CMP AL, 11
    JE .PIPE_SECOND_HALF

    JMP .RIGHT_SNAP

.PIPE_SECOND_HALF:
    SUB DX, 16

    .RIGHT_SNAP:
    ; PLACE MARIO BEFORE THE SOLID OBJECT
    MOV AX, DX
    SUB AX, 16
    SUB AX, [cam_x]

    MOV [MARIO_X], AX
    MOV BYTE [MARIO_X_FRAC], 0
    MOV WORD [VELOCITY_X], 0

    POP DX
    POP CX
    JMP NEAR .DONE

    .CHECK_LEFT:
        ; CHECK LEFT UPPER CORNER
        MOV AX, [MARIO_X]
        MOV BX, [MARIO_Y]
        INC BX
        PUSH AX
        PUSH BX
        CALL IS_SOLID_TILE
        ADD SP, 4

        CMP AL, 1
        JE .LEFT_HIT

        ; CHECK LEFT LOWER CORNER
        MOV AX, [MARIO_X]
        MOV BX, [MARIO_Y]
        ADD BX, 14
        PUSH AX
        PUSH BX
        CALL IS_SOLID_TILE
        ADD SP, 4

        CMP AL, 1
    JNE .CHECK_LEFT_LOWER
    JMP NEAR .LEFT_HIT

    .CHECK_LEFT_LOWER:
        ; CHECK LEFT LOWER CORNER
        JMP NEAR .DONE

    .LEFT_HIT:
        MOV AX, [MARIO_X]
        ADD AX, [cam_x]
        AND AX, 0FFF0H
        ADD AX, 16
        SUB AX, [cam_x]

        MOV [MARIO_X], AX
        MOV BYTE [MARIO_X_FRAC], 0
        MOV WORD [VELOCITY_X], 0

    .DONE:
        POP BX
        POP AX
        RET


CHECK_GROUND_CEILING:
    PUSH AX
    PUSH BX

    MOV BYTE [ON_GROUND], 0

    CMP WORD [VELOCITY_Y], 0
    JGE .CHECK_NOT_UP
    JMP NEAR .CHECK_UP

.CHECK_NOT_UP:
    JG .CHECK_DOWN

    ; CHECK ONE PIXEL BELOW MARIO'S FEET
    MOV AX, [MARIO_X]
    INC AX
    MOV BX, [MARIO_Y]
    ADD BX, 16
    PUSH AX
    PUSH BX
    CALL IS_SOLID_TILE
    ADD SP, 4

    CMP AL, 1
    JE .STANDING

    MOV AX, [MARIO_X]
    ADD AX, 14
    MOV BX, [MARIO_Y]
    ADD BX, 16
    PUSH AX
    PUSH BX
    CALL IS_SOLID_TILE
    ADD SP, 4

    CMP AL, 1
    JE .STANDING
    JMP NEAR .DONE

.STANDING:
    MOV BYTE [ON_GROUND], 1
    JMP NEAR .DONE

.CHECK_DOWN:
    ; CHECK BELOW MARIO
    MOV AX, [MARIO_X]
    INC AX
    MOV BX, [MARIO_Y]
    ADD BX, 15
    PUSH AX
    PUSH BX
    CALL IS_SOLID_TILE
    ADD SP, 4

    CMP AL, 1
    JE .LAND

    MOV AX, [MARIO_X]
    ADD AX, 14
    MOV BX, [MARIO_Y]
    ADD BX, 15
    PUSH AX
    PUSH BX
    CALL IS_SOLID_TILE
    ADD SP, 4

    CMP AL, 1
    JE .LAND
    JMP NEAR .DONE

.LAND:
    ; PLACE MARIO ON TOP OF THE TILE
    MOV AX, [MARIO_Y]
    ADD AX, 15
    SUB AX, 8
    AND AX, 0FFF0H
    ADD AX, 8
    SUB AX, 16

    MOV [MARIO_Y], AX
    MOV BYTE [MARIO_Y_FRAC], 0
    MOV WORD [VELOCITY_Y], 0
    MOV BYTE [ON_GROUND], 1
    MOV BYTE [JUMP_HELDING], 0
    JMP NEAR .DONE

.CHECK_UP:
    ; CHECK ABOVE MARIO
    MOV AX, [MARIO_X]
    INC AX
    MOV BX, [MARIO_Y]
    PUSH AX
    PUSH BX
    CALL IS_SOLID_TILE
    ADD SP, 4

    CMP AL, 1
    JE .HIT_HEAD

    MOV AX, [MARIO_X]
    ADD AX, 14
    MOV BX, [MARIO_Y]
    PUSH AX
    PUSH BX
    CALL IS_SOLID_TILE
    ADD SP, 4

    CMP AL, 1
    JE .HIT_HEAD
    JMP NEAR .DONE

.HIT_HEAD:
    CALL CHECK_QUESTION_BLOCK

    ; PUSH MARIO BELOW THE CEILING TILE
    MOV AX, [MARIO_Y]
    SUB AX, 8
    AND AX, 0FFF0H
    ADD AX, 24

    MOV [MARIO_Y], AX
    MOV BYTE [MARIO_Y_FRAC], 0
    MOV WORD [VELOCITY_Y], 0

.DONE:
    POP BX
    POP AX
    RET


CHECK_QUESTION_BLOCK:
    PUSH AX
    PUSH BX

    MOV AX, [MARIO_X]
    INC AX
    MOV BX, [MARIO_Y]
    CALL CHECK_QUESTION_POINT

    MOV AX, [MARIO_X]
    ADD AX, 14
    MOV BX, [MARIO_Y]
    CALL CHECK_QUESTION_POINT

    POP BX
    POP AX
    RET


CHECK_QUESTION_POINT:
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    ADD AX, [cam_x]
    SUB BX, 8

    CMP AX, 0
    JL .DONE
    CMP AX, map_cols * 16
    JGE .DONE
    CMP BX, 0
    JL .DONE
    CMP BX, map_rows * 16
    JGE .DONE

    MOV CX, AX
    SHR CX, 4

    MOV AX, BX
    SHR AX, 4

    MOV DX, map_cols
    MUL DX
    ADD AX, CX

    MOV SI, AX

    CMP BYTE [work_map+SI], 4
    JNE .DONE

    MOV BYTE [work_map+SI], 13

    ; SPAWN COIN ABOVE THE BLOCK
    MOV AX, CX
    SHL AX, 4
    MOV [COIN_POP_X], AX

    MOV AX, BX
    AND AX, 0FFF0H
    SUB AX, 8
    MOV [COIN_POP_Y], AX

    MOV BYTE [COIN_POP_TIMER], 12
    MOV BYTE [COIN_POP_ACTIVE], 1

.DONE:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET