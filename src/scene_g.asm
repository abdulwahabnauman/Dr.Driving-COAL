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
road_style:   db 0                      ; 0 = grass, 1 = pavement (city), 2 = car park
scan_dy:      dw 0                      ; the scanline being drawn: pixels below the horizon
scan_y:       dw 0                      ; its screen row
scan_z:       dw 0                      ; depth number of the scanline (for the stripes)
scan_lane0:   dw 0                      ; centre of lane 0 on this scanline
scan_left:    dw 0                      ; left edge of the road
scan_right:   dw 0                      ; right edge of the road

; ------------------------------------------------------------
; draw_road - the road, scanline by scanline, from the horizon down
;   * ground at both sides  (grass with stripes / pavement / car park)
;   * the grey road between the two road edges
;   * white edge lines and the dashed lane lines
; Every scanline has its own dy, so everything gets wider towards the
; viewer: perspective without any 3D maths.
; ------------------------------------------------------------
draw_road:
              push ax
              push bx
              push cx
              push dx
              push si
              mov si, 1                 ; si = dy
road_row_loop_g:
              mov [scan_dy], si
              mov ax, HORIZON_Y
              add ax, si
              mov [scan_y], ax
              mov ax, 2048              ; z = 2048 / dy  (small = near, large = far)
              xor dx, dx
              div si
              xor bx, bx
              mov bl, [scroll]
              add ax, bx                ; the lines move when scroll changes
              mov [scan_z], ax
              xor al, al
              mov bx, si
              call get_lane_x           ; ax = centre of lane 0
              mov [scan_lane0], ax
              mov cx, si
              shr cx, 1                 ; half a lane
              sub ax, cx
              mov [scan_left], ax       ; left road edge = lane 0 - half a lane
              mov al, 2
              mov bx, si
              call get_lane_x
              add ax, cx
              mov [scan_right], ax      ; right road edge = lane 2 + half a lane
              call draw_scanline_sides
              call draw_scanline_road
              inc si
              cmp si, 120
              je road_done
              jmp road_row_loop_g
road_done:
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret

; draw_scanline_sides - the ground left and right of the road
draw_scanline_sides:
              push ax
              push bx
              push dx
              mov al, [road_style]
              cmp al, 2
              je sides_car_park
              cmp al, 1
              je sides_pavement
              mov ax, [scan_z]          ; style 0: grass, a new stripe every 16 z
              mov cl, 4
              shr ax, cl
              mov dl, COL_GRASS
              test al, 1
              jz sides_grass_colour
              mov dl, COL_DARK_GRASS
sides_grass_colour:
              xor dh, dh
              xor ax, ax
              push ax                   ; left: from x = 0 up to the road edge
              push word [scan_y]
              push word [scan_left]
              push dx
              call fill_span
              mov ax, [scan_right]
              inc ax
              push ax                   ; right: from the road edge to x = 320
              push word [scan_y]
              mov ax, SCREEN_WIDTH
              sub ax, [scan_right]
              push ax
              push dx
              call fill_span
              jmp sides_done
sides_pavement:
              mov ax, [scan_dy]         ; style 1: a pavement 5/8 dy wide
              mov bl, 5
              mov cl, 3
              call scale_dy
              mov bx, ax
              mov ax, [scan_left]
              sub ax, bx
              push ax
              push word [scan_y]
              push bx
              mov ax, COL_PAVEMENT
              push ax
              call fill_span
              mov ax, [scan_right]
              inc ax
              push ax
              push word [scan_y]
              push bx
              mov ax, COL_PAVEMENT
              push ax
              call fill_span
              jmp sides_done
sides_car_park:
              xor ax, ax                ; style 2: asphalt over the whole row
              push ax
              push word [scan_y]
              mov ax, SCREEN_WIDTH
              push ax
              mov ax, COL_ASPHALT
              push ax
              call fill_span
sides_done:
              pop dx
              pop bx
              pop ax
              ret

; draw_scanline_road - road surface, edge lines and lane lines
draw_scanline_road:
              push ax
              push bx
              push cx
              push dx
              mov dl, COL_ASPHALT
              cmp word [scan_dy], 30
              jae road_colour_ready
              mov dl, COL_ASPHALT_FAR   ; far away the road is lighter (haze)
road_colour_ready:
              xor dh, dh
              push word [scan_left]
              push word [scan_y]
              mov ax, [scan_right]
              sub ax, [scan_left]
              inc ax
              push ax
              push dx
              call fill_span            ; the road surface
              mov ax, [scan_dy]         ; edge line width = dy / 16 + 1
              mov cl, 4
              shr ax, cl
              inc ax
              mov bx, ax
              push word [scan_left]
              push word [scan_y]
              push bx
              mov ax, COL_WHITE
              push ax
              call fill_span            ; left edge line
              mov ax, [scan_right]
              sub ax, bx
              inc ax
              push ax
              push word [scan_y]
              push bx
              mov ax, COL_WHITE
              push ax
              call fill_span            ; right edge line
              mov ax, [scan_z]          ; dashes: 8 on, 8 off
              mov cl, 3
              shr ax, cl
              test al, 1
              jnz road_lines_done
              mov ax, [scan_dy]         ; line width = dy / 32 + 1
              mov cl, 5
              shr ax, cl
              inc ax
              mov bx, ax
              mov ax, [scan_dy]
              shr ax, 1
              add ax, [scan_lane0]      ; border between lane 0 and lane 1
              mov dx, ax
              push dx
              push word [scan_y]
              push bx
              mov ax, COL_WHITE
              push ax
              call fill_span
              add dx, [scan_dy]         ; border between lane 1 and lane 2
              push dx
              push word [scan_y]
              push bx
              mov ax, COL_WHITE
              push ax
              call fill_span
road_lines_done:
              pop dx
              pop cx
              pop bx
              pop ax
              ret