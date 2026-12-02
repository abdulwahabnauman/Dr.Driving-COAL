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