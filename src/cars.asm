; ---- data of this module ----
scratch_x:         dw 0                      ; scratch words used by the drawing code
scratch_y:         dw 0
scratch_width:         dw 0
scratch_height:         dw 0
car_width_table:         db 1, 3, 5, 5, 7, 9, 9, 11, 13           ; car width at row t
car_height_table:         db 1, 1, 1, 2, 2, 2, 3,  3,  3           ; car height at row t

; ==============================================================
;  cars.asm  -  the other cars (and, in the parking lot, the cones)
; ==============================================================


; drawcar - a car seen from behind, drawn from simple rectangles
; parameters: [bp+8] = lane (0..2)  [bp+6] = row t (0..8)  [bp+4] = body attribute
; The size comes from car_width_table/car_height_table; the bottom of the car is on screen row 9+t.
;   body        = one rectangle in the car colour
;   windshield  = black strip near the top (only if the car is 2+ rows high)
;   tail lights = two bright red cells at the bottom corners

drawcar:      push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              mov al, [bp+6]            ; t
              mov bl, [bp+8]            ; lane
              call get_lane_column             ; ax = column of the lane centre
              mov bx, [bp+6]            ; bx = t
              xor ch, ch
              mov cl, [car_width_table+bx]         ; cx = width
              mov [scratch_width], cx
              xor dh, dh
              mov dl, [car_height_table+bx]         ; dx = height
              mov [scratch_height], dx
              mov cx, [scratch_width]
              shr cx, 1                 ; half width
              sub ax, cx
              mov [scratch_x], ax            ; left column of the car
              mov ax, bx
              add ax, HORIZON           ; screen row of the bottom of the car
              sub ax, dx
              inc ax                    ; top row = bottom - height + 1
              mov [scratch_y], ax
              push word [scratch_x]          ; body
              push word [scratch_y]
              push word [scratch_width]
              push word [scratch_height]
              push word [bp+4]
              call fillrect
              cmp word [scratch_height], 2
              jb car_skip_windshield               ; one row high: no windshield
              mov ax, [scratch_y]
              cmp word [scratch_height], 3
              jb car_windshield_row
              inc ax                    ; three rows: windshield is the middle row
car_windshield_row:         mov bx, [scratch_x]
              inc bx
              push bx
              push ax
              mov ax, [scratch_width]
              sub ax, 2
              push ax
              mov ax, 1
              push ax
              mov ax, BLACK
              push ax
              call fillrect
car_skip_windshield:     cmp word [scratch_width], 3
              jb car_done                  ; too narrow for tail lights
              mov ax, [scratch_y]
              add ax, [scratch_height]
              dec ax                    ; bottom row of the car
              mov dx, ax
              push word [scratch_x]
              push dx
              mov ax, 0xC020
              push ax
              call putcell              ; left tail light
              mov ax, [scratch_x]
              add ax, [scratch_width]
              dec ax
              push ax
              push dx
              mov ax, 0xC020
              push ax
              call putcell              ; right tail light
car_done:        pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 6


; drawtraffic - Phase 1: three cars at fixed places

drawtraffic:
              mov ax, 0               ; blue car, left lane, row 5
              push ax
              mov ax, 5
              push ax
              mov ax, 0x10
              push ax
              call drawcar
              mov ax, 1               ; teal car, middle lane, far away
              push ax
              mov ax, 2
              push ax
              mov ax, 0xB0
              push ax
              call drawcar
              mov ax, 2               ; red car, right lane, row 7
              push ax
              mov ax, 7
              push ax
              mov ax, 0x40
              push ax
              call drawcar
              ret