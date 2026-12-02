; ==============================================================
;  cars_g.asm  -  cars and cones in graphics mode
;  Everything about a car is a fraction of dy, so one routine draws
;  a car of any distance.
; ==============================================================

car_cx:       dw 0                      ; centre column of the car
car_bottom:   dw 0                      ; screen row of its bottom
car_w:        dw 0                      ; width
car_h:        dw 0                      ; height
car_body_h:   dw 0                      ; height of the lower body
car_cabin_h:  dw 0                      ; height of the cabin on top
car_colour_now: dw 0
car_dy:       dw 0

; ------------------------------------------------------------
; draw_car_g - a car seen from behind
; parameters: [bp+8] = lane   [bp+6] = dy   [bp+4] = colour number
; ------------------------------------------------------------
draw_car_g:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              mov ax, [bp+6]
              mov [car_dy], ax
              mov ax, [bp+4]
              mov [car_colour_now], ax
              mov al, [bp+8]
              mov bx, [bp+6]
              call get_lane_x
              mov [car_cx], ax
              mov ax, HORIZON_Y
              add ax, [bp+6]
              mov [car_bottom], ax
              mov ax, [bp+6]            ; width  = dy * 5 / 8
              mov bl, 5
              mov cl, 3
              call scale_dy
              inc ax
              mov [car_w], ax
              mov ax, [bp+6]            ; height = dy * 9 / 16
              mov bl, 9
              mov cl, 4
              call scale_dy
              inc ax
              mov [car_h], ax
              mov ax, [car_h]           ; lower body = 5/8 of the height
              mov bl, 5
              mov cl, 3
              call scale_dy
              mov [car_body_h], ax
              mov ax, [car_h]
              sub ax, [car_body_h]
              mov [car_cabin_h], ax     ; the rest is the cabin
              ; ----- shadow on the road
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              dec bx
              push bx                   ; x
              mov ax, [car_bottom]
              dec ax
              push ax                   ; y
              mov ax, [car_w]
              add ax, 3
              push ax                   ; width
              mov ax, [car_dy]
              mov cl, 4
              shr ax, cl
              inc ax
              push ax                   ; height
              mov ax, COL_SHADOW
              push ax
              call fill_rect
              ; ----- wheels
              mov ax, [car_h]
              mov cl, 2
              shr ax, cl
              inc ax
              mov dx, ax                ; dx = wheel height
              mov ax, [car_w]
              mov cl, 3
              shr ax, cl
              inc ax
              mov cx, ax                ; cx = wheel width
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              push bx
              mov ax, [car_bottom]
              sub ax, dx
              push ax
              push cx
              push dx
              mov ax, COL_BLACK
              push ax
              call fill_rect            ; left wheel
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              add bx, ax
              sub bx, cx
              push bx
              mov ax, [car_bottom]
              sub ax, dx
              push ax
              push cx
              push dx
              mov ax, COL_BLACK
              push ax
              call fill_rect            ; right wheel
              ; ----- lower body
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              push bx
              mov ax, [car_bottom]
              sub ax, [car_body_h]
              push ax
              push word [car_w]
              push word [car_body_h]
              push word [car_colour_now]
              call fill_rect
              ; ----- cabin (narrower) with the rear window
              mov ax, [car_w]
              mov bl, 3
              mov cl, 2
              call scale_dy             ; 3/4 of the width
              mov [tmp_cabin_w], ax
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              mov [tmp_cabin_x], bx
              mov ax, [car_bottom]
              sub ax, [car_body_h]
              sub ax, [car_cabin_h]
              mov [tmp_cabin_y], ax
              push word [tmp_cabin_x]
              push ax
              push word [tmp_cabin_w]
              push word [car_cabin_h]
              push word [car_colour_now]
              call fill_rect
              cmp word [car_cabin_h], 3
              jb car_no_window
              mov ax, [tmp_cabin_x]
              inc ax
              push ax
              mov ax, [tmp_cabin_y]
              inc ax
              push ax
              mov ax, [tmp_cabin_w]
              sub ax, 2
              push ax
              mov ax, [car_cabin_h]
              sub ax, 2
              push ax
              mov ax, COL_DARK_BLUE
              push ax
              call fill_rect            ; rear window
car_no_window:
              ; ----- bumper
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              push bx
              mov ax, [car_bottom]
              sub ax, dx
              push ax
              push word [car_w]
              mov ax, [car_dy]
              mov cl, 5
              shr ax, cl
              inc ax
              push ax
              mov ax, COL_GREY
              push ax
              call fill_rect
              ; ----- tail lights and number plate
              mov ax, [car_h]
              mov cl, 3
              shr ax, cl
              inc ax
              mov dx, ax                ; dx = light size
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              inc bx
              push bx
              mov ax, [car_bottom]
              sub ax, [car_body_h]
              inc ax
              push ax
              push dx
              push dx
              mov ax, COL_BRIGHT_RED
              push ax
              call fill_rect            ; left light
              mov ax, [car_w]
              shr ax, 1
              mov bx, [car_cx]
              add bx, ax
              sub bx, dx
              push bx
              mov ax, [car_bottom]
              sub ax, [car_body_h]
              inc ax
              push ax
              push dx
              push dx
              mov ax, COL_BRIGHT_RED
              push ax
              call fill_rect            ; right light
              mov ax, [car_w]
              mov cl, 2
              shr ax, cl
              mov cx, ax                ; plate width = width / 4
              shr ax, 1
              mov bx, [car_cx]
              sub bx, ax
              push bx
              mov ax, [car_bottom]
              sub ax, [car_body_h]
              inc ax
              inc ax
              push ax
              push cx
              mov ax, dx
              shr ax, 1
              inc ax
              push ax
              mov ax, COL_WHITE
              push ax
              call fill_rect            ; number plate
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6
tmp_cabin_w:  dw 0
tmp_cabin_x:  dw 0
tmp_cabin_y:  dw 0

; ------------------------------------------------------------
; draw_cone_g - a traffic cone made of horizontal spans (a triangle)
; parameters: [bp+6] = lane   [bp+4] = dy
; ------------------------------------------------------------
cone_cx:      dw 0
cone_base_y:  dw 0
cone_height:  dw 0
cone_width:   dw 0
draw_cone_g:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              mov al, [bp+6]
              mov bx, [bp+4]
              call get_lane_x
              mov [cone_cx], ax
              mov ax, HORIZON_Y
              add ax, [bp+4]
              mov [cone_base_y], ax
              mov ax, [bp+4]            ; height = dy * 3 / 8
              mov bl, 3
              mov cl, 3
              call scale_dy
              inc ax
              mov [cone_height], ax
              mov ax, [bp+4]            ; base width = dy * 5 / 16
              mov bl, 5
              mov cl, 4
              call scale_dy
              add ax, 2
              mov [cone_width], ax
              mov si, 0                 ; si = row from the top
cone_row_loop_g:
              mov ax, si
              inc ax
              mul word [cone_width]     ; (row + 1) * base width
              div word [cone_height]    ; / height  = width of this row
              mov cx, ax                ; cx = width of this row
              shr ax, 1
              mov bx, [cone_cx]
              sub bx, ax
              push bx                   ; x
              mov ax, [cone_base_y]
              sub ax, [cone_height]
              add ax, si
              push ax                   ; y
              push cx
              mov ax, COL_ORANGE
              cmp si, 1
              jne cone_colour_ready
              mov ax, COL_WHITE         ; white stripe in the second row
cone_colour_ready:
              push ax
              call fill_span
              inc si
              cmp si, [cone_height]
              jne cone_row_loop_g
              mov ax, [cone_width]      ; dark base plate
              add ax, 2
              mov bx, [cone_cx]
              mov cx, ax
              shr cx, 1
              sub bx, cx
              push bx
              mov bx, [cone_base_y]
              push bx
              push ax
              mov ax, COL_DARK_ORANGE
              push ax
              call fill_span
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 4

; ------------------------------------------------------------
; draw_traffic_g - the traffic cars, farthest first (painter's algorithm).
; Each pass picks the not yet drawn car with the largest distance.
; ------------------------------------------------------------
traffic_done_mask:  db 0
traffic_best:       dw 0
traffic_best_index: dw 0
draw_traffic_g:
              push ax
              push bx
              push cx
              push dx
              push di
              mov byte [traffic_done_mask], 0
              mov cx, CAR_COUNT         ; one pass per car
traffic_pass:
              mov word [traffic_best], 0x8000      ; "none" = the smallest signed number
              mov word [traffic_best_index], -1
              xor bx, bx
traffic_search:
              mov al, 1
              push cx
              mov cl, bl
              shl al, cl                ; al = bit of this car
              pop cx
              test al, [traffic_done_mask]
              jnz traffic_search_next   ; already drawn
              mov di, bx
              shl di, 1
              mov ax, [car_distance+di]
              cmp ax, [traffic_best]
              jle traffic_search_next
              mov [traffic_best], ax
              mov [traffic_best_index], bx
traffic_search_next:
              inc bx
              cmp bx, CAR_COUNT
              jne traffic_search
              mov bx, [traffic_best_index]
              cmp bx, -1
              je traffic_finished
              push cx
              mov al, 1
              mov cl, bl
              shl al, cl
              or [traffic_done_mask], al   ; mark it as drawn
              pop cx
              mov ax, [traffic_best]
              cmp ax, 0
              jl traffic_next_pass      ; behind us
              call get_depth_dy         ; ax = dy
              cmp ax, 0
              je traffic_next_pass      ; too far away
              mov dx, ax
              xor ah, ah
              mov al, [car_lane+bx]
              push ax                   ; lane
              push dx                   ; dy
              mov al, [car_colour+bx]
              xor ah, ah
              push ax                   ; colour
              call draw_car_g
traffic_next_pass:
              dec cx
              jz traffic_finished
              jmp traffic_pass
traffic_finished:
              pop di
              pop dx
              pop cx
              pop bx
              pop ax
              ret