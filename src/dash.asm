; =====================================================
;  dash.asm - simple dashboard: speed box and fuel bar
; =====================================================

; ---- data ----
speed:        dw 78                     ; km/h
fuel:         dw 6000                   ; half full tank

msg_fuel:        db 'FUEL', 0
msg_kmh:         db 'km/h', 0
speedbox_top:        db 0xDA, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xBF, 0
speedbox_middle:     db 0xB3, '           ', 0xB3, 0
speedbox_bottom:     db 0xC0, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xD9, 0
msg_E:           db 'E', 0
msg_F:           db 'F', 0

; ------------------------------------------------------------
; drawdash - simple layout: speed box + fuel bar on a 3 row strip,
;            original layout: dials, indicators and gear box on 5 rows
; ------------------------------------------------------------
drawdash:     cmp byte [layout], 0
              jne draw_original_dash
              mov ax, 0
              push ax
              mov ax, 22
              push ax

    mov ax, 80
    push ax
    mov ax, 3
    push ax
    mov ax, BLACK
    push ax
    call fillrect
    call drawspeedbox
    call drawfuelbar
	draw_original_dash:          
	                call drawdash2            ; see dash2.asm

    ret

; ------------------------------------------------------------
; drawspeedbox - framed box with the speed in km/h (3 digits)
; ------------------------------------------------------------
drawspeedbox: 
    push ax
    mov ax, 28
    push ax
    mov ax, 22
    push ax
    mov ax, 0x07
    push ax
    mov ax, speedbox_top
    push ax
    call printstr
    mov ax, 28
    push ax
    mov ax, 23
    push ax
    mov ax, 0x07
    push ax
    mov ax, speedbox_middle
    push ax
    call printstr
    mov ax, 28
    push ax
    mov ax, 24
    push ax
    mov ax, 0x07
    push ax
    mov ax, speedbox_bottom
    push ax
    call printstr
    mov ax, 30
    push ax
    mov ax, 23
    push ax
    mov ax, 0x0E            ; yellow digits
    push ax
    push word [speed]
    mov ax, 3
    push ax
    call printnum
    mov ax, 34
    push ax
    mov ax, 23
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_kmh
    push ax
    call printstr
    pop ax
    ret

; ----------------------------------------------------------
; drawfuelbar - 14 cell bar, filled part = fuel / 860 cells,red when low
; ----------------------------------------------------------
drawfuelbar:  
    push ax
    push bx
    push cx
    push dx
    mov ax, 47
    push ax
    mov ax, 22
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_fuel
    push ax
    call printstr
    mov ax, 47
    push ax
    mov ax, 23
    push ax
    mov ax, 14
    push ax
    mov ax, 1
    push ax
    mov ax, 0x80            ; empty part: dark grey
    push ax
    call fillrect
    mov ax, [fuel]
    xor dx, dx
    mov bx, 860
    div bx
    mov cx, ax                ; cx = cells to fill
    mov bx, 0xA0              ; bright green
	              cmp word [fuel], 3000
              jae fuel_colour_chosen
              mov bx, 0x40              ; fuel is low: the bar turns red
fuel_colour_chosen:

    mov ax, 47
    push ax
    mov ax, 23
    push ax
    push cx
    mov ax, 1
    push ax
    push bx
    call fillrect
    mov ax, 47
    push ax
    mov ax, 24
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_E
    push ax
    call printstr
    mov ax, 60
    push ax
    mov ax, 24
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_F
    push ax
    call printstr
    pop dx
    pop cx
    pop bx
    pop ax
    ret
