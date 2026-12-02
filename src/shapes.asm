; ==============================================================
;  shapes.asm  -  lines, rings and triangles
; ==============================================================

line_x:       dw 0
line_y:       dw 0
line_dx:      dw 0                      ; |x2 - x1|
line_dy:      dw 0                      ; |y2 - y1|
line_sx:      dw 0                      ; step in x: +1 or -1
line_sy:      dw 0                      ; step in y: +1 or -1
line_error:   dw 0

; --------------------------------------------------------------------------------------
; draw_line - straight line between two points 
; (Bresenham's algorithm: only additions, subtractions and compares, no multiplication)
; parameters: [bp+12]=x1 [bp+10]=y1 [bp+8]=x2 [bp+6]=y2 [bp+4]=colour
; --------------------------------------------------------------------------------------
draw_line:
              push bp
              mov bp, sp
              push ax
              push bx
              mov ax, [bp+12]
              mov [line_x], ax
              mov ax, [bp+10]
              mov [line_y], ax
              mov ax, [bp+8]
              sub ax, [bp+12]           ; x2 - x1
              mov word [line_sx], 1
              cmp ax, 0
              jge line_dx_ready
              neg ax
              mov word [line_sx], -1
line_dx_ready:
              mov [line_dx], ax
              mov ax, [bp+6]
              sub ax, [bp+10]           ; y2 - y1
              mov word [line_sy], 1
              cmp ax, 0
              jge line_dy_ready
              neg ax
              mov word [line_sy], -1
line_dy_ready:
              mov [line_dy], ax
              mov ax, [line_dx]
              sub ax, [line_dy]
              mov [line_error], ax      ; error = dx - dy
line_loop:
              push word [line_x]
              push word [line_y]
              push word [bp+4]
              call put_pixel
              mov ax, [line_x]
              cmp ax, [bp+8]
              jne line_step
              mov ax, [line_y]
              cmp ax, [bp+6]
              je line_done              ; reached the end point
line_step:
              mov ax, [line_error]
              shl ax, 1                 ; e2 = 2 * error
              mov bx, [line_dy]
              neg bx
              cmp ax, bx
              jle line_skip_x           ; only if e2 > -dy
              mov bx, [line_dy]
              sub [line_error], bx
              mov bx, [line_sx]
              add [line_x], bx
line_skip_x:
              cmp ax, [line_dx]
              jge line_skip_y           ; only if e2 < dx
              mov bx, [line_dx]
              add [line_error], bx
              mov bx, [line_sy]
              add [line_y], bx
line_skip_y:
              jmp line_loop
line_done:
              pop bx
              pop ax
              pop bp
              ret 10

; ------------------------------------------------------------
; draw_thick_line - a line two pixels wide (drawn twice, one pixel apart)
; parameters: same as draw_line
; ------------------------------------------------------------
draw_thick_line:
              push bp
              mov bp, sp
              push ax
              push word [bp+12]
              push word [bp+10]
              push word [bp+8]
              push word [bp+6]
              push word [bp+4]
              call draw_line
              mov ax, [bp+12]
              inc ax
              push ax
              push word [bp+10]
              mov ax, [bp+8]
              inc ax
              push ax
              push word [bp+6]
              push word [bp+4]
              call draw_line
              pop ax
              pop bp
              ret 10

; ------------------------------------------------------------
; draw_ring - a circle or a ring made from horizontal spans.
; A table gives for every distance dy from the centre row: the outer
; half width and the inner half width (0 = filled).  Tables are in tables.asm.
; parameters: [bp+10]=centre x [bp+8]=centre y [bp+6]=table [bp+4]=colour
; table layout:  db radius,  then radius+1 pairs (outer, inner) for dy = 0..radius
; ------------------------------------------------------------
ring_dy:      dw 0
draw_ring:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              mov si, [bp+6]
              mov al, [si]              ; radius
              xor ah, ah
              mov cx, ax
              neg ax
              mov [ring_dy], ax         ; dy goes from -radius ... +radius
ring_row:
              mov ax, [ring_dy]
              cmp ax, 0
              jge ring_abs_ready
              neg ax
ring_abs_ready:
              shl ax, 1
              mov bx, ax
              mov al, [si+bx+1]         ; outer half width of this row
              mov ah, 0
              mov dl, [si+bx+2]         ; inner half width
              mov dh, 0
              ; left span: x = cx - outer, width = outer - inner + 1
              mov bx, [bp+10]
              sub bx, ax
              push bx
              mov bx, [bp+8]
              add bx, [ring_dy]
              push bx                   ; y
              mov bx, ax
              sub bx, dx
              inc bx                    ; ring: outer - inner + 1
              cmp dx, 0
              jne ring_width_ready
              mov bx, ax
              shl bx, 1
              inc bx                    ; filled: 2 * outer + 1
ring_width_ready:
              push bx                   ; width
              mov bx, 1
              push bx                   ; height
              mov bx, [bp+4]
              push bx                   ; colour
              call fill_rect
              cmp dx, 0
              je ring_next              ; filled: the left span was the whole row
              ; right span: x = cx + inner
              mov bx, [bp+10]
              add bx, dx
              push bx
              mov bx, [bp+8]
              add bx, [ring_dy]
              push bx
              mov bx, ax
              sub bx, dx
              inc bx
              push bx
              mov bx, 1
              push bx
              mov bx, [bp+4]
              push bx
              call fill_rect
ring_next:
              inc word [ring_dy]
              mov ax, [ring_dy]
              cmp ax, cx
              jle ring_row
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 8

; ---- tables for draw_ring (generated from the circle equation) ----
circle_dial_face:
        db 24
        db 24, 0, 24, 0, 24, 0, 24, 0, 24, 0, 23, 0, 23, 0, 23, 0
        db 23, 0, 22, 0, 22, 0, 21, 0, 21, 0, 20, 0, 19, 0, 19, 0
        db 18, 0, 17, 0, 16, 0, 15, 0, 13, 0, 12, 0, 10, 0, 7, 0
        db 0, 0

circle_dial_bezel:
        db 27
        db 27, 24, 27, 24, 27, 24, 27, 24, 27, 24, 27, 24, 26, 24, 26, 23
        db 26, 23, 25, 23, 25, 22, 25, 22, 24, 21, 24, 21, 23, 20, 22, 19
        db 22, 18, 21, 17, 20, 16, 19, 15, 18, 14, 17, 12, 16, 10, 14, 7
        db 12, 0, 10, 0, 7, 0, 0, 0

circle_wheel_rim:
        db 36
        db 36, 29, 36, 29, 36, 29, 36, 29, 36, 29, 36, 29, 35, 29, 35, 29
        db 35, 28, 35, 28, 35, 28, 34, 27, 34, 27, 34, 26, 33, 26, 33, 25
        db 32, 25, 32, 24, 31, 23, 31, 22, 30, 21, 29, 20, 28, 19, 28, 18
        db 27, 17, 26, 15, 25, 13, 24, 11, 23, 8, 21, 0, 20, 0, 18, 0
        db 16, 0, 14, 0, 12, 0, 8, 0, 0, 0

circle_wheel_hub:
        db 8
        db 8, 0, 8, 0, 8, 0, 7, 0, 7, 0, 6, 0, 5, 0, 4, 0
        db 0, 0

circle_sun:
        db 13
        db 13, 0, 13, 0, 13, 0, 13, 0, 12, 0, 12, 0, 12, 0, 11, 0
        db 10, 0, 9, 0, 8, 0, 7, 0, 5, 0, 0, 0

circle_cloud_big:
        db 9
        db 9, 0, 9, 0, 9, 0, 8, 0, 8, 0, 7, 0, 7, 0, 6, 0
        db 4, 0, 0, 0

circle_cloud_small:
        db 6
        db 6, 0, 6, 0, 6, 0, 5, 0, 4, 0, 3, 0, 0, 0

circle_dot:
        db 3
        db 3, 0, 3, 0, 2, 0, 0, 0

circle_sun_glow:
        db 20
        db 20, 13, 20, 13, 20, 13, 20, 13, 20, 13, 19, 12, 19, 12, 19, 11
        db 18, 11, 18, 10, 17, 9, 17, 7, 16, 5, 15, 0, 14, 0, 13, 0
        db 12, 0, 11, 0, 9, 0, 6, 0, 0, 0