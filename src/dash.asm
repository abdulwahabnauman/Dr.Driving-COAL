
;  dash.asm - simple dashboard: speed box and fuel bar
; drawdash - black dashboard strip, rows 22-24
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
              ret
