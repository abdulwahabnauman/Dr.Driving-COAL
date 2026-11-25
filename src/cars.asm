
; ==============================================================
;  cars.asm  -  the other cars (and, in the parking lot, the cones)
; ==============================================================
; ---- data ----
 CAR_COUNT         equ 4                     ; number of traffic cars
 scratch_x:         dw 0                      ; scratch words used by the drawing code
 scratch_y:         dw 0
 scratch_width:         dw 0
 scratch_height:         dw 0

 car_distance:         dw 20*256, 40*256, 60*256, 80*256    ; distance ahead (1/256 m)
 car_lane:      db 1, 0, 2, 1
 car_colour:       db 0x10, 0xF0, 0xB0, 0x40            ; blue, white, teal, red
 car_width_table:         db 1, 3, 5, 5, 7, 9, 9, 11, 13           ; car width at row t
 car_height_table:         db 1, 1, 1, 2, 2, 2, 3,  3,  3           ; car height at row t
 cone_width_table:        db 1, 1, 1, 1, 3, 3, 3,  5,  5           ; cone width at row t
cone_height_table:        db 1, 1, 1, 1, 2, 2, 2,  3,  3           ; cone height at row t


 ; metres ahead (0..63)  ->  picture row t.  t = 8 means "right at the bonnet".
 distance_to_row:  db 8,8,7,6,5,4,4,4,3,3,3,3,3,2,2,2
        db 2,2,2,2,2,2,2,1,1,1,1,1,1,1,1,1
        db 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        db 1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0

; ---------------------------------------------------------------------------------------------------
; drawcar - a car seen from behind, drawn from simple rectangles
; [bp+8] = lane (0..2)  
; [bp+6] = row t (0..8)  
; [bp+4] = body attribute
; The size comes from car_width_table/car_height_table
; The bottom of the car is on screen row 9+t.
;       body        = one rectangle in the car colour
;       windshield  = black strip near the top 
;       tail lights = two bright red cells at the bottom corners
; ---------------------------------------------------------------------------------------------------
drawcar:      
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    mov al, [bp+6]            ; t
    mov bl, [bp+8]            ; lane
    call get_lane_column                 ; ax = column of the lane centre
    mov bx, [bp+6]                       ; bx = t
    xor ch, ch
    mov cl, [car_width_table+bx]         ; cx = width
    mov [scratch_width], cx
    xor dh, dh
    mov dl, [car_height_table+bx]        ; dx = height
    mov [scratch_height], dx
    mov cx, [scratch_width]
    shr cx, 1                 ; half width
    sub ax, cx
    mov [scratch_x], ax            ; left column of the car
    mov ax, bx
    add ax, HORIZON           ; screen row of the bottom of the car
    sub ax, dx
    inc ax                    ; top row = bottom - height + 1
    mov [scratch_y], ax
    push word [scratch_x]     ; body
    push word [scratch_y]
    push word [scratch_width]
    push word [scratch_height]
    push word [bp+4]
    call fillrect
    cmp word [scratch_height], 2
    jb car_skip_windshield      ; one row high: no windshield
    mov ax, [scratch_y]
    cmp word [scratch_height], 3
    jb car_windshield_row
    inc ax                      ; three rows: windshield is the middle row
car_windshield_row:         
    mov bx, [scratch_x]
    inc bx
    push bx
    push ax
    mov ax, [scratch_width]
    sub ax, 2
    push ax
    mov ax, 1
    push ax
    mov ax, BLACK
    push ax
    call fillrect
car_skip_windshield:     
    cmp word [scratch_width], 3
    jb car_done               ; too narrow for tail lights
    mov ax, [scratch_y]
    add ax, [scratch_height]
    dec ax                    ; bottom row of the car
    mov dx, ax
    push word [scratch_x]
    push dx
    mov ax, 0xC020
    push ax
    call putcell              ; left tail light
    mov ax, [scratch_x]
    add ax, [scratch_width]
    dec ax
    push ax
    push dx
    mov ax, 0xC020
    push ax
    call putcell              ; right tail light
car_done:        
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6

; drawcone - a traffic cone: an orange triangle that gets wider
; towards the bottom, with a white stripe.
; parameters: [bp+6] = lane  [bp+4] = row t
; Row i of the cone (counted from the top) is (i+1)*width/height wide.
; ------------------------------------------------------------
drawcone:     push bp
              mov bp, sp
              push ax
              push bx
              push cx
              push dx
              push si
              mov al, [bp+4]
              mov bl, [bp+6]
              call get_lane_column
              mov [scratch_x], ax            ; centre column
              mov bx, [bp+4]
              xor ah, ah
              mov al, [cone_width_table+bx]
              mov [scratch_width], ax
              mov al, [cone_height_table+bx]
              mov [scratch_height], ax
              xor si, si                ; si = row of the cone, from the top
cone_row_loop:       mov ax, si
              inc ax
              mul word [scratch_width]           ; (i+1) * width
              div word [scratch_height]           ; / height  -> width of this row
              mov cx, ax
              or cx, 1                  ; keep it odd so it stays centred
              mov ax, cx
              shr ax, 1
              mov dx, [scratch_x]
              sub dx, ax                ; left column of this row
              push dx
              mov ax, [bp+4]
              add ax, HORIZON
              sub ax, [scratch_height]
              inc ax
              add ax, si                ; screen row
              push ax
              push cx
              mov ax, 1
              push ax
              mov ax, ORANGE
              push ax
              call fillrect
              inc si
              cmp si, [scratch_height]
              jne cone_row_loop
              cmp word [scratch_height], 2        ; white stripe on the larger cones
              jb cone_no_stripe
              mov ax, [scratch_x]
              push ax
              mov ax, [bp+4]
              add ax, HORIZON
              dec ax
              push ax
              mov ax, 0xF020
              push ax
              call putcell
cone_no_stripe:   pop si
              pop dx
              pop cx
              pop bx
              pop ax
              pop bp
              ret 4

; ------------------------------------------------------------
; drawtraffic - Phase 2: the moving cars.
; Painter's algorithm: rows are drawn from the far row (0) to the near
; row (8) and in each pass every car that belongs to that row is drawn,
; so near cars always cover far cars.
; z of a car is its distance ahead in 1/256 m; distance_to_row[z>>8] gives its row.
; ------------------------------------------------------------
drawtraffic:  push ax
              push bx
              push cx
              push di
              push si
              xor si, si                ; si = row being drawn
traffic_row_loop:        xor bx, bx                ; bx = car number
traffic_car_loop:        mov di, bx
              shl di, 1
              mov ax, [car_distance+di]         ; distance of this car
              cmp ax, 0
              jl traffic_next_car                 ; already behind us
              mov cl, 8
              shr ax, cl                ; metres ahead
              cmp ax, 64
              jae traffic_next_car                ; beyond the horizon
              mov di, ax
              mov al, [distance_to_row+di]        ; row of this car
              xor ah, ah
              cmp ax, si
              jne traffic_next_car                ; belongs to another pass
              xor ah, ah
              mov al, [car_lane+bx]
              push ax                   ; lane
              push si                   ; row
              mov al, [car_colour+bx]
              xor ah, ah
              push ax                   ; colour
              call drawcar
traffic_next_car:       inc bx
              cmp bx, CAR_COUNT
              jne traffic_car_loop
              inc si
              cmp si, 9
              jne traffic_row_loop
              pop si
              pop di
              pop cx
              pop bx
              pop ax
              ret