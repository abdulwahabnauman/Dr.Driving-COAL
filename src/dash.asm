
;  dash.asm - simple dashboard: speed box and fuel bar
; ---- data of this module ----
speed:        dw 78                     ; km/h
fuel:         dw 6000                   ; half full tank

msg_fuel:        db 'FUEL', 0
msg_kmh:         db 'km/h', 0
speedbox_top:     db 0xDA, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xBF, 0
speedbox_middle:     db 0xB3, '           ', 0xB3, 0
speedbox_bottom:     db 0xC0, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xC4, 0xD9, 0
msg_E:           db 'E', 0
msg_F:           db 'F', 0

; drawdash - black dashboard strip, rows 22-24  with speed box and fuel bar
drawdash:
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
              ret


; drawspeedbox - framed box with the speed in km/h (3 digits)

drawspeedbox: push ax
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


; drawfuelbar - 14 cell bar, filled part = fuel / 860 cells

drawfuelbar:  push ax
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
