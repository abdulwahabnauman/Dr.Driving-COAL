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