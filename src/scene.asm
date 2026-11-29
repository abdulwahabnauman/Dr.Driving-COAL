; ===========================================================================
;  scene.asm  -  sky, ground, road and lane lines
;
;  The picture is a perspective view with nine rows below the horizon
;  row t = 0 is far away
;  row t = 8 is right in front of the bonnet
;  Lane x positions come from the tables in data.asm
;  the camera moves sideways when the player changes lane (get_camera_shift)
; ===========================================================================

; ---- data ----
HORIZON            equ 9                     ; first screen row of the ground
player_lane:       db 1                      ; lane of the player: 0 left, 1 middle, 2 right
scroll:       db 0                      ; moves the dashed lane lines

layout:       db 1                      ; 1 = original Dr. Driving look, 0 = simple
road_left_edge:        db 38, 34, 30, 26, 22, 18, 14, 10, 6     ; left edge of the road
road_right_edge:        db 42, 46, 50, 54, 58, 62, 66, 70, 74    ; right edge of the road
lane_spacing:      db  1,  4,  7,  9, 12, 15, 17, 20, 23    ; distance between lane centres

lane_centre_column:       db 39,40,41,  36,40,44,  33,40,47 ; centre column of lane 0,1,2
                          db 31,40,49,  28,40,52,  25,40,55
                          db 23,40,57,  20,40,60,  17,40,63
roadfoot_left:       dw   2,  -2          ; left road edge,  continuing the 4-column step
roadfoot_right:      dw  78,  82          ; right road edge
roadfoot_spacing:    dw  26,  29          ; camera shift (lane_spacing continued)
bonnet_rows:    db 20, 40,  6, 68,  0, 80,  0, 80           ; x and width of the 4 bonnet rows (same shape as the original layout)
bonnet_rows_original:   db 20, 40,  6, 68,  0, 80       ; bonnet of the original layout (3 rows)

; ------------------------------------------------------------
; get_camera_shift - sideways camera shift of picture row t
; Input  al = t           
; Output ax = (1 - plane) * spacing[t]  (signed)
;
; Lane 1 (middle) = no shift
; lane 0 shifts the world right
; lane 2 left.
; ------------------------------------------------------------
get_camera_shift:     
    push bx
    xor bx, bx
    mov bl, al
    mov al, [lane_spacing+bx]
    xor ah, ah                ; ax = spacing of this row
    mov bl, [player_lane]
    cmp bl, 1
    je shift_zero
    jb shift_done             ; lane 0: +spacing
    neg ax                    ; lane 2: -spacing
    jmp shift_done
shift_zero:       
    xor ax, ax
shift_done:        
    pop bx
    ret

; -------------------------------------------------------------------
; get_lane_column - screen column of the centre of a lane at row t
; Input  al = t (0..8)   bl = lane (0..2)     
; Output ax = column
; -------------------------------------------------------------------
get_lane_column:     
    push bx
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

; ------------------------------------------------------------
; drawroad - the three lane road.  
; For each of the 9 rows:
;    a grey strip from the left to the right road edge,
;    a white cell on each road edge,
;    a dashed white cell on each of the two lane borders
; The dashes move with 'scroll'
; ------------------------------------------------------------
drawroad:     
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    xor si, si                ; si = t
road_row_loop:        
    mov ax, si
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
road_next_row:       
    inc si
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
; drawroadfoot - road under the last picture row (screen rows 18, 19).
; Same camera shift as drawroad; the strip is clipped to the screen.
; Called by drawbonnet, so the bonnet is painted over it.
; ------------------------------------------------------------
drawroadfoot:
    push ax
    push bx
    push cx
    push dx
    push si
    xor si, si
foot_loop:
    mov bx, si
    shl bx, 1                 ; word index
    mov ax, [roadfoot_spacing+bx]
    mov cl, [player_lane]
    cmp cl, 1
    je foot_no_shift
    jb foot_shift_ready       ; lane 0: +spacing
    neg ax                    ; lane 2: -spacing
    jmp foot_shift_ready
foot_no_shift:
    xor ax, ax
foot_shift_ready:
    mov cx, ax                ; cx = camera shift
    mov ax, [roadfoot_left+bx]
    add ax, cx
    mov [scratch_x], ax       ; left edge (signed)
    mov dx, [roadfoot_right+bx]
    add dx, cx
    mov [scratch_width], dx   ; right edge (signed)
    mov ax, si
    add ax, HORIZON + 9
    mov [scratch_y], ax       ; screen row 18, 19
    ; grey strip, clipped to columns 0..79
    mov ax, [scratch_x]
    cmp ax, 0
    jge foot_left_ok
    xor ax, ax
foot_left_ok:
    mov dx, [scratch_width]
    cmp dx, 79
    jle foot_right_ok
    mov dx, 79
foot_right_ok:
    cmp ax, dx
    jg foot_edges             ; nothing visible
    push ax                   ; x
    push word [scratch_y]     ; y
    sub dx, ax
    inc dx
    push dx                   ; width
    mov ax, 1
    push ax                   ; height
    mov ax, ROAD
    push ax
    call fillrect
foot_edges:
    mov ax, [scratch_x]       ; white left edge if on screen
    cmp ax, 0
    jl foot_right_edge
    cmp ax, 79
    jg foot_right_edge
    push ax
    push word [scratch_y]
    mov ax, 0xF020
    push ax
    call putcell
foot_right_edge:
    mov ax, [scratch_width]   ; white right edge if on screen
    cmp ax, 0
    jl foot_next
    cmp ax, 79
    jg foot_next
    push ax
    push word [scratch_y]
    mov ax, 0xF020
    push ax
    call putcell
foot_next:
    inc si
    cmp si, 2
    jne foot_loop
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
; ---------------------------------------------------------
; drawbonnet - the orange bonnet.  
; Simple layout: rows 18-21.  
; Original layout: a lower bonnet, rows 17-19
; because the dashboard with the two dials needs five rows.
; ---------------------------------------------------------
drawbonnet:   
    push ax
    push cx
    push dx
    push si
    cmp byte [layout], 0      ; only the simple layout has grass in the corners
    jne bonnet_no_roadfoot
    call drawroadfoot         ; road in the corners beside the bonnet
bonnet_no_roadfoot:
    mov si, bonnet_rows
    mov cx, 4                 ; four rows
    mov dx, 17                ; first screen row of the bonnet 
	cmp byte [layout], 0
    je bonnet_row_loop
    mov si, bonnet_rows_original        ; original layout: three rows
    mov cx, 3
    mov dx, 17

bonnet_row_loop:        
    mov al, [si]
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
; ------------------------------------------------------------
; drawcity - the street of the original Dr. Driving look (Bonus 1).
; Two walls of buildings run towards the vanishing point.  Column x of
; the left wall starts x/5 rows from the top (the roof line slopes down
; towards the middle); the right wall is its mirror image.  Every even
; column gets a blue window on every even row.
; ------------------------------------------------------------
drawcity:     push ax
              push bx
              push cx
              push dx
              push si
              mov ax, 0               ; sky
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
              mov ax, 0               ; ground below the walls
              push ax
              mov ax, 9
              push ax
              mov ax, 80
              push ax
              mov ax, 13
              push ax
              mov ax, 0x70
              push ax
              call fillrect
              xor si, si                ; si = x of the left wall column
city_column_loop:         mov ax, si
              mov bl, 5
              div bl                    ; al = x / 5 = first row of the wall
              xor ah, ah
              mov bx, ax                ; bx = top row
              mov cx, 18
              sub cx, bx                ; cx = height of the wall
              mov dx, si
              shr dx, 1
              shr dx, 1
              and dx, 1                 ; alternate every 4 columns:
              mov ax, 0x70              ;   light facade
              cmp dx, 0
              je city_column_attribute_ready
              mov ax, 0x80              ;   dark facade
city_column_attribute_ready:        mov [scratch_width], ax            ; attribute of this column
              push si                   ; left wall column
              push bx
              mov ax, 1
              push ax
              push cx
              push word [scratch_width]
              call fillrect
              mov ax, 79
              sub ax, si                ; right wall = mirror image
              push ax
              push bx
              mov ax, 1
              push ax
              push cx
              push word [scratch_width]
              call fillrect
              ; windows
              test si, 1
              jnz city_next_column
              mov dx, bx                ; dx = row
city_window_loop:         cmp dx, 17
              jge city_next_column
              test dx, 1
              jnz city_window_next_row
              push si
              push dx
              mov ax, 0x1020          ; blue window
              push ax
              call putcell
              mov ax, 79
              sub ax, si
              push ax
              push dx
              mov ax, 0x1020
              push ax
              call putcell
city_window_next_row:       inc dx
              jmp city_window_loop
city_next_column:       inc si
              cmp si, 38
              jne city_column_loop
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret