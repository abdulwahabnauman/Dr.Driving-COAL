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

; ------------------------------------------------------------
; draw_arrow_left / draw_arrow_right - small triangles (turn indicators)
; parameters: [bp+8] = x of the tip/base   [bp+6] = y of the middle   [bp+4] = colour
; The triangle is 7 rows up and 7 rows down from y; row r is (7 - |r|) * 2 wide.
; ------------------------------------------------------------
arrow_row:    dw 0
draw_arrow_left:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              mov word [arrow_row], -7
arrow_left_loop:
              mov ax, [arrow_row]
              cmp ax, 0
              jge arrow_left_abs
              neg ax
arrow_left_abs:
              mov bx, 7
              sub bx, ax                ; 7 - |r|
              mov cx, bx
              shl cx, 1
              inc cx                    ; width
              mov ax, [bp+8]
              add ax, 14
              sub ax, cx                ; the tip is on the left
              push ax
              mov ax, [bp+6]
              add ax, [arrow_row]
              push ax
              push cx
              push word [bp+4]
              call fill_span
              inc word [arrow_row]
              cmp word [arrow_row], 7
              jle arrow_left_loop
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6

draw_arrow_right:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              mov word [arrow_row], -7
arrow_right_loop:
              mov ax, [arrow_row]
              cmp ax, 0
              jge arrow_right_abs
              neg ax
arrow_right_abs:
              mov bx, 7
              sub bx, ax
              mov cx, bx
              shl cx, 1
              inc cx
              push word [bp+8]          ; the base is on the left, the tip on the right
              mov ax, [bp+6]
              add ax, [arrow_row]
              push ax
              push cx
              push word [bp+4]
              call fill_span
              inc word [arrow_row]
              cmp word [arrow_row], 7
              jle arrow_right_loop
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6

; ------------------------------------------------------------
; draw_indicators - green turn arrows (lit for 20 frames after a lane change)
; and the red hazard triangle (switched off)
; ------------------------------------------------------------
draw_indicators:
              push ax
              push bx
              mov bx, COL_DARK_GRASS    ; dark green = off
              cmp byte [indicator_timer], 0
              je left_indicator_chosen_g
              cmp byte [indicator_direction], 1
              jne left_indicator_chosen_g
              mov bx, COL_GREEN         ; bright green = lit
left_indicator_chosen_g:
              mov ax, 132
              push ax
              mov ax, 178
              push ax
              push bx
              call draw_arrow_left
              mov bx, COL_DARK_GRASS
              cmp byte [indicator_timer], 0
              je right_indicator_chosen_g
              cmp byte [indicator_direction], 2
              jne right_indicator_chosen_g
              mov bx, COL_GREEN
right_indicator_chosen_g:
              mov ax, 174
              push ax
              mov ax, 178
              push ax
              push bx
              call draw_arrow_right
              mov ax, 160               ; hazard triangle: pointing up, dark red
              push ax
              mov ax, 178
              push ax
              mov ax, COL_DARK_RED
              push ax
              call draw_hazard
              pop bx
              pop ax
              ret

; draw_hazard - a triangle pointing up.  parameters: [bp+8]=centre x [bp+6]=middle y [bp+4]=colour
draw_hazard:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              mov word [arrow_row], 0
hazard_loop:
              mov cx, [arrow_row]
              shl cx, 1
              inc cx                    ; width = 2 * row + 1
              mov ax, [arrow_row]
              mov bx, [bp+8]
              sub bx, ax                ; x = centre - row
              push bx
              mov ax, [bp+6]
              sub ax, 5
              add ax, [arrow_row]
              push ax
              push cx
              push word [bp+4]
              call fill_span
              inc word [arrow_row]
              cmp word [arrow_row], 9
              jbe hazard_loop
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6

; ------------------------------------------------------------
; draw_gearbox - box with D (driving) or R (reversing) and a panel of dots
; ------------------------------------------------------------
msg_d_g:        db 'D', 0
msg_r_g:        db 'R', 0
draw_gearbox:
              push ax
              push bx
              push cx
              mov ax, 10                ; frame
              push ax
              mov ax, 176
              push ax
              mov ax, 26
              push ax
              mov ax, 22
              push ax
              mov ax, COL_LIGHT_GREY
              push ax
              call fill_rect
              mov ax, 11
              push ax
              mov ax, 177
              push ax
              mov ax, 24
              push ax
              mov ax, 20
              push ax
              mov ax, COL_BLACK
              push ax
              call fill_rect
              mov bx, msg_d_g           ; green D, or a red R while reversing
              mov cx, COL_GREEN
              cmp byte [reverse], 0
              je gear_letter_chosen_g
              mov bx, msg_r_g
              mov cx, COL_BRIGHT_RED
gear_letter_chosen_g:
              mov ax, 15
              push ax
              mov ax, 180
              push ax
              push cx
              push bx
              mov ax, 2
              push ax
              call print_text_big
              mov cx, 0                 ; 3 x 3 dots next to the box
dots_loop:
              mov ax, cx
              mov bl, 3
              div bl                    ; al = row, ah = column
              mov bl, ah
              xor bh, bh
              mov dl, al
              shl bx, 1
              shl bx, 1
              add bx, 42                ; x = 42 + column * 4
              push bx
              xor dh, dh
              xor ah, ah
              mov al, dl
              shl ax, 1
              shl ax, 1
              add ax, 180               ; y = 180 + row * 4
              push ax
              mov ax, 2
              push ax
              push ax
              mov ax, COL_GREEN
              cmp dl, 1
              jne dots_colour_ready
              mov ax, COL_YELLOW
dots_colour_ready:
              cmp dl, 2
              jne dots_draw
              mov ax, COL_BRIGHT_RED
dots_draw:
              push ax
              call fill_rect
              inc cx
              cmp cx, 9
              jne dots_loop
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; draw_dash_original - the dashboard of the original layout
; ------------------------------------------------------------
draw_dash_original:
              call draw_dash_panel
              call draw_gearbox
              call draw_speedometer
              call draw_indicators
              call draw_fuel_gauge
              ret

; ------------------------------------------------------------
; draw_lane_panel - orange panel at the top right: one arrow per lane, the
; arrow of the lane the car is in is bright
; ------------------------------------------------------------
draw_lane_panel:
              push ax
              push bx
              push cx
              push dx
              push si
              push di
              push bp
              mov ax, 254
              push ax
              mov ax, 3
              push ax
              mov ax, 62
              push ax
              mov ax, 24
              push ax
              mov ax, COL_DARK_ORANGE
              push ax
              call fill_rect
              mov ax, 255
              push ax
              mov ax, 4
              push ax
              mov ax, 60
              push ax
              mov ax, 22
              push ax
              mov ax, COL_ORANGE
              push ax
              call fill_rect
              xor bx, bx                ; bx = lane
lane_panel_loop_g:
              mov cx, COL_DARK_ORANGE   ; dim arrow
              cmp bl, [player_lane]
              jne lane_arrow_colour_chosen_g
              mov cx, COL_WHITE         ; bright arrow = our lane
lane_arrow_colour_chosen_g:
              mov ax, bx
              mov dl, 18
              mul dl
              add ax, 272               ; dx = centre of the arrow = 272 + lane * 18
              mov dx, ax
              mov si, 0                 ; head: 4 spans that get wider (2, 6, 10, 14 pixels)
lane_arrow_head_loop:
              mov ax, si
              shl ax, 1
              shl ax, 1
              add ax, 2                 ; width = 2 + 4 * row
              mov di, ax
              shr ax, 1
              mov bp, dx
              sub bp, ax                ; x = centre - width / 2
              push bp
              mov ax, si
              add ax, 6
              push ax                   ; y = 6 + row
              push di
              push cx
              call fill_span
              inc si
              cmp si, 4
              jne lane_arrow_head_loop
              mov ax, dx                ; stem
              sub ax, 2
              push ax
              mov ax, 10
              push ax
              mov ax, 4
              push ax
              mov ax, 14
              push ax
              push cx
              call fill_rect
              inc bx
              cmp bx, 3
              je lane_panel_done
              jmp lane_panel_loop_g
lane_panel_done:
              pop bp
              pop di
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret
; ------------------------------------------------------------
; draw_wheel - the steering wheel at the right edge.  Bonus 2: while Left
; or Right is held the spokes and the marker on top are drawn turned by
; about 20 degrees (wheel_geometry has the three variants).
; ------------------------------------------------------------
WHEEL_X         equ 284
WHEEL_Y         equ 182
draw_wheel:
              push ax
              push bx
              push cx
              push dx
              push si
              xor bx, bx                ; variant 0 = straight
              cmp byte [key_is_down+K_LEFT], 0
              je wheel_check_right_g
              mov bx, 8                 ; variant 1 = turned left
              jmp wheel_variant_chosen
wheel_check_right_g:
              cmp byte [key_is_down+K_RIGHT], 0
              je wheel_variant_chosen
              mov bx, 16                ; variant 2 = turned right
wheel_variant_chosen:
              mov si, bx
              mov ax, WHEEL_X           ; rim
              push ax
              mov ax, WHEEL_Y
              push ax
              mov ax, circle_wheel_rim
              push ax
              mov ax, COL_GREY
              push ax
              call draw_ring
              mov cx, 3                 ; three spokes
wheel_spoke_loop:
              mov al, [wheel_geometry+si]
              cbw
              add ax, WHEEL_X
              mov dx, ax
              mov al, [wheel_geometry+si+1]
              cbw
              add ax, WHEEL_Y
              mov bx, ax
              mov ax, WHEEL_X
              push ax
              mov ax, WHEEL_Y
              push ax
              push dx
              push bx
              mov ax, COL_LIGHT_GREY
              push ax
              call draw_thick_line
              add si, 2
              loop wheel_spoke_loop
              mov al, [wheel_geometry+si]     ; marker at the top of the rim
              cbw
              add ax, WHEEL_X
              push ax
              mov al, [wheel_geometry+si+1]
              cbw
              add ax, WHEEL_Y
              push ax
              mov ax, 4
              push ax
              mov ax, 3
              push ax
              mov ax, COL_YELLOW
              push ax
              call fill_rect
              mov ax, WHEEL_X           ; hub
              push ax
              mov ax, WHEEL_Y
              push ax
              mov ax, circle_wheel_hub
              push ax
              mov ax, COL_WHITE
              push ax
              call draw_ring
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; spokes (left, right, down) and marker of the wheel: straight, left, right
wheel_geometry:
        db -28, 0, 28, 0, 0, 28, 0, -33
        db -26, 10, 26, -10, 10, 26, -11, -31
        db -26, -10, 26, 10, -10, 26, 11, -31
