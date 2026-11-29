; ==============================================================
;  dash2.asm - the original dashboard: speedometer, lane panel, gear box (Bonus 1)
; ==============================================================
gearbox_top:      db 0xDA, 0xC4, 0xBF, 0
gearbox_middle:      db 0xB3, ' ', 0xB3, 0
gearbox_bottom:      db 0xC0, 0xC4, 0xD9, 0
dots_row:      db 0xF9, ' ', 0xF9, ' ', 0xF9, 0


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
; drawgearbox - box with D (driving) or R (reversing) and a dot panel
drawgearbox:  push ax
              push bx
              mov ax, 1
              push ax
              mov ax, 21
              push ax
              mov ax, 0x07
              push ax
              mov ax, gearbox_top
              push ax
              call printstr
              mov ax, 1
              push ax
              mov ax, 22
              push ax
              mov ax, 0x07
              push ax
              mov ax, gearbox_middle
              push ax
              call printstr
              mov ax, 1
              push ax
              mov ax, 23
              push ax
              mov ax, 0x07
              push ax
              mov ax, gearbox_bottom
              push ax
              call printstr
              mov bx, 0x0A44            ; green D
              cmp byte [reverse], 0
              je gear_letter_chosen
              mov bx, 0x0C52            ; red R
gear_letter_chosen:
              mov ax, 2
              push ax
              mov ax, 22
              push ax
              push bx
              call putcell
              mov ax, 5
              push ax
              mov ax, 21
              push ax
              mov ax, 0x0A
              push ax
              mov ax, dots_row
              push ax
              call printstr
              mov ax, 5
              push ax
              mov ax, 22
              push ax
              mov ax, 0x0E
              push ax
              mov ax, dots_row
              push ax
              call printstr
              mov ax, 5
              push ax
              mov ax, 23
              push ax
              mov ax, 0x0C
              push ax
              mov ax, dots_row
              push ax
              call printstr
              pop bx
              pop ax
              ret
			  ; drawdash2 - the five row dashboard of the original layout
drawdash2:
              mov ax, 0
              push ax
              mov ax, 20
              push ax
              mov ax, 80
              push ax
              mov ax, 5
              push ax
              mov ax, BLACK
              push ax
              call fillrect
              call drawspeedo
              call drawfuelgauge
              call drawindicators
              call drawgearbox
              ret

