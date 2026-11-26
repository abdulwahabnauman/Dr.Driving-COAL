; ===============================
;  menu.asm  -  the start screen
;  Press
;      1 for the Highway level
;      2 for the Parking level
;      Esc to quit
; ===============================
; ---- data ----
K_1                  equ 6
K_2                  equ 7
K_L                  equ 9
msg_title:           db 'DR. DRIVING LITE', 0
msg_option_highway:  db '1  -  Highway   (drive 1000 m)', 0
msg_option_parking:  db '2  -  Parking   (Level 2)', 0
msg_option_exit:     db 'Esc  -  Exit', 0
msg_help_controls:   db 'UP accelerate   SPACE brake   LEFT / RIGHT change lane', 0
msg_help_reverse:    db 'DOWN reverse (only at 0 km/h)   ESC back to the menu', 0
msg_team:            db 'Abdul Wahab Nauman 25L-0616  &  Muhammad Huzaifa 25L-0700', 0
msg_option_layout:   db 'L  -  Layout: ', 0
msg_layout_original: db 'ORIGINAL', 0
msg_layout_simple:   db 'SIMPLE  ', 0

; -----------------------------------------------------
; drawmenu - build the menu picture in the back buffer
; ----------------------------------------------------- 
drawmenu:     
    push ax
    mov ax, 0x0020
    push ax
    call clrbuf
    mov ax, 0
    push ax
    mov ax, 0
    push ax
    mov ax, 80
    push ax
    mov ax, 3
    push ax
    mov ax, ORANGE
    push ax
    call fillrect             ; orange band at the top
    mov ax, 0
    push ax
    mov ax, 22
    push ax
    mov ax, 80
    push ax
    mov ax, 3
    push ax
    mov ax, ORANGE
    push ax
    call fillrect             ; orange band at the bottom
    mov ax, 32
    push ax
    mov ax, 1
    push ax
    mov ax, 0x6F            ; white on orange
    push ax
    mov ax, msg_title
    push ax
    call printstr
    mov ax, 25
    push ax
    mov ax, 9
    push ax
    mov ax, 0x0F
    push ax
    mov ax, msg_option_highway
    push ax
    call printstr
    mov ax, 25
    push ax
    mov ax, 11
    push ax
    mov ax, 0x0F
    push ax
    mov ax, msg_option_parking
    push ax
    call printstr

    mov ax, 25
    push ax
    mov ax, 13
    push ax
    mov ax, 0x0F
    push ax
    mov ax, msg_option_layout
    push ax
    call printstr
    mov ax, msg_layout_original
    cmp byte [layout], 0
    jne menu_layout_text_chosen
    mov ax, msg_layout_simple
menu_layout_text_chosen:       
    mov bx, ax
    mov ax, 39
    push ax
    mov ax, 13
    push ax
    mov ax, 0x0E
    push ax
    push bx
    call printstr
    mov ax, 25
    push ax
    mov ax, 15
    push ax
    mov ax, 0x0F
    push ax
    mov ax, msg_option_exit
    push ax
    call printstr
    mov ax, 12
    push ax
    mov ax, 18
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_help_controls
    push ax
    call printstr
    mov ax, 14
    push ax
    mov ax, 19
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_help_reverse
    push ax
    call printstr
    mov ax, 11
    push ax
    mov ax, 23
    push ax
    mov ax, 0x6F
    push ax
    mov ax, msg_team
    push ax
    call printstr
    pop ax
    ret

; -----------------------------------------------
; showmenu - show the menu and wait for a choice
; returns ax
;         1 (Highway)
;         2 (Parking)
;         0 (leave the program)
; -----------------------------------------------
showmenu:     
    push bx
    call clearkeys
menu_redraw:     
    call drawmenu
    call present
menu_wait:       
    call waitframe            ; look at the keys once per tick
    cmp byte [key_was_pressed+K_1], 0
    jne menu_choose_highway
    cmp byte [key_was_pressed+K_2], 0
    jne menu_choose_parking
    cmp byte [key_was_pressed+K_ESC], 0
    jne menu_choose_exit
    cmp byte [key_was_pressed+K_L], 0
    je menu_no_layout_key
    mov byte [key_was_pressed+K_L], 0
    xor byte [layout], 1      ; toggle simple <-> original
    jmp menu_redraw
menu_no_layout_key:
    jmp menu_wait
menu_choose_highway:       
    mov ax, 1
    jmp menu_done
menu_choose_parking:       
    mov ax, 2
    jmp menu_done
menu_choose_exit:       
    xor ax, ax
menu_done:       
    call clearkeys
    pop bx
    ret