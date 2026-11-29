; ==============================================================
;  dial.asm - dial sprite with needle, fuel gauge and turn indicators (Bonus 1)
; ==============================================================

; ---- data of this module ----
needle:
        db -2, 0, -4, 0, -6, 0
        db -2, 0, -4, -1, -6, -1
        db -1, -1, -3, -1, -4, -2
        db -1, -1, -2, -2, -2, -3
        db 0, -1, 0, -2, 0, -3
        db 1, -1, 2, -2, 2, -3
        db 1, -1, 3, -1, 4, -2
        db 2, 0, 4, -1, 6, -1
        db 2, 0, 4, 0, 6, 0
dial:   db 17, 5
        db '....GGGGGGGGG....'
        db '..GG#########GG..'
        db '.G#############G.'
        db 'G###############G'
        db 'GGG###########GGG'

; drawdial(x, y, needle position 0..8): dial sprite + 3 red needle cells
drawdial:     push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push si
              push word [bp+8]
              push word [bp+6]
              mov ax, dial
              push ax
              call drawsprite
              mov ax, [bp+4]
              mov bl, 6
              mul bl
              add ax, needle
              mov si, ax                ; si -> 3 (dx,dy) pairs
              mov cx, 3
              cld
needle_cell_loop:          lodsb
              cbw
              add ax, [bp+8]
              add ax, 8                 ; pivot column
              mov bx, ax
              lodsb
              cbw
              add ax, [bp+6]
              add ax, 3                 ; pivot row
              push bx
              push ax
              mov ax, 0xC020          ; red needle cell
              push ax
              call putcell
              loop needle_cell_loop
              mov ax, [bp+8]
              add ax, 8
              push ax
              mov ax, [bp+6]
              add ax, 3
              push ax
              mov ax, 0xF020          ; white pivot
              push ax
              call putcell
              pop si
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6
; drawfuelgauge - dial E..F, the fuel icon turns red when fuel is low
drawfuelgauge: push ax
              push bx
              push cx
              push dx
              mov ax, [fuel]
              xor dx, dx
              mov bx, 1505
              div bx
              cmp ax, 8
              jbe fuel_needle_ok
              mov ax, 8
fuel_needle_ok:         mov cx, ax
              mov ax, 45
              push ax
              mov ax, 20
              push ax
              push cx
              call drawdial
              mov ax, 48
              push ax
              mov ax, 24
              push ax
              mov ax, 0x07
              push ax
              mov ax, msg_E
              push ax
              call printstr
              mov ax, 58
              push ax
              mov ax, 24
              push ax
              mov ax, 0x07
              push ax
              mov ax, msg_F
              push ax
              call printstr
              mov bx, 0x0ADB            ; green fuel icon
              cmp word [fuel], 3000
              jae fuel_icon_colour_chosen
              mov bx, 0x0CDB            ; red: fuel is low
fuel_icon_colour_chosen:
              mov ax, 53
              push ax
              mov ax, 24
              push ax
              push bx
              call putcell
              pop dx
              pop cx
              pop bx
              pop ax
              ret
; drawindicators - green turn arrows (lit after a lane change), red hazard
drawindicators: push ax
              push bx
              mov bx, 0x021B
              cmp byte [indicator_timer], 0
              je left_indicator_chosen
              cmp byte [indicator_direction], 1
              jne left_indicator_chosen
              mov bx, 0x0A1B            ; left arrow lit
left_indicator_chosen:
              mov ax, 33
              push ax
              mov ax, 21
              push ax
              push bx
              call putcell
              mov bx, 0x021A
              cmp byte [indicator_timer], 0
              je right_indicator_chosen
              cmp byte [indicator_direction], 2
              jne right_indicator_chosen
              mov bx, 0x0A1A            ;   right arrow lit
right_indicator_chosen:
              mov ax, 43
              push ax
              mov ax, 21
              push ax
              push bx
              call putcell
              mov ax, 38
              push ax
              mov ax, 21
              push ax
              mov ax, 0x041E          ; hazard triangle, switched off
              push ax
              call putcell
              pop bx
              pop ax
              ret
