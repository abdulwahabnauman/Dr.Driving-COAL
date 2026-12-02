;==========================================================================
;  gfx.asm  -  VGA graphics mode 13h: 320 x 200 pixels, 256 colours
;
;  In mode 13h every pixel is ONE byte.  The picture lives at A000:0000
;  and pixel (x, y) is the byte at offset  y * 320 + x.  The byte is a
;  colour number; the real colour comes from the VGA palette (DAC), which
;  we load ourselves with OUT 0x3C8 / 0x3C9.
;
;  Just like the text version we never draw on the real screen.  All
;  drawing goes to a back buffer of 64000 bytes; present_screen copies it
;  to A000 with one REP MOVSW.  
;  The back buffer is the 64 KB segment directly behind the segment of our
;  .COM program (CS + 0x1000), so it does not use any program memory.
; =========================================================================

SCREEN_WIDTH    equ 320
SCREEN_HEIGHT   equ 200

; ---------------- palette numbers (the colours are set in set_palette) ---
COL_BLACK         equ 0
COL_WHITE         equ 1
COL_ASPHALT       equ 2
COL_GREY          equ 3
COL_LIGHT_GREY    equ 4
COL_RED           equ 5
COL_DARK_RED      equ 6
COL_BRIGHT_RED    equ 7
COL_ORANGE        equ 8
COL_DARK_ORANGE   equ 9
COL_LIGHT_ORANGE  equ 10
COL_YELLOW        equ 11
COL_GREEN         equ 12
COL_GRASS         equ 13
COL_DARK_GRASS    equ 14
COL_BLUE          equ 15
COL_SKY_FIRST     equ 16                ; 16 .. 23 = sky gradient, top to horizon
COL_TEAL          equ 24
COL_WALL_LIGHT    equ 25
COL_WALL_DARK     equ 26
COL_WINDOW        equ 27
COL_WINDOW_LIT    equ 28
COL_PURPLE        equ 29
COL_SUN           equ 30
COL_CLOUD         equ 31
COL_BAY_GREEN     equ 32
COL_PANEL         equ 33
COL_HILL_FAR      equ 34
COL_HILL_NEAR     equ 35
COL_SHADOW        equ 36
COL_ASPHALT_FAR   equ 37
COL_PAVEMENT      equ 38
COL_SIDEWALK_DARK equ 39
COL_DARK_BLUE     equ 40
COL_HEDGE         equ 41
COL_SUN_GLOW      equ 42

; ---------------- variables -------------------------------------------
screen_segment: dw 0                    ; segment of the back buffer
font_segment:   dw 0                    ; segment of the BIOS 8x8 font
font_offset:    dw 0                    ; offset of the BIOS 8x8 font

; ---------------- the palette: number, red, green, blue (0..63) -------
palette_table:
        db COL_BLACK,        0,  0,  0
        db COL_WHITE,       63, 63, 63
        db COL_ASPHALT,     17, 18, 21
        db COL_GREY,        30, 31, 34
        db COL_LIGHT_GREY,  46, 47, 50
        db COL_RED,         54,  8,  8
        db COL_DARK_RED,    34,  3,  4
        db COL_BRIGHT_RED,  63, 14, 10
        db COL_ORANGE,      63, 33,  2
        db COL_DARK_ORANGE, 46, 21,  0
        db COL_LIGHT_ORANGE,63, 47, 20
        db COL_YELLOW,      63, 58,  6
        db COL_GREEN,        8, 56, 14
        db COL_GRASS,       18, 44, 12
        db COL_DARK_GRASS,  12, 36,  9
        db COL_BLUE,        12, 24, 56
        db 16,               8, 20, 52
        db 17,              12, 28, 56
        db 18,              17, 36, 59
        db 19,              24, 44, 61
        db 20,              32, 51, 62
        db 21,              41, 57, 63
        db 22,              49, 60, 63
        db 23,              56, 62, 63
        db COL_TEAL,         4, 40, 40
        db COL_WALL_LIGHT,  48, 44, 36
        db COL_WALL_DARK,   33, 31, 30
        db COL_WINDOW,      10, 18, 38
        db COL_WINDOW_LIT,  63, 58, 26
        db COL_PURPLE,      38, 10, 44
        db COL_SUN,         63, 60, 30
        db COL_CLOUD,       60, 62, 63
        db COL_BAY_GREEN,    6, 44, 20
        db COL_PANEL,        8,  8, 10
        db COL_HILL_FAR,    26, 38, 52
        db COL_HILL_NEAR,   14, 30, 36
        db COL_SHADOW,       6,  6,  8
        db COL_ASPHALT_FAR, 24, 25, 28
        db COL_PAVEMENT,    40, 38, 34
        db COL_SIDEWALK_DARK,30, 29, 27
        db COL_DARK_BLUE,    4,  8, 24
        db COL_HEDGE,       10, 30,  8
        db COL_SUN_GLOW,    63, 52, 22
PALETTE_COLOUR_COUNT   equ 43

; ------------------------------------------------------------
; set_graphics_mode - switch to mode 13h, find the BIOS font, load the palette
; ------------------------------------------------------------
set_graphics_mode:
              push ax
              push bx
              push cx
              push dx
              push bp
              push es
              mov ax, 0x0013            ; BIOS video service 0: set mode 13h
              int 0x10
              mov ax, 0x1130            ; BIOS service 11h/30h: get font pointer
              mov bh, 3                 ;   3 = the 8x8 ROM font
              int 0x10                  ;   returns it in ES:BP
              mov [font_segment], es
              mov [font_offset], bp
              pop es
              pop bp
              mov ax, cs
              add ax, 0x1000            ; 64 KB behind our own segment
              mov [screen_segment], ax
              call set_palette
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; restore_text_mode - back to the normal 80x25 text mode
; ------------------------------------------------------------
restore_text_mode:
              push ax
              mov ax, 0x0003
              int 0x10
              pop ax
              ret

; ------------------------------------------------------------
; set_palette - OUT 0x3C8 selects a colour, three OUTs to 
; 0x3C9 give  its red, green and blue part 
; ------------------------------------------------------------
set_palette:
              push ax
              push cx
              push dx
              push si
              mov si, palette_table
              mov cx, PALETTE_COLOUR_COUNT
              cld
palette_next_colour_g:
              mov dx, 0x3C8
              lodsb
              out dx, al
              mov dx, 0x3C9
              lodsb
              out dx, al
              lodsb
              out dx, al
              lodsb
              out dx, al
              loop palette_next_colour_g
              pop si
              pop dx
              pop cx
              pop ax
              ret

; ------------------------------------------------------------
; clear_screen - fill the whole back buffer with one colour
; parameter: [bp+4] = colour number
; ------------------------------------------------------------
clear_screen:
              push bp
              mov bp, sp
              push ax
              push cx
              push di
              push es
              mov ax, [screen_segment]
              mov es, ax
              xor di, di
              mov al, [bp+4]
              mov ah, al                ; two pixels per word
              mov cx, 32000
              cld
              rep stosw
              pop es
              pop di
              pop cx
              pop ax
              pop bp
              ret 2

; ------------------------------------------------------------
; put_pixel - one pixel, clipped to the screen
; parameters: [bp+8] = x   [bp+6] = y   [bp+4] = colour
; ------------------------------------------------------------
put_pixel:
              push bp
              mov bp, sp
              push ax
              push bx
              push dx
              push di
              push es
              mov ax, [bp+8]
              cmp ax, 0
              jl put_pixel_done
              cmp ax, SCREEN_WIDTH
              jge put_pixel_done
              mov bx, [bp+6]
              cmp bx, 0
              jl put_pixel_done
              cmp bx, SCREEN_HEIGHT
              jge put_pixel_done
              mov di, ax                ; di = x
              mov ax, SCREEN_WIDTH
              mul bx                    ; ax = y * 320  (dx:ax, dx = 0)
              add di, ax                ; offset = y * 320 + x
              mov ax, [screen_segment]
              mov es, ax
              mov al, [bp+4]
              mov [es:di], al
put_pixel_done:
              pop es
              pop di
              pop dx
              pop bx
              pop ax
              pop bp
              ret 6

; -------------------------------------------------------------------------
; fill_rect - filled rectangle, clipped to the screen
; parameters: [bp+12]=x [bp+10]=y [bp+8]=width [bp+6]=height [bp+4]=colour
; -------------------------------------------------------------------------
fill_rect:
              push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              push di
              push es
              mov ax, [bp+12]           ; x0
              mov bx, [bp+10]           ; y0
              mov cx, ax
              add cx, [bp+8]            ; x1 = x0 + width
              mov dx, bx
              add dx, [bp+6]            ; y1 = y0 + height
              cmp ax, 0                 ; clip against the four screen edges
              jge fill_left_ok_g
              xor ax, ax
fill_left_ok_g:
              cmp cx, SCREEN_WIDTH
              jle fill_right_ok_g
              mov cx, SCREEN_WIDTH
fill_right_ok_g:
              cmp bx, 0
              jge fill_top_ok_g
              xor bx, bx
fill_top_ok_g:
              cmp dx, SCREEN_HEIGHT
              jle fill_bottom_ok_g
              mov dx, SCREEN_HEIGHT
fill_bottom_ok_g:
              cmp ax, cx                ; nothing left after clipping?
              jge fill_done_g
              cmp bx, dx
              jge fill_done_g
              sub cx, ax                ; cx = visible width
              mov si, cx
              sub dx, bx                ; dx = visible height
              mov di, ax                ; di = x0
              mov ax, SCREEN_WIDTH
              push dx                   ; mul destroys dx: keep the height
              mul bx                    ; ax = y0 * 320
              pop dx
              add di, ax                ; di = offset of the first pixel
              mov ax, [screen_segment]
              mov es, ax
              mov al, [bp+4]            ; colour
              cld
fill_row_loop_g:
              mov cx, si
              push di
              rep stosb                 ; one row of the rectangle
              pop di
              add di, SCREEN_WIDTH      ; next row
              dec dx
              jnz fill_row_loop_g
fill_done_g:
              pop es
              pop di
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 10

; --------------------------------------------------------------------
; present_screen - copy the back buffer to the real screen (A000:0000)
; --------------------------------------------------------------------
present_screen:
              push ax
              push cx
              push si
              push di
              push ds
              push es
              mov ax, [screen_segment]
              mov ds, ax                ; ds:si = back buffer
              xor si, si
              mov ax, 0xA000
              mov es, ax                ; es:di = video memory
              xor di, di
              mov cx, 32000             ; 64000 bytes = 32000 words
              cld
              rep movsw
              pop es
              pop ds
              pop di
              pop si
              pop cx
              pop ax
              ret

; ---------------------------------------------------------------------
; fill_span - one horizontal line of pixels (rectangle one pixel high)
; parameters: [bp+10]=x [bp+8]=y [bp+6]=width [bp+4]=colour
; ---------------------------------------------------------------------
fill_span:
              push bp
              mov bp, sp
              push ax
              push word [bp+10]
              push word [bp+8]
              push word [bp+6]
              mov ax, 1
              push ax
              push word [bp+4]
              call fill_rect
              pop ax
              pop bp
              ret 8