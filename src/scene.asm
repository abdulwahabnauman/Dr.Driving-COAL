; ---- data of this module ----
player_lane:        db 1                      ; lane of the player: 0 left, 1 middle, 2 right
lane_spacing:      db  1,  4,  7,  9, 12, 15, 17, 20, 23    ; distance between lane centres
lane_centre_column:       db 39,40,41,  36,40,44,  33,40,47         ; centre column of lane 0,1,2
              db 31,40,49,  28,40,52,  25,40,55
              db 23,40,57,  20,40,60,  17,40,63

; ==============================================================
;  scene.asm  -  sky, ground, road and lane lines
;
;  The picture is a perspective view with nine rows below the horizon
;  (row t = 0 is far away, t = 8 is right in front of the bonnet).
;  Lane x positions come from the tables in data.asm; the camera moves
;  sideways when the player changes lane (get_camera_shift).
; ==============================================================

; ------------------------------------------------------------
; get_camera_shift - sideways camera shift of picture row t
; input  : al = t           output : ax = (1 - plane) * spacing[t]  (signed)
; Lane 1 (middle) = no shift, lane 0 shifts the world right, lane 2 left.
; ------------------------------------------------------------
get_camera_shift:     push bx
              xor bx, bx
              mov bl, al
              mov al, [lane_spacing+bx]
              xor ah, ah                ; ax = spacing of this row
              mov bl, [player_lane]
              cmp bl, 1
              je shift_zero
              jb shift_done                  ; lane 0: +spacing
              neg ax                    ; lane 2: -spacing
              jmp shift_done
shift_zero:       xor ax, ax
shift_done:        pop bx
              ret

; ------------------------------------------------------------
; get_lane_column - screen column of the centre of a lane at row t
; input  : al = t (0..8)   bl = lane (0..2)     output : ax = column
; ------------------------------------------------------------
get_lane_column:     push bx
              push cx
              push dx
              mov dl, al                ; remember t
              mov cl, 3
              mul cl                    ; ax = t * 3
              xor bh, bh
              add ax, bx                ; + lane
              mov bx, ax
              mov al, [lane_centre_column+bx]
              xor ah, ah                ; ax = column without camera shift
              push ax
              mov al, dl
              call get_camera_shift             ; ax = shift for this row
              mov cx, ax
              pop ax
              add ax, cx
              pop dx
              pop cx
              pop bx
              ret

; ------------------------------------------------------------
; drawbg - sky (rows 0-8) and grass (rows 9-17), simple layout
; ------------------------------------------------------------
drawbg:
              mov ax, 0
              push ax
              mov ax, 0
              push ax
              mov ax, 80
              push ax
              mov ax, 9
              push ax
              mov ax, SKY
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
              mov ax, GRASS
              push ax
              call fillrect
              ret