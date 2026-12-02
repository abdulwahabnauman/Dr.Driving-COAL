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
