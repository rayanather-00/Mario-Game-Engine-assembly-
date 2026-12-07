ORG 100H
JMP START

%include "constant.inc"
%include "data.asm"
%include "graphics.asm"
%include "keyboard.asm"
%include "speed.asm"
%include "vertical.asm"
%include "timer.asm"

START:
    CALL make_segment

    MOV AX, 0013H
    INT 10H

    CALL sky_palette
    CALL map_reset
    MOV AX, [MARIO_X]
    MOV [RESPAWN_X], AX

    MOV AX, [MARIO_Y]
    MOV [RESPAWN_Y], AX
    CALL INSTALL_KEYBOARD



CHAR_SELECT_LOOP:
    CALL wait_tick
    CALL DRAW_CHAR_SELECT

    CMP BYTE [ESC_KEY], 1
    JNE .NO_ESC
    JMP NEAR EXIT_GAME
    .NO_ESC:

    CMP BYTE [ENTER_KEY], 1
    JE .CONFIRM_CHAR

    CMP BYTE [LEFT_KEY], 1
    JNE .CHK_RIGHT
    MOV BYTE [LEFT_KEY], 0
    DEC BYTE [SELECTED_CHAR]
    JNS .CHK_RIGHT
    MOV BYTE [SELECTED_CHAR], 3

.CHK_RIGHT:
    CMP BYTE [RIGHT_KEY], 1
    JNE .CHK_NUMS
    MOV BYTE [RIGHT_KEY], 0
    INC BYTE [SELECTED_CHAR]
    CMP BYTE [SELECTED_CHAR], 4
    JB .CHK_NUMS
    MOV BYTE [SELECTED_CHAR], 0

.CHK_NUMS:
    IN AL, 60H
    CMP AL, 0BH           
    JE .SET_CHAR_0
    CMP AL, 02H           
    JB CHAR_SELECT_LOOP
    CMP AL, 04H            
    JA CHAR_SELECT_LOOP
    DEC AL
    MOV [SELECTED_CHAR], AL
    JMP CHAR_SELECT_LOOP

.SET_CHAR_0:
    MOV BYTE [SELECTED_CHAR], 0
    JMP CHAR_SELECT_LOOP

.CONFIRM_CHAR:
    MOV BYTE [ENTER_KEY], 0
    MOV BYTE [CHAR_SELECTED], 1


GAME_LOOP:
    CALL wait_tick
     CALL UPDATE_GAME_TIMER ;this is timer
    CMP BYTE [ESC_KEY], 1
    JNE .CONTINUE_GAME
    JMP NEAR EXIT_GAME

.CONTINUE_GAME:

    CALL handle_pause_state

    CMP BYTE [is_paused], 1
    JE PAUSED_LOOP

    CALL UPDATE_PLAYER_FRAME

    CALL UPDATE_COIN_POP

    ; UPDATE CAMERA
    ; UPDATE CAMERA
    CALL update_camera
    CALL CHECK_VOID_DEATH

   CMP BYTE [MARIO_DEAD], 1
    JNE .CONTINUE_CHECK1
    JMP NEAR EXIT_GAME
    .CONTINUE_CHECK1:

    CALL CHECK_LEVEL_END
    CMP BYTE [LEVEL_COMPLETE], 1
    JE END_LEVEL_SCREEN

    CALL UPDATE_ENEMIES
    ; UPDATE DAMAGE PROTECTION
    CALL UPDATE_INVULNERABILITY
    ; CHECK ENEMY COLLISIONS
    CALL CHECK_ENEMY_CONTACT

    ; CHECK PLAYER DEATH
    CMP BYTE [MARIO_DEAD], 1
    JNE .CONTINUE_CHECK
    JMP NEAR EXIT_GAME
    .CONTINUE_CHECK:

    ; CLEAR OFFSCREEN BUFFER
    MOV AX, [frame_segment]
    MOV ES, AX

    XOR DI, DI
    MOV CX, 32000

    MOV AH, 250
    MOV AL, 250

    CLD
    REP STOSW

    ; DRAW MAP
    ; DRAW MAP
    CALL draw_map

    ; DRAW POPPED COIN
    CALL draw_coin_pop

    ; DRAW ENEMIES
    CALL draw_enemies

    ; DRAW MARIO
    call GET_CHAR_SPRITE
    MOV BX, [MARIO_X]
    MOV DX, [MARIO_Y]
    CALL draw_16x16
    CALL DRAW_HUD
    ; COPY OFFSCREEN BUFFER TO VIDEO MEMORY
    PUSH DS

    MOV AX, [frame_segment]
    MOV DS, AX

    XOR SI, SI

    MOV AX, 0A000H
    MOV ES, AX

    XOR DI, DI
    MOV CX, 32000

    CLD
    REP MOVSW

    POP DS

    JMP GAME_LOOP

PAUSED_LOOP:
    PUSH DS

    MOV AX, [frame_segment]
    MOV DS, AX

    XOR SI, SI

    MOV AX, 0A000H
    MOV ES, AX

    XOR DI, DI
    MOV CX, 32000

    CLD
    REP MOVSW

    POP DS

    CALL print_pause_text

    JMP GAME_LOOP


END_LEVEL_SCREEN:
    ; CLEAR FRAME BUFFER
    MOV AX, [frame_segment]
    MOV ES, AX
    XOR DI, DI
    MOV CX, 32000
    MOV AH, 250
    MOV AL, 250
    CLD
    REP STOSW

    ; DRAW FINAL SCENE
    CALL draw_map
    CALL draw_enemies

    call GET_CHAR_SPRITE
    MOV BX, [MARIO_X]
    MOV DX, [MARIO_Y]
    CALL draw_16x16

    CALL DRAW_HUD

    ; DRAW MENU BOX
    CALL draw_pause_box

    ; COPY FRAME BUFFER
    PUSH DS
    MOV AX, [frame_segment]
    MOV DS, AX
    XOR SI, SI
    MOV AX, 0A000H
    MOV ES, AX
    XOR DI, DI
    MOV CX, 32000
    CLD
    REP MOVSW
    POP DS

    ; DISPLAY MENU TEXT
    CALL print_end_text

.END_WAIT:
    CALL wait_tick

    CMP BYTE [ENTER_KEY], 1
    JE .EXIT
    CMP BYTE [ESC_KEY], 1
    JE .EXIT

    JMP .END_WAIT

.EXIT:
    MOV BYTE [ENTER_KEY], 0
    MOV BYTE [ESC_KEY], 0
    JMP EXIT_GAME


EXIT_GAME:
    CALL UNINSTALL_KEYBOARD

    MOV AX, 0003H
    INT 10H

    MOV AX, 4C00H
    INT 21H
