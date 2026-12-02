; ==============================================================
;  gauges_g.asm  -  the original Dr. Driving dashboard (Bonus 1):
;  speedometer and fuel gauge with needles, turn indicators, hazard
;  triangle, gear box, lane panel and the steering wheel.
; ==============================================================

dial_cx:        dw 0
dial_cy:        dw 0
dial_index:     dw 0

; ------------------------------------------------------------
; draw_dial - a round gauge: bezel ring, black face, tick marks, needle, hub
; parameters: [bp+8] = centre x   [bp+6] = centre y   [bp+4] = needle position 0..16
; dial_geometry holds for every position (dx,dy) of the needle tip and of the
; inner and outer end of the tick mark (signed bytes, CBW makes them words).
; ------------------------------------------------------------
draw_dial:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              mov ax, [bp+8]
              mov [dial_cx], ax
              mov ax, [bp+6]
              mov [dial_cy], ax
              mov ax, [bp+4]
              mov [dial_index], ax
              push word [dial_cx]       ; face
              push word [dial_cy]
              mov ax, circle_dial_face
              push ax
              mov ax, COL_BLACK
              push ax
              call draw_ring
              push word [dial_cx]       ; bezel
              push word [dial_cy]
              mov ax, circle_dial_bezel
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              call draw_ring
              xor si, si                ; tick marks at every second position
dial_tick_loop:
              mov ax, si
              mov bx, ax
              shl ax, 1
              add ax, bx
              shl ax, 1                 ; position * 6
              mov bx, ax
              mov al, [dial_geometry+bx+2]    ; inner end dx
              cbw
              add ax, [dial_cx]
              push ax
              mov al, [dial_geometry+bx+3]    ; inner end dy
              cbw
              add ax, [dial_cy]
              push ax
              mov al, [dial_geometry+bx+4]    ; outer end dx
              cbw
              add ax, [dial_cx]
              push ax
              mov al, [dial_geometry+bx+5]    ; outer end dy
              cbw
              add ax, [dial_cy]
              push ax
              mov ax, COL_YELLOW
              push ax
              call draw_line
              add si, 2
              cmp si, 16
              jbe dial_tick_loop
              mov ax, [dial_index]      ; the needle
              mov bx, ax
              shl ax, 1
              add ax, bx
              shl ax, 1
              mov bx, ax
              push word [dial_cx]
              push word [dial_cy]
              mov al, [dial_geometry+bx]
              cbw
              add ax, [dial_cx]
              push ax
              mov al, [dial_geometry+bx+1]
              cbw
              add ax, [dial_cy]
              push ax
              mov ax, COL_BRIGHT_RED
              push ax
              call draw_thick_line
              push word [dial_cx]       ; hub
              push word [dial_cy]
              mov ax, circle_dot
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              call draw_ring
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6

; ------------------------------------------------------------
; draw_speedometer - dial 0 .. 200 km/h with the digital speed below the needle
; ------------------------------------------------------------
draw_speedometer:
              push ax
              push bx
              push dx
              mov ax, [speed]           ; position = speed * 16 / 200 = speed * 2 / 25
              shl ax, 1
              mov bx, 25
              xor dx, dx
              div bx
              cmp ax, 16
              jbe speedo_position_ready
              mov ax, 16
speedo_position_ready:
              mov dx, ax
              mov ax, 84
              push ax
              mov ax, 178
              push ax
              push dx
              call draw_dial
              mov ax, 72                ; digital number
              push ax
              mov ax, 186
              push ax
              mov ax, COL_YELLOW
              push ax
              push word [speed]
              mov ax, 3
              push ax
              call print_number
              pop dx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; draw_fuel_gauge - dial E .. F; the fuel icon turns red when fuel is low
; ------------------------------------------------------------
draw_fuel_gauge:
              push ax
              push bx
              push dx
              mov ax, [fuel]            ; position = fuel * 16 / 12040  ~ fuel / 753
              xor dx, dx
              mov bx, 753
              div bx
              cmp ax, 16
              jbe fuel_position_ready
              mov ax, 16
fuel_position_ready:
              mov dx, ax
              mov ax, 220
              push ax
              mov ax, 178
              push ax
              push dx
              call draw_dial
              mov ax, 192
              push ax
              mov ax, 192
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_e_g
              push ax
              call print_text
              mov ax, 240
              push ax
              mov ax, 192
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              mov ax, msg_f_g
              push ax
              call print_text
              mov bx, COL_GREEN         ; the fuel icon: a small pump
              cmp word [fuel], 3000
              jae fuel_icon_colour_chosen_g
              mov bx, COL_BRIGHT_RED
fuel_icon_colour_chosen_g:
              mov ax, 215
              push ax
              mov ax, 189
              push ax
              mov ax, 8
              push ax
              mov ax, 10
              push ax
              push bx
              call fill_rect
              mov ax, 217
              push ax
              mov ax, 191
              push ax
              mov ax, 4
              push ax
              mov ax, 3
              push ax
              mov ax, COL_BLACK
              push ax
              call fill_rect
              pop dx
              pop bx
              pop ax
              ret

; needle and tick end points of the 17 dial positions (dx,dy) x3
dial_geometry:
        db -13, 13, -15, 15, -18, 18
        db -16, 8, -19, 10, -22, 12
        db -18, 4, -21, 4, -25, 5
        db -18, -2, -21, -2, -25, -2
        db -17, -7, -19, -8, -23, -10
        db -14, -11, -16, -13, -19, -16
        db -10, -15, -12, -17, -14, -21
        db -5, -17, -6, -20, -7, -24
        db 0, -18, 0, -21, 0, -25
        db 5, -17, 6, -20, 7, -24
        db 10, -15, 12, -17, 14, -21
        db 14, -11, 16, -13, 19, -16
        db 17, -7, 19, -8, 23, -10
        db 18, -2, 21, -2, 25, -2
        db 18, 4, 21, 4, 25, 5
        db 16, 8, 19, 10, 22, 12
        db 13, 13, 15, 15, 18, 18