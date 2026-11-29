; =================================================================
;  video.asm  -  drawing routines for the 80x25 colour text screen
; =================================================================

; ---- data ----
SPRITE_KEY_COUNT  equ 12
sprite_keys:      db '#', 'G', 'g', 'w', 'r', 'R', 'o', 'y', 'N', 'n', 'b', 'k'
sprite_values:      
        dw 0x0020   ; # black
        dw 0x7020   ; G light grey
        dw 0x8020   ; g dark grey
        dw 0xF020   ; w white
        dw 0x4020   ; r red
        dw 0xC020   ; R bright red
        dw 0x6020   ; o orange
        dw 0xE020   ; y yellow
        dw 0xA020   ; N bright green
        dw 0x2020   ; n green
        dw 0x1020   ; b blue
        dw 0x9020   ; k wheel grey 

; palette - the game's colours for the VGA DAC
; In text mode, attributes 0-5 and 7 use DAC registers with the same number
; attribute 6 uses 0x14, attributes 8-15 use 0x38-0x3F
; setpalette sends these entries to ports 0x3C8 / 0x3C9
              ;  reg   R   G    B 
palette:      db 0x14, 63, 31,  0       ; attribute 6  orange 
              db 0x03, 33, 51, 63       ; attribute 3  sky blue
              db 0x02, 16, 40, 12       ; attribute 2  grass green
              db 0x38, 18, 18, 20       ; attribute 8  asphalt grey
              db 0x3B,  6, 42, 42       ; attribute 11 teal
              db 0x07, 46, 44, 38       ; attribute 7  light grey
              db 0x01, 14, 26, 56       ; attribute 1  car blue
              db 0x39, 12, 12, 12       ; attribute 9  wheel grey
PALETTE_COUNT   equ 8

; ---------------------------------------------
; setupvideo - prepare the screen for the game
; ---------------------------------------------
setupvideo:   
                    ; turn blinking off
    push ax
    push bx
    push cx 
    mov ax, 0x1003          ; BIOS video service 
                            ; ah = 10h palette services and al = 03h toggle blink
    mov bl, 0               ; blinking off
    int 0x10                ; call the BIOS video service

    call setpalette         ; set the game's colour theme
                    ; hide cursor 
    mov ah, 1               ; BIOS service ah = 01h set cursor shape
    mov cx, 0x2000          ; set cursor invisible
    int 0x10                ; call the BIOS video service
    pop cx
    pop bx
    pop ax
    ret

; ---------------------------------------------------------
; restoretext - normal 80x25 text mode and resets palette
; ---------------------------------------------------------
restoretext:  
    push ax
    mov ax, 0x0003          ; BIOS video service al = 3 set video mode 
    int 0x10                ; call the BIOS video service
    pop ax
    ret

; --------------------------------------------------------------------------
; setpalette - load the colours of the Dr. Driving theme into the VGA DAC
; Port 0x3C8 selects a colour register, 
; then three OUTs to port 0x3C9 give its red, green and blue value 
; Cells keep their attribute numbers only colour behind each number changes
; --------------------------------------------------------------------------
setpalette:   
    push ax
    push cx
    push dx
    push si
    mov si, palette
    mov cx, PALETTE_COUNT
    cld
palette_next_colour:      
    mov dx, 0x3C8
    lodsb                     ; colour register number
    out dx, al
    mov dx, 0x3C9
    lodsb                     ; red
    out dx, al
    lodsb                     ; green
    out dx, al
    lodsb                     ; blue
    out dx, al
    loop palette_next_colour
    pop si
    pop dx
    pop cx
    pop ax
    ret

; ---------------------------------------------------
; clrbuf - fill the whole back buffer with one word
; [bp+4] = word 
; ---------------------------------------------------
clrbuf:       
    push bp
    mov bp, sp
    push es
    push ax
    push cx
    push di
    push cs
    pop es                    ; ES = CS 
    mov di, backbuf           ; ES:DI -> first cell of the buffer
    mov ax, [bp+4]
    mov cx, 2000

    cld                       
    rep stosw                 
    pop di
    pop cx
    pop ax
    pop es
    pop bp
    ret 2

; -------------------------------------------------------
; putcell - write one screen cell, clipped to the screen
; [bp+8] = x (column)  
; [bp+6] = y (row)  
; [bp+4] = word
; -------------------------------------------------------
putcell:      
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push di
    push es
    mov cx, [bp+8]         ; x
    cmp cx, 0
    jl putcell_done           ; left of the screen
    cmp cx, 80
    jge putcell_done          ; right of the screen
    mov bx, [bp+6]         ; y
    cmp bx, 0
    jl putcell_done
    cmp bx, 25
    jge putcell_done
    mov al, 80
    mul bl                    ; ax = y * 80   
    add ax, cx                ; + x
    shl ax, 1                 ; byte offset - 2 bytes per cell
    mov di, ax
    push cs
    pop es
    mov ax, [bp+4]
    mov [es:di+backbuf], ax   ; draw the cell
putcell_done:        
    pop es
    pop di
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6

; ------------------------------------------------------------------
; fillrect - fill a rectangle with spaces of one attribute, clipped
; [bp+12] = x (left)
; [bp+10] = y (top)
; [bp+8] = width 
; [bp+6] = height 
; [bp+4] = attribute
; ------------------------------------------------------------------
fillrect:     
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    push cs
    pop es
    mov ax, [bp+12]           ; x0
    mov bx, [bp+10]           ; y0
    mov cx, ax
    add cx, [bp+8]            ; x1 = x0 + width
    mov dx, bx
    add dx, [bp+6]            ; y1 = y0 + height
    cmp ax, 0                 ; clip against the four screen edges
    jge fill_left_ok
    xor ax, ax
fill_left_ok:          
    cmp cx, 80
    jle fill_right_ok
    mov cx, 80
fill_right_ok:          
    cmp bx, 0
    jge fill_top_ok
    xor bx, bx
fill_top_ok:          
    cmp dx, 25
    jle fill_bottom_ok
    mov dx, 25
fill_bottom_ok:          
    cmp ax, cx                ; x0 >= x1, no visible width
    jge fill_done
    cmp bx, dx                ; y0 >= y1, no visible height
    jge fill_done       
    sub cx, ax                ; cx = visible width
    mov si, cx
    sub dx, bx                ; dx = visible height
    mov di, ax                ; di = x0
    mov al, 80
    mul bl                    ; ax = y0 * 80
    add di, ax
    shl di, 1                 ; byte offset - 2 bytes per cell
    add di, backbuf           ; ES:DI -> first cell to fill
    mov ah, [bp+4]            ; attribute
    mov al, 0x20              ; space ' '
    cld
fill_row_loop:        
    mov cx, si                ; width
    push di                   ; save to reuse
    rep stosw                 ; one row of the rectangle
    pop di
    add di, 160               ; next row start
    dec dx
    jnz fill_row_loop
fill_done:       
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10

; ---------------------------------------------------------
; present - copy the back buffer to the real video memory
; ---------------------------------------------------------
present:      
    push ax
    push cx
    push si
    push di
    push ds
    push es
    push cs
    pop ds                    ; ds:si -> back buffer
    mov ax, 0xb800
    mov es, ax                ; es:di -> video memory
    mov si, backbuf
    xor di, di
    mov cx, 2000
    cld
    rep movsw                 ; copy the whole screen in one go
    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop ax
    ret

;-------------------------------------------
; printstr - print a zero terminated string
; [bp+10] = x (column)
; [bp+8] = y (row)
; [bp+6] = attribute 
; [bp+4] = address of string
; Uses LODSB and STOSW 
; ------------------------------------------
printstr:     
    push bp
    mov bp, sp
    push ax
    push si
    push di
    push es
    push cs
    pop es
    mov al, 80
    mul byte [bp+8]           ; y * 80
    add ax, [bp+10]           ; + x
    shl ax, 1
    add ax, backbuf
    mov di, ax                ; di -> first cell
    mov si, [bp+4]            ; si -> string
    mov ah, [bp+6]            ; ah = attribute 
    cld
print_next_char:       
    lodsb                     ; al = next character, load byte
    cmp al, 0
    je print_done
    stosw                     ; character + attribute, store word
    jmp print_next_char
print_done:       
    pop es
    pop di
    pop si
    pop ax
    pop bp
    ret 8

; -------------------------------------------------------
; printnum - print a number with a fixed count of digits 
; [bp+12] = x 
; [bp+10] = y 
; [bp+8] = attribute 
; [bp+6] = number
; [bp+4] = number of digits
; Uses divide-by-10 algorithm 
; -------------------------------------------------------
printnum:     
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push di
    push es
    push cs
    pop es
    mov al, 80
    mul byte [bp+10]
    add ax, [bp+12]
    shl ax, 1
    add ax, backbuf
    mov di, ax                ; di -> first digit cell
    mov ax, [bp+6]            ; the number
    mov bx, 10                ; base 10
    mov cx, [bp+4]            ; exactly this many digits
number_divide_loop:        
    xor dx, dx
    div bx                    ; dx = remainder, that is next didgit
    add dl, 0x30              ; convert to ASCII
    push dx                   ; keep it on the stack
    loop number_divide_loop
    mov cx, [bp+4]
    mov ah, [bp+8]            ; ah = attribute
number_output_loop:       
    pop dx                    ; poped in order
    mov al, dl
    mov [es:di], ax
    add di, 2
    loop number_output_loop
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10

; ---------------------------------------------------
; string_length - length of a zero terminated string
; [bp+4] = address of the string        
; returns ax = length
; ---------------------------------------------------
string_length:       
    push bp
    mov bp, sp
    push cx
    push di
    push es
    push cs
    pop es
    mov di, [bp+4]
    xor al, al                ; look for the terminating zero
    mov cx, 0xFFFF
    cld
    repne scasb
    mov ax, 0xFFFE
    sub ax, cx                ; length = 0xFFFE - remaining count
    pop es
    pop di
    pop cx
    pop bp
    ret 2

; --------------------------------------------------------------------
; drawsprite - draw a sprite made of coloured cells
; [bp+8] = x 
; [bp+6] = y (row)
; [bp+4] = address of sprite
; A sprite is   db width, height   followed by height*width characters
; Each character is looked up in sprite_keys using REPNE SCASB
; '.' = transparent
; ---------------------------------------------------------------------
sprite_width:    dw 0
sprite_height:   dw 0
drawsprite:   
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    push cs
    pop es                      ; we need es:di for scasb
    mov si, [bp+4]              ; sprite address
    cld                         
    lodsb                       ; second byte = width
    xor ah, ah
    mov [sprite_width], ax
    lodsb                       ; second byte = height
    xor ah, ah
    mov [sprite_height], ax
    xor dx, dx                  ; dx = row counter
sprite_row_loop:        
    xor bx, bx                  ; bx = column counter
sprite_column_loop:        
    lodsb                       ; read a byte into al from sprite
    cmp al, '.'                 ; transparent
    je sprite_next_cell                 
    mov di, sprite_keys
    mov cx, SPRITE_KEY_COUNT            ; 11 keys to search
    repne scasb                 ; find the key in the colour table
    jne sprite_next_cell                ; unknown key, skip it
    sub di, sprite_keys+1       ; di = index of the key, di = (K + index + 1) - (K + 1) = index
    shl di, 1                   ; byte offset index*2
    mov ax, [sprite_values+di]
    mov di, ax                  ; park the cell word in di
    mov ax, [bp+8]
    add ax, bx
    push ax                     ; x + column
    mov ax, [bp+6]
    add ax, dx
    push ax                     ; y + row
    push di                     ; the cell
    call putcell
sprite_next_cell:       
    inc bx
    cmp bx, [sprite_width]
    jne sprite_column_loop
    inc dx
    cmp dx, [sprite_height]
    jne sprite_row_loop
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6

; -----------------------------------------------
; The back buffer to prevent picture flickering
; Everything is drawn here first, 
; then copied to the real video memory in one go
; -----------------------------------------------
backbuf:      times 2000 dw 0