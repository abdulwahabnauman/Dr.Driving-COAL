; ========================================================================
;  world.asm  -  the geometry of the 3D view
;
;  The picture is a view along a straight road.  The horizon is the
;  screen row HORIZON_Y; every scanline below it is "dy" pixels below the
;  horizon.  The nearer a scanline is, the larger dy is, and everything
;  scales with dy:
;      one lane is dy pixels wide,  the road is 3 * dy wide,
;      centre of lane L = 160 + (L - player_lane) * dy
;  so changing lane simply moves the whole world sideways.
;  A distance ahead (in 1/256 m) is turned into dy by a lookup table.
; =======================================================================

HORIZON_Y       equ 80                  ; screen row of the horizon
MAX_DY          equ 78                  ; dy of something right at the bonnet

; ------------------------------------------------------------
; get_lane_x - screen column of the centre of a lane
; input : al = lane (0..2)   bx = dy        output: ax = column
; ------------------------------------------------------------
get_lane_x:
              push cx
              mov cl, al
              sub cl, [player_lane]     ; -2 .. +2 lanes away from the player
              mov ax, bx                ; ax = one lane width
              cmp cl, 0
              je lane_x_zero
              jl lane_x_left
              cmp cl, 1
              je lane_x_add
              shl ax, 1                 ; two lanes to the right
              jmp lane_x_add
lane_x_left:
              cmp cl, -1
              je lane_x_negate
              shl ax, 1                 ; two lanes to the left
lane_x_negate:
              neg ax
              jmp lane_x_add
lane_x_zero:
              xor ax, ax
lane_x_add:
              add ax, 160
              pop cx
              ret

; ------------------------------------------------------------
; get_depth_dy - turn a distance ahead into the scanline offset dy
; input : ax = distance in 1/256 m (must be >= 0)
; output: ax = dy (0 = too far away to see)
; ------------------------------------------------------------
get_depth_dy:
              push bx
              mov al, ah                ; ax / 256 = metres
              xor ah, ah
              cmp ax, 64
              jb depth_in_table
              xor ax, ax                ; beyond 64 m
              jmp depth_done
depth_in_table:
              mov bx, ax
              mov al, [depth_to_dy+bx]
              xor ah, ah
depth_done:
              pop bx
              ret

; ------------------------------------------------------------
; scale_dy - multiply dy by a fraction  num / 2^shift
; input : ax = dy   bl = numerator   cl = shift     output: ax = dy * num >> shift
; ------------------------------------------------------------
scale_dy:
              push dx
              push bx
              xor bh, bh
              mul bx                    ; dx:ax = dy * num
              shr ax, cl
              pop bx
              pop dx
              ret

; metres ahead (0..63) -> dy below the horizon:  dy = 78 * 5 / (5 + metres - 1)
depth_to_dy:
        db 78,78,65,56,49,43,39,35,33,30,28,26,24,23,22,21
        db 20,19,18,17,16,16,15,14,14,13,13,13,12,12,11,11
        db 11,11,10,10,10,10,9,9,9,9,8,8,8,8,8,8
        db 8,7,7,7,7,7,7,7,0,0,0,0,0,0,0,0