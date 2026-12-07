; mario position tracking
MARIO_X DW 0020H
MARIO_Y DW 00A8H
MARIO_X_FRAC DB 0
MARIO_Y_FRAC DB 0

; velocity
VELOCITY_X DW 0000H
VELOCITY_Y DW 0000H
CURRENT_MAX_SPEED DW 0200H

; bools
ON_GROUND DB 0
FACING_DIRECTION DB 1
IS_RUNNING DB 0
LEFT_KEY DB 0
RIGHT_KEY DB 0
SHIFT_KEY DB 0
SPACE_KEY DB 0
JUMP_HELDING DB 0
ESC_KEY DB 0
P_KEY:     db 0
ENTER_KEY: db 0
msg_paused: db "PAUSED", 0
msg_cont:   db "PRESS ENTER", 0

MARIO_DEAD DB 0
MARIO_HEALTH DB 3
COIN_COUNT DW 0
SCORE DW 0
INVULNERABLE_TIMER DW 0
COIN_POP_ACTIVE DB 0
COIN_POP_X DW 0
COIN_POP_Y DW 0
COIN_POP_TIMER DB 0

HUD_X DW 0
HUD_Y DW 0
HUD_DIGIT_COUNT DB 0

; for reswapn when he fell into the void
RESPAWN_X DW 0
RESPAWN_Y DW 0

;FOR THE ENDING OF THE GAME
LEVEL_COMPLETE: db 0
LEVEL_END_X equ 896

msg_level_complete db 'LEVEL COMPLETE!', 0
msg_level_finished db 'YOU FINISHED THE LEVEL!', 0
msg_end_exit db 'PRESS ENTER TO EXIT', 0
ANIM_FRAME DB 0
LAST_ANIM_X DW 0

SELECTED_CHAR DB 0          ; 0 is Mario, 1 isSanta, 2 is Dokja, 3 is YJH
CHAR_SELECTED DB 0          

msg_char_menu:  db "SELECT CHARACTER", 0
msg_char_0:     db "0. MARIO", 0
msg_char_1:     db "1. SANTA", 0
msg_char_2:     db "2. DOKJA", 0
msg_char_3:     db "3. YJH", 0
msg_char_hint:  db "0-3 OR LEFT/RIGHT, ENTER TO START", 0
IS_BONUS_LEVEL DB 0         ; 0 = normal level, 1 = Christmas bonus level
init_enemy_list: dw 192, 168, 368, 168, 528, 168, 720, 168, 448, 168, 656, 168
hud_font:
; 0-9
db 3Ch,66h,6Eh,76h,66h,66h,3Ch,00h
db 18h,38h,18h,18h,18h,18h,7Eh,00h
db 3Ch,66h,06h,0Ch,30h,60h,7Eh,00h
db 3Ch,66h,06h,1Ch,06h,66h,3Ch,00h
db 0Ch,1Ch,3Ch,6Ch,7Eh,0Ch,0Ch,00h
db 7Eh,60h,7Ch,06h,06h,66h,3Ch,00h
db 1Ch,30h,60h,7Ch,66h,66h,3Ch,00h
db 7Eh,66h,06h,0Ch,18h,18h,18h,00h
db 3Ch,66h,66h,3Ch,66h,66h,3Ch,00h
db 3Ch,66h,66h,3Eh,06h,0Ch,38h,00h

; H
db 66h,66h,66h,7Eh,66h,66h,66h,00h
; P
db 7Ch,66h,66h,7Ch,60h,60h,60h,00h
; C
db 3Ch,66h,60h,60h,60h,66h,3Ch,00h
; S
db 3Ch,66h,60h,3Ch,06h,66h,3Ch,00h

; Full heart
db 66h,0FFh,0FFh,0FFh,7Eh,3Ch,18h,00h
; Empty heart
db 66h,99h,81h,81h,42h,24h,18h,00h





; timer 
GAME_TIME DW 400
TIMER_TICKS DB 0
last_timer_tick DW 0