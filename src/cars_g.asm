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