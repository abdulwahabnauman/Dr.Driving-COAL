; ---- data of this module ----
HORIZON       equ 9                     ; first screen row of the ground
player_lane:        db 1                      ; lane of the player: 0 left, 1 middle, 2 right
scroll:       db 0                      ; moves the dashed lane lines
road_left_edge:        db 38, 34, 30, 26, 22, 18, 14, 10, 6     ; left edge of the road
road_right_edge:        db 42, 46, 50, 54, 58, 62, 66, 70, 74    ; right edge of the road
lane_spacing:      db  1,  4,  7,  9, 12, 15, 17, 20, 23    ; distance between lane centres
lane_centre_column:       db 39,40,41,  36,40,44,  33,40,47         ; centre column of lane 0,1,2
              db 31,40,49,  28,40,52,  25,40,55
              db 23,40,57,  20,40,60,  17,40,63
			bonnet_rows:    db 24, 32,  12, 56,  4, 72,  0, 80       ; x and width of the 4 bonnet rows

; =================================================
;  scene.asm  -  sky, ground, road and lane lines
;
;  The picture is a perspective view with nine rows below the horizon
;  (row t = 0 is far away, t = 8 is right in front of the bonnet).
;  Lane x positions come from the tables in data.asm; the camera moves
;  sideways when the player changes lane (get_camera_shift).
; ==================================================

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
	
; drawroad - the three lane road.  For each of the 9 rows:
;    a grey strip from the left to the right road edge,
;    a white cell on each road edge,
;    a dashed white cell on each of the two lane borders.
; The dashes move with 'scroll' (changed by the game in Phase 2).

drawroad:     push ax
              push bx
              push cx
              push dx
              push si
              push di
              xor si, si                ; si = t
road_row_loop:        mov ax, si
              call get_camera_shift
              mov cx, ax                ; cx = camera shift of this row
              mov dx, si
              add dx, HORIZON           ; dx = screen row
              mov bx, si
              xor ah, ah
              mov al, [road_left_edge+bx]
              add ax, cx
              push ax                   ; x of the road strip
              push dx                   ; y
              mov al, [road_right_edge+bx]
              sub al, [road_left_edge+bx]
              inc al
              xor ah, ah
              push ax                   ; width
              mov ax, 1               ; height
              push ax
              mov ax, ROAD
              push ax
              call fillrect
              ; white road edges
              xor ah, ah
              mov al, [road_left_edge+bx]
              add ax, cx
              push ax
              push dx
              mov ax, 0xF020
              push ax
              call putcell
              xor ah, ah
              mov al, [road_right_edge+bx]
              add ax, cx
              push ax
              push dx
              mov ax, 0xF020
              push ax
              call putcell
              ; dashed lane borders (not on the far row, they would touch)
              cmp si, 0
              je road_next_row
              mov ax, si
              sub al, [scroll]
              and al, 3                 ; masking, Section 4.6
              cmp al, 2
              jae road_next_row                ; gap of the dash pattern
              mov ax, si
              mov bl, 3
              mul bl
              mov di, ax                ; di = t * 3
              mov al, [lane_centre_column+di]
              add al, [lane_centre_column+di+1]
              shr al, 1                 ; border between lane 0 and 1
              xor ah, ah
              add ax, cx
              push ax
              push dx
              mov ax, 0xF020
              push ax
              call putcell
              mov al, [lane_centre_column+di+1]
              add al, [lane_centre_column+di+2]
              shr al, 1                 ; border between lane 1 and 2
              xor ah, ah
              add ax, cx
              push ax
              push dx
              mov ax, 0xF020
              push ax
              call putcell
road_next_row:       inc si
              cmp si, 9
              jne road_row_loop
              pop di
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret
              ; ------------------------------------------------------------
; drawbonnet - the orange bonnet, four rows that get wider downwards
; (x and width of every row come from bonnet_rows)
; ------------------------------------------------------------
drawbonnet:   push ax
              push cx
              push dx
              push si
              mov si, bonnet_rows
              mov cx, 4                 ; four rows
              mov dx, 18                ; first screen row of the bonnet
bonnet_row_loop:        mov al, [si]
              xor ah, ah
              push ax                   ; x
              push dx                   ; y
              mov al, [si+1]
              xor ah, ah
              push ax                   ; width
              mov ax, 1
              push ax
              mov ax, ORANGE
              push ax
              call fillrect
              add si, 2
              inc dx
              loop bonnet_row_loop
              pop si
              pop dx
              pop cx
              pop ax
              ret
