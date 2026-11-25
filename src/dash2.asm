; ==============================================================
;  dash2.asm - the original dashboard: speedometer, lane panel, gear box (Bonus 1)
; ==============================================================

; ---- data of this module ----
msg_zero:        db '0', 0
msg_200:         db '200', 0

; drawspeedo - dial 0..200 km/h with the digital speed below the needle
drawspeedo:   push ax
              push bx
              push cx
              mov ax, [speed]
              mov bl, 25
              div bl                    ; needle position = speed / 25
              xor ah, ah
              cmp ax, 8
              jbe speed_needle_ok
              mov ax, 8
speed_needle_ok:         mov cx, ax
              mov ax, 13
              push ax
              mov ax, 20
              push ax
              push cx
              call drawdial
              mov ax, 19
              push ax
              mov ax, 24
              push ax
              mov ax, 0x0E
              push ax
              push word [speed]
              mov ax, 3
              push ax
              call printnum
              mov ax, 16
              push ax
              mov ax, 24
              push ax
              mov ax, 0x07
              push ax
              mov ax, msg_zero
              push ax
              call printstr
              mov ax, 24
              push ax
              mov ax, 24
              push ax
              mov ax, 0x07
              push ax
              mov ax, msg_200
              push ax
              call printstr
              pop cx
              pop bx
              pop ax
              ret
; drawlanepanel - orange panel, one arrow per lane, current lane bright
drawlanepanel: push ax
              push bx
              mov ax, 68
              push ax
              mov ax, 0
              push ax
              mov ax, 11
              push ax
              mov ax, 3
              push ax
              mov ax, ORANGE
              push ax
              call fillrect
              xor bx, bx
lane_panel_loop:          mov ax, bx
              mov cx, ax
              shl ax, 1
              add ax, cx
              add ax, 70                ; x = 70 + 3*lane
              push ax
              mov ax, 1
              push ax
              mov ax, 0x6818            ; dark arrow
              cmp bl, [player_lane]
              jne lane_arrow_colour_chosen
              mov ax, 0x6F18            ; bright arrow = our lane
lane_arrow_colour_chosen:          push ax
              call putcell
              inc bx
              cmp bx, 3
              jne lane_panel_loop
              pop bx
              pop ax
              ret
