; ==============================================================
;  dash_g.asm  -  bonnet and the simple dashboard (digital speed box)
; ==============================================================

BONNET_TOP      equ 148                 ; first screen row of the bonnet
DASH_TOP        equ 170                 ; first screen row of the dashboard panel

msg_kmh_g:      db 'km/h', 0
msg_fuel_g:     db 'FUEL', 0
msg_e_g:        db 'E', 0
msg_f_g:        db 'F', 0

; ------------------------------------------------------------
; draw_bonnet - the orange bonnet: 22 scanlines, the left edge of each one
; comes from bonnet_left, the right edge is its mirror image.  Light orange
; at the top (highlight), orange in the middle, dark orange at the bottom.
; ------------------------------------------------------------
draw_bonnet:
              push ax
              push bx
              push cx
              push dx
              push si
              xor si, si                ; si = bonnet row 0..21
bonnet_row_loop_g:
              mov dl, COL_LIGHT_ORANGE
              cmp si, 3
              jb bonnet_colour_ready
              mov dl, COL_ORANGE
              cmp si, 15
              jb bonnet_colour_ready
              mov dl, COL_DARK_ORANGE
bonnet_colour_ready:
              xor dh, dh
              mov bl, [bonnet_left+si]
              xor bh, bh
              push bx                   ; x = left edge
              mov ax, BONNET_TOP
              add ax, si
              push ax                   ; y
              mov ax, SCREEN_WIDTH
              sub ax, bx
              sub ax, bx
              push ax                   ; width = 320 - 2 * left
              push dx
              call fill_span
              inc si
              cmp si, 22
              jne bonnet_row_loop_g
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; draw_dash_panel - the black dashboard strip at the bottom
; ------------------------------------------------------------
draw_dash_panel:
              push ax
              xor ax, ax
              push ax
              mov ax, DASH_TOP
              push ax
              mov ax, SCREEN_WIDTH
              push ax
              mov ax, SCREEN_HEIGHT - DASH_TOP
              push ax
              mov ax, COL_PANEL
              push ax
              call fill_rect
              xor ax, ax                ; thin light line on top of the panel
              push ax
              mov ax, DASH_TOP
              push ax
              mov ax, SCREEN_WIDTH
              push ax
              mov ax, COL_GREY
              push ax
              call fill_span
              pop ax
              ret

; ------------------------------------------------------------
; draw_dash_simple - simple layout: speed box and fuel bar
; ------------------------------------------------------------
draw_dash_simple:
              push ax
              push bx
              push dx
              call draw_dash_panel
              mov ax, 108               ; speed box frame
              push ax
              mov ax, 174
              push ax
              mov ax, 104
              push ax
              mov ax, 24
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              call fill_rect
              mov ax, 109
              push ax
              mov ax, 175
              push ax
              mov ax, 102
              push ax
              mov ax, 22
              push ax
              mov ax, COL_BLACK
              push ax
              call fill_rect
              mov ax, 114               ; the speed, big yellow digits
              push ax
              mov ax, 178
              push ax
              mov ax, COL_YELLOW
              push ax
              call print_speed_digits
              mov ax, 168
              push ax
              mov ax, 186
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_kmh_g
              push ax
              call print_text
              ; ----- fuel bar
              mov ax, 20
              push ax
              mov ax, 173
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_fuel_g
              push ax
              call print_text
              mov ax, 19
              push ax
              mov ax, 182
              push ax
              mov ax, 74
              push ax
              mov ax, 10
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              call fill_rect            ; frame
              mov ax, 20
              push ax
              mov ax, 183
              push ax
              mov ax, 72
              push ax
              mov ax, 8
              push ax
              mov ax, COL_GREY
              push ax
              call fill_rect            ; empty part
              mov ax, [fuel]
              xor dx, dx
              mov bx, 168
              div bx                    ; ax = filled pixels (0..71)
              mov bx, COL_GREEN
              cmp word [fuel], 3000
              jae fuel_colour_chosen_g
              mov bx, COL_RED           ; fuel is low: the bar turns red
fuel_colour_chosen_g:
              mov dx, ax
              mov ax, 20
              push ax
              mov ax, 183
              push ax
              push dx
              mov ax, 8
              push ax
              push bx
              call fill_rect            ; filled part
              mov ax, 20
              push ax
              mov ax, 193
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_e_g
              push ax
              call print_text
              mov ax, 85
              push ax
              mov ax, 193
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_f_g
              push ax
              call print_text
              pop dx
              pop bx
              pop ax
              ret

speed_text:   db '000', 0

; ------------------------------------------------------------
; print_speed_digits - the speed as 3 enlarged digits
; parameters: [bp+8]=x [bp+6]=y [bp+4]=colour
; (the text buffer speed_text is filled from [speed])
; ------------------------------------------------------------
print_speed_digits:
              push bp
              mov bp, sp
              push ax
              push bx
              push dx
              mov ax, [speed]
              mov bx, 100
              xor dx, dx
              div bx                    ; ax = hundreds
              add al, 0x30
              mov [speed_text], al
              mov ax, dx
              mov bl, 10
              div bl                    ; al = tens, ah = ones
              add al, 0x30
              add ah, 0x30
              mov [speed_text+1], al
              mov [speed_text+2], ah
              push word [bp+8]
              push word [bp+6]
              push word [bp+4]
              mov ax, speed_text
              push ax
              mov ax, 2
              push ax
              call print_text_big
              pop dx
              pop bx
              pop ax
              pop bp
              ret 6

; left edge of every bonnet scanline (the right edge is the mirror image)
bonnet_left:
        db 92, 75, 67, 60, 55, 50, 46, 42, 38, 34, 31, 28, 24, 21, 18, 16, 13, 10, 7, 5, 2, 0