; ==============================================================
;  menu_g.asm  -  the start screen (graphics mode)
;  An animated road runs towards the horizon behind the title; the options
;  are on buttons with a key badge.  Keys: 1 Highway, 2 Parking, L layout, Esc.
; ==============================================================

K_1           equ 6
K_2           equ 7
K_L           equ 9

msg_title_1:        db 'DR. DRIVING', 0
msg_title_2:        db 'LITE', 0
msg_button_highway: db 'HIGHWAY   drive 1000 m', 0
msg_button_parking: db 'PARKING   park the car', 0
msg_button_layout:  db 'LAYOUT    ', 0
msg_button_exit:    db 'EXIT      back to DOS', 0
msg_layout_original: db 'ORIGINAL', 0
msg_layout_simple:   db 'SIMPLE  ', 0
msg_help_1:         db 'UP faster SPACE brake LEFT/RIGHT lane', 0
msg_help_2:         db 'DOWN reverse at 0   ESC leave level', 0
msg_team:           db 'Abdul Wahab Nauman & Muhammad Huzaifa', 0
msg_key_1:          db '1', 0
msg_key_2:          db '2', 0
msg_key_l:          db 'L', 0
msg_key_esc:        db 'ESC', 0
button_y:           dw 0

; ------------------------------------------------------------
; draw_button - one button: dark panel, orange key badge, text
; parameters: [bp+8] = y   [bp+6] = key text   [bp+4] = button text
; ------------------------------------------------------------
draw_button:
              push bp
              mov bp, sp
              push ax
              mov ax, 40                ; panel with an orange frame
              push ax
              push word [bp+8]
              mov ax, 240
              push ax
              mov ax, 15
              push ax
              mov ax, COL_ORANGE
              push ax
              call fill_rect
              mov ax, 41
              push ax
              mov ax, [bp+8]
              inc ax
              push ax
              mov ax, 238
              push ax
              mov ax, 13
              push ax
              mov ax, COL_PANEL
              push ax
              call fill_rect
              mov ax, 41                ; key badge
              push ax
              mov ax, [bp+8]
              inc ax
              push ax
              mov ax, 34
              push ax
              mov ax, 13
              push ax
              mov ax, COL_ORANGE
              push ax
              call fill_rect
              mov ax, 46
              push ax
              mov ax, [bp+8]
              add ax, 4
              push ax
              mov ax, COL_BLACK
              push ax
              push word [bp+6]
              call print_text
              mov ax, 84
              push ax
              mov ax, [bp+8]
              add ax, 4
              push ax
              mov ax, COL_WHITE
              push ax
              push word [bp+4]
              call print_text
              pop ax
              pop bp
              ret 6

; ------------------------------------------------------------
; draw_menu - build the menu picture in the back buffer
; ------------------------------------------------------------
draw_menu:
              push ax
              push bx
              mov byte [road_style], 0
              mov byte [player_lane], 1
              mov ax, [tick_count]      ; the road moves: scroll follows the clock
              shr ax, 1
              mov [scroll], al
              call draw_sky
              call draw_road
              mov ax, 28                ; the title: big letters with a shadow
              push ax
              mov ax, 8
              push ax
              mov ax, COL_ORANGE
              push ax
              mov ax, msg_title_1
              push ax
              mov ax, 3
              push ax
              call print_text_big
              mov ax, 112
              push ax
              mov ax, 36
              push ax
              mov ax, COL_YELLOW
              push ax
              mov ax, msg_title_2
              push ax
              mov ax, 3
              push ax
              call print_text_big
              mov ax, 84
              push ax
              mov ax, msg_key_1
              push ax
              mov ax, msg_button_highway
              push ax
              call draw_button
              mov ax, 102
              push ax
              mov ax, msg_key_2
              push ax
              mov ax, msg_button_parking
              push ax
              call draw_button
              mov ax, 120
              push ax
              mov ax, msg_key_l
              push ax
              mov ax, msg_button_layout
              push ax
              call draw_button
              mov bx, msg_layout_original
              cmp byte [layout], 0
              jne menu_layout_text_chosen
              mov bx, msg_layout_simple
menu_layout_text_chosen:
              mov ax, 156
              push ax
              mov ax, 124
              push ax
              mov ax, COL_YELLOW
              push ax
              push bx
              call print_text
              mov ax, 138
              push ax
              mov ax, msg_key_esc
              push ax
              mov ax, msg_button_exit
              push ax
              call draw_button
              xor ax, ax                ; dark band behind the help text
              push ax
              mov ax, 154
              push ax
              mov ax, SCREEN_WIDTH
              push ax
              mov ax, 28
              push ax
              mov ax, COL_PANEL
              push ax
              call fill_rect
              mov ax, 158
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_help_1
              push ax
              call print_text_centred
              mov ax, 168
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_help_2
              push ax
              call print_text_centred
              xor ax, ax                ; orange bar at the bottom with the names
              push ax
              mov ax, 182
              push ax
              mov ax, SCREEN_WIDTH
              push ax
              mov ax, 18
              push ax
              mov ax, COL_ORANGE
              push ax
              call fill_rect
              mov ax, 187
              push ax
              mov ax, COL_BLACK
              push ax
              mov ax, msg_team
              push ax
              call print_text_centred
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; showmenu - show the menu and wait for a choice
; returns ax = 1 (Highway), 2 (Parking) or 0 (leave the program)
; The picture is redrawn every tick because the road moves.
; ------------------------------------------------------------
showmenu:     push bx
              call clearkeys
menu_redraw:
              call waitframe            ; one picture per timer tick
              call draw_menu
              call present_screen
              cmp byte [key_was_pressed+K_1], 0
              jne menu_choose_highway
              cmp byte [key_was_pressed+K_2], 0
              jne menu_choose_parking
              cmp byte [key_was_pressed+K_ESC], 0
              jne menu_choose_exit
              cmp byte [key_was_pressed+K_L], 0
              je menu_redraw
              mov byte [key_was_pressed+K_L], 0
              xor byte [layout], 1      ; toggle simple <-> original
              jmp menu_redraw
menu_choose_highway:
              mov ax, 1
              jmp menu_done
menu_choose_parking:
              mov ax, 2
              jmp menu_done
menu_choose_exit:
              xor ax, ax
menu_done:    call clearkeys
              pop bx
              ret


; ; ===============================
; ;  menu.asm  -  the start screen
; ;  Press
; ;      1 for the Highway level
; ;      2 for the Parking level
; ;      Esc to quit
; ; ===============================
; ; ---- data ----
; K_1                  equ 6
; K_2                  equ 7
; K_L                  equ 9
; msg_title:           db 'DR. DRIVING LITE', 0
; msg_option_highway:  db '1  -  Highway   (drive 1000 m)', 0
; msg_option_parking:  db '2  -  Parking   (Level 2)', 0
; msg_option_exit:     db 'Esc  -  Exit', 0
; msg_help_controls:   db 'UP accelerate   SPACE brake   LEFT / RIGHT change lane', 0
; msg_help_reverse:    db 'DOWN reverse (only at 0 km/h)   ESC back to the menu', 0
; msg_team:            db 'Abdul Wahab Nauman 25L-0616  &  Muhammad Huzaifa 25L-0700', 0
; msg_option_layout:   db 'L  -  Layout: ', 0
; msg_layout_original: db 'ORIGINAL', 0
; msg_layout_simple:   db 'SIMPLE  ', 0

; ; -----------------------------------------------------
; ; drawmenu - build the menu picture in the back buffer
; ; ----------------------------------------------------- 
; drawmenu:     
;     push ax
;     mov ax, 0x0020
;     push ax
;     call clrbuf
;     mov ax, 0
;     push ax
;     mov ax, 0
;     push ax
;     mov ax, 80
;     push ax
;     mov ax, 3
;     push ax
;     mov ax, ORANGE
;     push ax
;     call fillrect             ; orange band at the top
;     mov ax, 0
;     push ax
;     mov ax, 22
;     push ax
;     mov ax, 80
;     push ax
;     mov ax, 3
;     push ax
;     mov ax, ORANGE
;     push ax
;     call fillrect             ; orange band at the bottom
;     mov ax, 32
;     push ax
;     mov ax, 1
;     push ax
;     mov ax, 0x6F            ; white on orange
;     push ax
;     mov ax, msg_title
;     push ax
;     call printstr
;     mov ax, 25
;     push ax
;     mov ax, 9
;     push ax
;     mov ax, 0x0F
;     push ax
;     mov ax, msg_option_highway
;     push ax
;     call printstr
;     mov ax, 25
;     push ax
;     mov ax, 11
;     push ax
;     mov ax, 0x0F
;     push ax
;     mov ax, msg_option_parking
;     push ax
;     call printstr

;     mov ax, 25
;     push ax
;     mov ax, 13
;     push ax
;     mov ax, 0x0F
;     push ax
;     mov ax, msg_option_layout
;     push ax
;     call printstr
;     mov ax, msg_layout_original
;     cmp byte [layout], 0
;     jne menu_layout_text_chosen
;     mov ax, msg_layout_simple
; menu_layout_text_chosen:       
;     mov bx, ax
;     mov ax, 39
;     push ax
;     mov ax, 13
;     push ax
;     mov ax, 0x0E
;     push ax
;     push bx
;     call printstr
;     mov ax, 25
;     push ax
;     mov ax, 15
;     push ax
;     mov ax, 0x0F
;     push ax
;     mov ax, msg_option_exit
;     push ax
;     call printstr
;     mov ax, 12
;     push ax
;     mov ax, 18
;     push ax
;     mov ax, 0x07
;     push ax
;     mov ax, msg_help_controls
;     push ax
;     call printstr
;     mov ax, 14
;     push ax
;     mov ax, 19
;     push ax
;     mov ax, 0x07
;     push ax
;     mov ax, msg_help_reverse
;     push ax
;     call printstr
;     mov ax, 11
;     push ax
;     mov ax, 23
;     push ax
;     mov ax, 0x6F
;     push ax
;     mov ax, msg_team
;     push ax
;     call printstr
;     pop ax
;     ret
; ; -----------------------------------------------
; ; showmenu - show the menu and wait for a choice
; ; returns ax
; ;         1 (Highway)
; ;         2 (Parking)
; ;         0 (leave the program)
; ; -----------------------------------------------
; showmenu:     
;     push bx
;     call clearkeys
; menu_redraw:     
;     call drawmenu
;     call present
; menu_wait:       
;     call waitframe            ; look at the keys once per tick
;     cmp byte [key_was_pressed+K_1], 0
;     jne menu_choose_highway
;     cmp byte [key_was_pressed+K_2], 0
;     jne menu_choose_parking
;     cmp byte [key_was_pressed+K_ESC], 0
;     jne menu_choose_exit
;     cmp byte [key_was_pressed+K_L], 0
;     je menu_no_layout_key
;     mov byte [key_was_pressed+K_L], 0
;     xor byte [layout], 1      ; toggle simple <-> original
;     jmp menu_redraw
; menu_no_layout_key:
;     jmp menu_wait
; menu_choose_highway:       
;     mov ax, 1
;     jmp menu_done
; menu_choose_parking:       
;     mov ax, 2
;     jmp menu_done
; menu_choose_exit:       
;     xor ax, ax
; menu_done:       
;     call clearkeys
;     pop bx
;     ret