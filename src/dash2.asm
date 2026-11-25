; ==============================================================
;  dash2.asm - the original dashboard: speedometer, lane panel, gear box (Bonus 1)
; ==============================================================

; ---- data of this module ----
msg_zero:        db '0', 0
msg_200:         db '200', 0

; drawspeedo - dial 0..200 km/h with the digital speed below the needle
drawspeedo:   push ax
              push bx
              push cx
              mov ax, [speed]
              mov bl, 25
              div bl                    ; needle position = speed / 25
              xor ah, ah
              cmp ax, 8
              jbe speed_needle_ok
              mov ax, 8
speed_needle_ok:         mov cx, ax
              mov ax, 13
              push ax
              mov ax, 20
              push ax
              push cx
              call drawdial
              mov ax, 19
              push ax
              mov ax, 24
              push ax
              mov ax, 0x0E
              push ax
              push word [speed]
              mov ax, 3
              push ax
              call printnum
              mov ax, 16
              push ax
              mov ax, 24
              push ax
              mov ax, 0x07
              push ax
              mov ax, msg_zero
              push ax
              call printstr
              mov ax, 24
              push ax
              mov ax, 24
              push ax
              mov ax, 0x07
              push ax
              mov ax, msg_200
              push ax
              call printstr
              pop cx
              pop bx
              pop ax
              ret
