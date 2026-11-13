; =================================================================
;  video.asm  -  drawing routines for the 80x25 colour text screen
; =================================================================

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

; -----------------------------------------------
; The back buffer to prevent picture flickering
; Everything is drawn here first, 
; then copied to the real video memory in one go
; -----------------------------------------------
backbuf:      times 2000 dw 0