;===========================================================================
;  font.asm  -  text in graphics mode
;
;  In graphics mode the BIOS does not draw characters for us (we write
;  pixels ourselves), but the BIOS ROM holds an 8x8 font: for each
;  character 8 bytes, one byte per pixel row, the most significant bit =
;  the leftmost pixel.  set_graphics_mode asked the BIOS where the font is
;  (INT 10h, AX = 1130h) and stored it in font_segment:font_offset.
; =========================================================================

glyph_buffer:   times 8 db 0            ; a copy of the 8 bytes of one character

; --------------------------------------------------------------------------
; load_glyph - copy the 8 font bytes of the character in AL to glyph_buffer
; (the font is in another segment, so DS is changed for a moment)
; --------------------------------------------------------------------------
load_glyph:
              push ax
              push cx
              push si
              push di
              push ds
              push es
              xor ah, ah
              mov cl, 3
              shl ax, cl                ; character * 8
              add ax, [font_offset]
              mov si, ax                ; si -> the 8 bytes of the character
              push cs
              pop es
              mov di, glyph_buffer      ; es:di = glyph_buffer in our segment
              mov ax, [font_segment]
              mov ds, ax                ; ds:si = ROM font
              mov cx, 8
              cld
              rep movsb                 ; Chapter 7: MOVSB
              pop es
              pop ds
              pop di
              pop si
              pop cx
              pop ax
              ret

; ------------------------------------------------------------
; draw_char - one character at its normal size (8 x 8 pixels)
; parameters: [bp+10]=x [bp+8]=y [bp+6]=colour [bp+4]=character
; ------------------------------------------------------------
draw_char:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              mov al, [bp+4]
              call load_glyph
              mov si, glyph_buffer
              xor dx, dx                ; dx = pixel row 0..7
draw_char_row:
              mov bl, [si]              ; the 8 pixels of this row
              inc si
              xor cx, cx                ; cx = pixel column 0..7
draw_char_pixel:
              shl bl, 1                 ; the leftmost bit goes to the carry flag
              jnc draw_char_next        ; bit = 0: nothing to draw
              mov ax, [bp+10]
              add ax, cx
              push ax                   ; x + column
              mov ax, [bp+8]
              add ax, dx
              push ax                   ; y + row
              mov ax, [bp+6]
              push ax                   ; colour
              call put_pixel
draw_char_next:
              inc cx
              cmp cx, 8
              jne draw_char_pixel
              inc dx
              cmp dx, 8
              jne draw_char_row
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 8

; ------------------------------------------------------------
; draw_char_big - one character enlarged: every pixel becomes a square
; parameters: [bp+12]=x [bp+10]=y [bp+8]=colour [bp+6]=character [bp+4]=scale
; ------------------------------------------------------------
draw_char_big:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              mov al, [bp+6]
              call load_glyph
              mov si, glyph_buffer
              xor dx, dx
draw_big_row:
              mov bl, [si]
              inc si
              xor cx, cx
draw_big_pixel:
              shl bl, 1
              jnc draw_big_next
              mov ax, cx
              push dx
              mul word [bp+4]           ; column * scale   (mul changes dx)
              pop dx
              add ax, [bp+12]
              push ax                   ; x
              mov ax, dx
              push dx
              mul word [bp+4]           ; row * scale   (mul changes dx)
              pop dx
              add ax, [bp+10]
              push ax                   ; y
              push word [bp+4]          ; width  = scale
              push word [bp+4]          ; height = scale
              mov ax, [bp+8]
              push ax                   ; colour
              call fill_rect
draw_big_next:
              inc cx
              cmp cx, 8
              jne draw_big_pixel
              inc dx
              cmp dx, 8
              jne draw_big_row
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 10

; ------------------------------------------------------------
; print_text - a zero terminated string, 8 pixels per character
; parameters: [bp+10]=x [bp+8]=y [bp+6]=colour [bp+4]=address of the string
; ------------------------------------------------------------
print_text:
              push bp
              mov bp, sp
              push ax
              push bx
              push si
              mov si, [bp+4]
              mov bx, [bp+10]           ; bx = x of the next character
print_text_next:
              mov al, [si]
              cmp al, 0
              je print_text_done
              inc si
              push bx
              mov ax, [bp+8]
              push ax
              mov ax, [bp+6]
              push ax
              mov al, [si-1]
              xor ah, ah
              push ax
              call draw_char
              add bx, 8
              jmp print_text_next
print_text_done:
              pop si
              pop bx
              pop ax
              pop bp
              ret 8

; ---------------------------------------------------------------------------
; print_text_shadow - the same text with a black shadow one pixel down/right
; parameters: [bp+10]=x [bp+8]=y [bp+6]=colour [bp+4]=address of the string
; ---------------------------------------------------------------------------
print_text_shadow:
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
              call print_text           ; the shadow first
              push word [bp+10]
              push word [bp+8]
              push word [bp+6]
              push word [bp+4]
              call print_text           ; the real text on top
              pop ax
              pop bp
              ret 8
