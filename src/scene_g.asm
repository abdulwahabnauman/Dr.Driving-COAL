; ==============================================================
;  scene_g.asm  -  sky, hills, ground and the perspective road
; ==============================================================

; ------------------------------------------------------------
; draw_sky - a gradient of 8 colour bands, sun, clouds and two rows of hills
; ------------------------------------------------------------
draw_sky:
              push ax
              push bx
              push cx
              push si
              xor si, si                ; si = band number 0..7
sky_band_loop:
              xor ax, ax
              push ax                   ; x = 0
              mov ax, si
              mov cl, 3
              shl ax, cl
              mov bx, si
              shl bx, 1
              add ax, bx                ; band * 10  (8 + 2)
              push ax                   ; y
              mov ax, SCREEN_WIDTH
              push ax                   ; width
              mov ax, 10
              push ax                   ; height
              mov ax, COL_SKY_FIRST
              add ax, si
              push ax                   ; colour
              call fill_rect
              inc si
              cmp si, 8
              jne sky_band_loop
              mov ax, 240               ; sun with a glow ring
              push ax
              mov ax, 54
              push ax
              mov ax, circle_sun_glow
              push ax
              mov ax, COL_SUN_GLOW
              push ax
              call draw_ring
              mov ax, 240
              push ax
              mov ax, 54
              push ax
              mov ax, circle_sun
              push ax
              mov ax, COL_SUN
              push ax
              call draw_ring
              mov si, cloud_list        ; clouds: x, y, big/small circle
              mov cx, 6
cloud_loop:
              mov al, [si]
              xor ah, ah
              push ax                   ; x
              mov al, [si+1]
              xor ah, ah
              push ax                   ; y
              mov ax, [si+2]
              push ax                   ; table of the circle
              mov ax, COL_CLOUD
              push ax
              call draw_ring
              add si, 4
              loop cloud_loop
              xor si, si                ; far hills (40 columns, 8 pixels wide)
hill_far_loop:
              mov ax, si
              mov cl, 3
              shl ax, cl
              push ax                   ; x
              mov bl, [hills_far+si]
              xor bh, bh
              mov ax, HORIZON_Y
              sub ax, bx
              push ax                   ; y
              mov ax, 8
              push ax                   ; width
              push bx                   ; height
              mov ax, COL_HILL_FAR
              push ax
              call fill_rect
              inc si
              cmp si, 40
              jne hill_far_loop
              xor si, si                ; near hills
hill_near_loop:
              mov ax, si
              mov cl, 3
              shl ax, cl
              push ax
              mov bl, [hills_near+si]
              xor bh, bh
              mov ax, HORIZON_Y
              sub ax, bx
              push ax
              mov ax, 8
              push ax
              push bx
              mov ax, COL_HILL_NEAR
              push ax
              call fill_rect
              inc si
              cmp si, 40
              jne hill_near_loop
              pop si
              pop cx
              pop bx
              pop ax
              ret

cloud_list:
              db 40, 22
              dw circle_cloud_big
              db 54, 18
              dw circle_cloud_big
              db 68, 23
              dw circle_cloud_small
              db 150, 30
              dw circle_cloud_small
              db 164, 26
              dw circle_cloud_big
              db 178, 31
              dw circle_cloud_small

; hill heights, one value per 8 pixel column
hills_far:
        db 19,23,26,28,28,26,23,18,14,10,7,6,7,9,12,15,17,18,17,15,11,7,4,4,4,4,4,6,11,16,20,22,23,22,20,17,14,11,10,11
hills_near:
        db 14,12,8,5,4,7,11,15,17,15,11,5,3,3,3,3,8,11,11,9,5,3,3,6,11,16,18,17,13,7,3,3,3,4,8,10,10,7,3,3