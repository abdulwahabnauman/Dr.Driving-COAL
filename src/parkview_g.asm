; ==============================================================
;  parkview_g.asm  -  the parking lot in graphics mode:
;  hedge, bay with the letter P, parked cars and cones, parking sensor
; ==============================================================

bay_dy_far:     dw 0
bay_dy_near:    dw 0
bay_row:        dw 0

; ------------------------------------------------------------
; draw_parking_background - sky with hills, a hedge along the horizon
; ------------------------------------------------------------
draw_parking_background:
              push ax
              push bx
              push cx
              call draw_sky
              xor ax, ax                ; the hedge
              push ax
              mov ax, HORIZON_Y - 8
              push ax
              mov ax, SCREEN_WIDTH
              push ax
              mov ax, 9
              push ax
              mov ax, COL_HEDGE
              push ax
              call fill_rect
              xor bx, bx                ; round bushes on top of the hedge
hedge_bush_loop:
              push bx
              mov ax, HORIZON_Y - 8
              push ax
              mov ax, circle_cloud_small
              push ax
              mov ax, COL_DARK_GRASS
              push ax
              call draw_ring
              add bx, 13
              cmp bx, 330
              jb hedge_bush_loop
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; depth_of_distance - dy of a distance, even when it is negative
; input: ax = distance (signed, 1/256 m)   output: ax = dy (behind us = MAX_DY)
; ------------------------------------------------------------
depth_of_distance:
              cmp ax, 0
              jge depth_of_distance_ahead
              mov ax, MAX_DY
              ret
depth_of_distance_ahead:
              call get_depth_dy
              cmp ax, 0
              jne depth_of_distance_ok
              mov ax, 1                 ; far away: near the horizon
depth_of_distance_ok:
              ret

; ------------------------------------------------------------
; draw_bay - the green parking bay: one span per scanline between the far
; and the near end of the bay, white border lines and a big letter P
; ------------------------------------------------------------
draw_bay:
              push ax
              push bx
              push cx
              push dx
              push si
              mov ax, BAY_START
              sub ax, [parking_position]
              call depth_of_distance
              mov [bay_dy_far], ax
              mov ax, BAY_END
              sub ax, [parking_position]
              call depth_of_distance
              mov [bay_dy_near], ax
              mov si, [bay_dy_far]
bay_row_loop_g:
              mov al, BAY_LANE
              mov bx, si
              call get_lane_x           ; ax = centre of the bay lane on this scanline
              mov dx, si
              shr dx, 1
              sub ax, dx
              inc ax
              inc ax                    ; left edge = centre - dy / 2 + 2
              mov bx, si
              sub bx, 4                 ; width = dy - 4
              cmp bx, 1
              jge bay_width_ok_g
              mov bx, 1
bay_width_ok_g:
              mov [bay_row], ax
              push ax
              mov ax, HORIZON_Y
              add ax, si
              push ax
              push bx
              mov ax, COL_BAY_GREEN
              push ax
              call fill_span
              mov ax, HORIZON_Y         ; white border lines left and right
              add ax, si
              mov dx, ax
              push word [bay_row]
              push dx
              mov ax, 1
              push ax
              mov ax, COL_WHITE
              push ax
              call fill_span
              mov ax, [bay_row]
              add ax, bx
              dec ax
              push ax
              push dx
              mov ax, 1
              push ax
              mov ax, COL_WHITE
              push ax
              call fill_span
              inc si
              cmp si, [bay_dy_near]
              jbe bay_row_continue
              jmp bay_rows_done
bay_row_continue:
              jmp bay_row_loop_g
bay_rows_done:
              mov ax, [bay_dy_far]      ; the letter P in the middle of the bay
              add ax, [bay_dy_near]
              shr ax, 1
              mov si, ax                ; si = dy of the middle
              mov al, BAY_LANE
              mov bx, si
              call get_lane_x
              mov bx, si
              mov cl, 4
              shr bx, cl
              inc bx                    ; scale = dy / 16 + 1
              mov dx, bx
              shl dx, 1
              shl dx, 1                 ; 4 * scale = half the width of the letter
              sub ax, dx
              push ax                   ; x
              mov ax, HORIZON_Y
              add ax, si
              sub ax, dx
              push ax                   ; y
              mov ax, COL_WHITE
              push ax
              mov ax, 'P'
              push ax
              push bx
              call draw_char_big
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; draw_parking_objects - parked cars and cones, farthest first
; ------------------------------------------------------------
park_done_mask:   db 0
park_best:        dw 0
park_best_index:  dw 0
draw_parking_objects:
              push ax
              push bx
              push cx
              push dx
              push di
              mov byte [park_done_mask], 0
              mov cx, PARKING_OBJECT_COUNT
park_pass:
              mov word [park_best], 0x8000
              mov word [park_best_index], -1
              xor bx, bx
park_search:
              push cx
              mov al, 1
              mov cl, bl
              shl al, cl
              pop cx
              test al, [park_done_mask]
              jnz park_search_next
              mov di, bx
              shl di, 1
              mov ax, [object_position+di]
              sub ax, [parking_position] ; distance ahead of the car
              cmp ax, [park_best]
              jle park_search_next
              mov [park_best], ax
              mov [park_best_index], bx
park_search_next:
              inc bx
              cmp bx, PARKING_OBJECT_COUNT
              jne park_search
              mov bx, [park_best_index]
              cmp bx, -1
              je park_finished
              push cx
              mov al, 1
              mov cl, bl
              shl al, cl
              or [park_done_mask], al
              pop cx
              mov ax, [park_best]
              cmp ax, 0
              jl park_next_pass         ; behind the car
              call get_depth_dy
              cmp ax, 0
              je park_next_pass         ; too far away
              mov dx, ax                ; dx = dy
              xor ah, ah
              mov al, [object_lane+bx]
              push ax                   ; lane
              push dx                   ; dy
              mov al, [object_type+bx]
              cmp al, 2
              je park_object_is_cone
              mov al, [object_type+bx]
              xor ah, ah
              mov di, ax
              mov al, [object_colour_table+di]
              xor ah, ah
              push ax                   ; colour of the car
              call draw_car_g
              jmp park_next_pass
park_object_is_cone:
              call draw_cone_g
park_next_pass:
              dec cx
              jz park_finished
              jmp park_pass
park_finished:
              pop di
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; draw_sensor_g - "SENSOR 5.7 m" and an 8 step bar: 3 green, 3 yellow, 2 red;
; the nearer the object ahead, the more steps are lit
; ------------------------------------------------------------
msg_sensor_g:   db 'SENSOR ', 0
msg_metre_g:    db ' m', 0
msg_none_g:     db '--.-', 0
sensor_lit:     dw 0
draw_sensor_g:
              push ax
              push bx
              push cx
              push dx
              push si
              mov word [sensor_lit], 0
              mov ax, 100
              push ax
              mov ax, 120
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_sensor_g
              push ax
              call print_text_shadow
              mov ax, [sensor_distance]
              cmp ax, 0xFFFF
              jne sensor_has_object_g
              mov ax, 156
              push ax
              mov ax, 120
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_none_g
              push ax
              call print_text_shadow
              jmp sensor_show_unit_g
sensor_has_object_g:
              mov bx, 10
              mul bx                    ; dx:ax = distance * 10
              mov al, ah
              mov ah, dl                ; ax = tenths of a metre
              cmp ax, 999
              jbe sensor_tenths_ok_g
              mov ax, 999
sensor_tenths_ok_g:
              xor dx, dx
              mov bx, 10
              div bx                    ; ax = whole metres, dx = tenth
              mov cx, dx
              mov bx, 8
              sub bx, ax                ; lit steps = 8 - metres (1..8)
              jg sensor_lit_min_ok_g
              mov bx, 1
sensor_lit_min_ok_g:
              cmp bx, 8
              jle sensor_lit_max_ok_g
              mov bx, 8
sensor_lit_max_ok_g:
              mov [sensor_lit], bx
              mov bx, ax
              mov ax, 156
              push ax
              mov ax, 120
              push ax
              mov ax, COL_WHITE
              push ax
              push bx
              mov ax, 2
              push ax
              call print_number_shadow
              mov ax, 172
              push ax
              mov ax, 120
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, '.'
              push ax
              call draw_char_shadow
              mov ax, 180
              push ax
              mov ax, 120
              push ax
              mov ax, COL_WHITE
              push ax
              push cx
              mov ax, 1
              push ax
              call print_number_shadow
sensor_show_unit_g:
              mov ax, 188
              push ax
              mov ax, 120
              push ax
              mov ax, COL_WHITE
              push ax
              mov ax, msg_metre_g
              push ax
              call print_text_shadow
              xor si, si                ; the 8 bar steps
sensor_bar_loop_g:
              mov ax, COL_GREEN
              cmp si, 3
              jb sensor_step_colour_chosen_g
              mov ax, COL_YELLOW
              cmp si, 6
              jb sensor_step_colour_chosen_g
              mov ax, COL_BRIGHT_RED
sensor_step_colour_chosen_g:
              cmp si, [sensor_lit]
              jb sensor_step_lit_chosen_g
              mov ax, COL_PANEL         ; step not lit
sensor_step_lit_chosen_g:
              mov dx, ax
              mov ax, si
              mov cl, 4
              shl ax, cl
              add ax, 98                ; x = 98 + step * 16
              push ax
              mov ax, 132
              push ax
              mov ax, 14
              push ax
              mov ax, 9
              push ax
              push dx
              call fill_rect
              inc si
              cmp si, 8
              jne sensor_bar_loop_g
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; draw_char_shadow - one character with a black shadow
; parameters: [bp+10]=x [bp+8]=y [bp+6]=colour [bp+4]=character
draw_char_shadow:
              push bp
              mov bp, sp
              push ax
              mov ax, [bp+10]
              inc ax
              push ax
              mov ax, [bp+8]
              inc ax
              push ax
              mov ax, COL_BLACK
              push ax
              push word [bp+4]
              call draw_char
              push word [bp+10]
              push word [bp+8]
              push word [bp+6]
              push word [bp+4]
              call draw_char
              pop ax
              pop bp
              ret 8
