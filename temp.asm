; temp.asm - NASM 16-bit VGA Mode 13h (320x200x256) sprite previewer
; Assemble with: nasm -f bin temp.asm -o temp.com

bits 16
org 100h

BG_COLOR     equ 1       ; Change to 9 for bright blue if preferred
SCREEN_W     equ 320
VRAM_SEG     equ 0A000h

Start:
    ; Set VGA Mode 13h (320x200, 256 colors)
    mov ax, 0013h
    int 10h

    ; Fill entire 320x200 screen with solid blue
    call ClearScreenBlue

    ; Draw all 20 untracked (U) sprites in a grid so none overlap
    call DrawAllSprites

    ; Wait for any key press before returning to DOS
    mov ah, 00h
    int 16h

    ; Restore standard 80x25 text mode (Mode 03h)
    mov ax, 0003h
    int 10h

    ; Exit to DOS
    mov ax, 4C00h
    int 21h

; ---------------------------------------------------------------------------
; ClearScreenBlue
; Fills all 64,000 bytes (320 * 200) of VGA Mode 13h video memory with BG_COLOR
; ---------------------------------------------------------------------------
ClearScreenBlue:
    push ax
    push cx
    push di
    push es

    mov ax, VRAM_SEG
    mov es, ax
    xor di, di
    mov al, BG_COLOR
    mov ah, BG_COLOR
    mov cx, 32000           ; 32,000 words = 64,000 pixels
    rep stosw

    pop es
    pop di
    pop cx
    pop ax
    ret

; ---------------------------------------------------------------------------
; DrawSpriteRect
; Shared helper: draws width=CX, height=DX from DS:SI at top-left (BX, AX)
; Skips any byte equal to 0 (transparent).
; Inputs:
;   BX = X coordinate (column, 0..319)
;   AX = Y coordinate (row, 0..199)
;   CX = sprite width in pixels (16)
;   DX = sprite height in pixels (16 or 32)
;   SI = offset of sprite byte array in DS
; ---------------------------------------------------------------------------
DrawSpriteRect:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov di, VRAM_SEG
    mov es, di

    ; Compute starting VRAM offset: DI = Y * 320 + X
    push dx
    mov dx, SCREEN_W
    mul dx                  ; AX = Y * 320 (assumes Y < 204)
    add ax, bx
    mov di, ax
    pop dx

.row_loop:
    push cx
    push di

.col_loop:
    lodsb                   ; AL = [DS:SI], SI++
    test al, al             ; 0 = transparent
    jz .skip_pixel
    mov [es:di], al

.skip_pixel:
    inc di
    loop .col_loop

    pop di
    add di, SCREEN_W        ; Advance one scanline down (320 bytes)
    pop cx

    dec dx
    jnz .row_loop

    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; ---------------------------------------------------------------------------
; Draw16x16
; Draws a 16x16 sprite at (BX = X, AX = Y) from SI (0 = transparent)
; ---------------------------------------------------------------------------
Draw16x16:
    push cx
    push dx
    mov cx, 16
    mov dx, 16
    call DrawSpriteRect
    pop dx
    pop cx
    ret

; ---------------------------------------------------------------------------
; Draw16x32
; Draws a 16x32 sprite at (BX = X, AX = Y) from SI (0 = transparent)
; ---------------------------------------------------------------------------
Draw16x32:
    push cx
    push dx
    mov cx, 16
    mov dx, 32
    call DrawSpriteRect
    pop dx
    pop cx
    ret

; ---------------------------------------------------------------------------
; DrawAllSprites
; Places all 20 'U' sprites across the 320x200 screen (5 columns x 4 rows)
; Column X positions: 16, 76, 136, 196, 256 (60px spacing)
; Row Y positions:    8,  52,  96,  140 (44px spacing, fits 32px height cleanly)
; ---------------------------------------------------------------------------
DrawAllSprites:
    ; --- Row 1 (Y = 8) ---
    mov bx, 16
    mov ax, 8
    mov si, super_dokja
    call Draw16x32

    mov bx, 76
    mov ax, 8
    mov si, super_mario_jump
    call Draw16x32



    mov bx, 196
    mov ax, 8
    mov si, super_santa_jump
    call Draw16x32

    mov bx, 256
    mov ax, 8
    mov si, super_santa_run
    call Draw16x32

    ; --- Row 2 (Y = 52) ---
    mov bx, 16
    mov ax, 52
    mov si, super_dokja_jump
    call Draw16x32

    mov bx, 76
    mov ax, 52
    mov si, super_dokja_run
    call Draw16x32

    mov bx, 136
    mov ax, 52
    mov si, super_yjh_jump
    call Draw16x32

    mov bx, 196
    mov ax, 52
    mov si, super_yjh_run
    call Draw16x32

    mov bx, 256
    mov ax, 52
    mov si, super_yjh
    call Draw16x32

    ; --- Row 3 (Y = 96) ---
    mov bx, 16
    mov ax, 96
    mov si, yjh
    call Draw16x16

    mov bx, 76
    mov ax, 96
    mov si, yjh_run
    call Draw16x16

    mov bx, 136
    mov ax, 96
    mov si, yjh_jump
    call Draw16x16

    mov bx, 196
    mov ax, 96
    mov si, dokja_jump
    call Draw16x16

    mov bx, 256
    mov ax, 96
    mov si, dokja_run
    call Draw16x16

    ; --- Row 4 (Y = 140) ---
    mov bx, 16
    mov ax, 140
    mov si, dokja
    call Draw16x16

    mov bx, 76
    mov ax, 140
    mov si, mario_jump
    call Draw16x16

    mov bx, 136
    mov ax, 140
    mov si, mario_run
    call Draw16x16

    mov bx, 196
    mov ax, 140
    mov si, santa_jump
    call Draw16x16

    mov bx, 256
    mov ax, 140
    mov si, santa_run
    call Draw16x16

    ret

; ---------------------------------------------------------------------------
; Include all 20 untracked (U) sprite asset files
; ---------------------------------------------------------------------------
%include "spr_djk.inc"
%include "spr_jmp.inc"
%include "spr_run.inc"
%include "srstajp.inc"
%include "srstarun.inc"
%include "srdjkjmp.inc"
%include "srdjkrun.inc"
%include "yjhsrjp.inc"
%include "yjhsrrun.inc"
%include "yjhspr.inc"

%include "yjhjmp.inc"
%include "yjhrun.inc"
%include "yjhs.inc"
%include "djk_jmp.inc"
%include "djk_run.inc"
%include "djk.inc"
%include "mariojp.inc"
%include "mariorun.inc"
%include "santajp.inc"
%include "santarun.inc"