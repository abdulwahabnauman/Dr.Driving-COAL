; ==============================================================
;  hud_g.asm  -  heads-up display: time bar, distance, score, banner,
;  crash message
; ==============================================================

msg_time_g:       db 'TIME', 0
msg_dist_g:       db 'DIST ', 0
msg_of_max_g:     db 'm', 0
msg_score_g:      db 'SCORE ', 0
msg_crash_g:      db 'CRASH!  -50', 0

; ------------------------------------------------------------
; print_number_shadow - a number with a black shadow
; parameters: [bp+12]=x [bp+10]=y [bp+8]=colour [bp+6]=number [bp+4]=digits
; ------------------------------------------------------------
print_number_shadow:
              push bp
              mov bp, sp
              push ax
              mov ax, [bp+12]
              inc ax
              push ax
              mov ax, [bp+10]
              inc ax
              push ax
              mov ax, COL_BLACK
              push ax
              push word [bp+6]
              push word [bp+4]
              call print_number
              push word [bp+12]
              push word [bp+10]
              push word [bp+8]
              push word [bp+6]
              push word [bp+4]
              call print_number
              pop ax
              pop bp
              ret 10

; ------------------------------------------------------------
; draw_time_bar - vertical bar on the left; the red part is
; time_left * 106 / time_max pixels high and drains downwards
; ------------------------------------------------------------
draw_time_bar:
              push ax
              push bx
              push cx
              push dx
              mov ax, 4
              push ax
              mov ax, 31
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_time_g
              push ax
              call print_text_shadow
              mov ax, 7                 ; frame
              push ax
              mov ax, 43
              push ax
              mov ax, 14
              push ax
              mov ax, 110
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              call fill_rect
              mov ax, 9                 ; black track
              push ax
              mov ax, 45
              push ax
              mov ax, 10
              push ax
              mov ax, 106
              push ax
              mov ax, COL_BLACK
              push ax
              call fill_rect
              mov ax, [time_left]
              mov bx, 106
              mul bx                    ; dx:ax = time_left * 106
              div word [time_max]       ; ax = height of the red part
              mov cx, ax
              mov bx, 151
              sub bx, cx                ; top of the red part
              mov ax, 9
              push ax
              push bx
              mov ax, 10
              push ax
              push cx
              mov ax, COL_BRIGHT_RED
              push ax
              call fill_rect
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; draw_hud_g - distance (highway only), score, time bar and the CRASH message
; ------------------------------------------------------------
draw_hud_g:
              push ax
              cmp byte [level], 1
              jne hud_score_g             ; the parking level has no distance
              mov ax, 4
              push ax
              mov ax, 6
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_dist_g
              push ax
              call print_text_shadow
              mov ax, 44
              push ax
              mov ax, 6
              push ax
              mov ax, COL_WHITE
              push ax
              push word [meters]
              mov ax, 4
              push ax
              call print_number_shadow
              mov ax, 76
              push ax
              mov ax, 6
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_of_max_g
              push ax
              call print_text_shadow
hud_score_g:
              mov ax, 4
              push ax
              mov ax, 19
              push ax
              mov ax, COL_YELLOW
              push ax
              mov ax, msg_score_g
              push ax
              call print_text_shadow
              mov ax, 52
              push ax
              mov ax, 19
              push ax
              mov ax, COL_YELLOW
              push ax
              push word [score]
              mov ax, 5
              push ax
              call print_number_shadow
              call draw_time_bar
              cmp word [crash_timer], 0
              je hud_no_crash_g
              mov ax, 106
              push ax
              mov ax, 96
              push ax
              mov ax, 108
              push ax
              mov ax, 24
              push ax
              mov ax, COL_WHITE
              push ax
              call fill_rect
              mov ax, 108
              push ax
              mov ax, 98
              push ax
              mov ax, 104
              push ax
              mov ax, 20
              push ax
              mov ax, COL_RED
              push ax
              call fill_rect
              mov ax, 105
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_crash_g
              push ax
              call print_text_centred
hud_no_crash_g:
              pop ax
              ret

msg_banner_highway_g: db 'HIGHWAY - LEVEL 1', 0
msg_banner_parking_g: db 'PARKING - LEVEL 2', 0

; ------------------------------------------------------------
; draw_banner_g - black pill with an orange frame and the level name
; ------------------------------------------------------------
draw_banner_g:
              push ax
              push bx
              mov bx, msg_banner_parking_g
              cmp byte [level], 2
              je banner_text_chosen_g
              mov bx, msg_banner_highway_g
banner_text_chosen_g:
              mov ax, 86
              push ax
              mov ax, 2
              push ax
              mov ax, 148
              push ax
              mov ax, 14
              push ax
              mov ax, COL_ORANGE
              push ax
              call fill_rect
              mov ax, 87
              push ax
              mov ax, 3
              push ax
              mov ax, 146
              push ax
              mov ax, 12
              push ax
              mov ax, COL_BLACK
              push ax
              call fill_rect
              mov ax, 5
              push ax
              mov ax, COL_WHITE
              push ax
              push bx
              call print_text_centred
              pop bx
              pop ax
              ret
