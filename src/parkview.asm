; ==============================================================
;  parkview.asm - the parking picture: background, bay, objects, sensor
; ==============================================================

; drawparkbg - sky, hedge and asphalt
drawparkbg:
              mov ax, 0
              push ax
              mov ax, 0
              push ax
              mov ax, 80
              push ax
              mov ax, 7
              push ax
              mov ax, SKY
              push ax
              call fillrect
              mov ax, 0
              push ax
              mov ax, 7
              push ax
              mov ax, 80
              push ax
              mov ax, 2
              push ax
              mov ax, GRASS
              push ax
              call fillrect
              mov ax, 0
              push ax
              mov ax, 9
              push ax
              mov ax, 80
              push ax
              mov ax, 13
              push ax
              mov ax, ROAD
              push ax
              call fillrect
              ret
