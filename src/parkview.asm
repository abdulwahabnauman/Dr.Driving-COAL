; ==============================================================
;  parkview.asm - the parking picture: background, bay, objects, sensor
; ==============================================================
; ---- data of this module ----
PARKING_OBJECT_COUNT         equ 5                     ; number of objects in the parking lot
BAY_START      equ 30*256                ; the bay starts 30 m from the start
BAY_END        equ 38*256                ; ... and ends 38 m from the start
BAY_LANE       equ 1

parking_position:         dw 0                      ; position of the car in the parking lot
object_lane:     db 2, 0, 1, 0, 2
object_position:      dw 14*256, 26*256, 40*256, 30*256, 30*256
object_type:     db 0, 1, 0, 2, 2          ; 0 white car, 1 red car, 2 cone
object_colour_table:    db 0xF0, 0x40
sensor_distance:    dw 0xFFFF                 ; nearest object ahead (1/256 m)

msg_sensor:      db 'SENSOR ', 0
msg_metre_unit:       db ' m', 0
msg_no_object:       db '--.-', 0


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
; ------------------------------------------------------------
; row_for_distance - picture row for a distance ahead.  ax = distance (1/256 m,
; signed)  ->  al = row t.  Behind us = 8, beyond 64 m = 0.
; ------------------------------------------------------------
row_for_distance:        push bx
              cmp ax, 0
              jl row_is_8
              mov al, ah                ; ax / 256 = metres
              xor ah, ah
              cmp ax, 64
              jae row_is_0
              mov bx, ax
              mov al, [distance_to_row+bx]
              jmp row_done
row_is_8:          mov al, 8
              jmp row_done
row_is_0:          xor al, al
row_done:        xor ah, ah
              pop bx
              ret

; ------------------------------------------------------------
; drawbay - the green bay: one strip per picture row between the near
; and the far end of the bay, with the letter P in the middle
; ------------------------------------------------------------
drawbay:      push ax
              push bx
              push cx
              push si
              mov ax, BAY_START
              sub ax, [parking_position]
              call row_for_distance
              mov [scratch_x], ax            ; far row
              mov ax, BAY_END
              sub ax, [parking_position]
              call row_for_distance
              mov [scratch_y], ax            ; near row
              mov si, [scratch_x]
bay_row_loop:        mov ax, si
              mov bl, BAY_LANE
              call get_lane_column             ; ax = centre of the bay lane
              mov [scratch_width], ax
              mov bx, si
              mov al, [lane_spacing+bx]
              xor ah, ah
              mov cx, ax
              shr cx, 1
              sub [scratch_width], cx
              inc word [scratch_width]           ; left column
              dec ax                    ; width = lane spacing - 1
              cmp ax, 1
              jge bay_width_ok
              mov ax, 1
bay_width_ok:          mov [scratch_height], ax
              push word [scratch_width]
              mov ax, si
              add ax, HORIZON
              push ax
              push word [scratch_height]
              mov ax, 1
              push ax
              mov ax, 0xA0
              push ax
              call fillrect
              inc si
              cmp si, [scratch_y]
              jle bay_row_loop
              mov ax, [scratch_x]
              add ax, [scratch_y]
              shr ax, 1                 ; middle row of the bay
              mov si, ax
              mov bl, BAY_LANE
              call get_lane_column
              push ax
              mov ax, si
              add ax, HORIZON
              push ax
              mov ax, 0xAF50          ; white 'P' on green
              push ax
              call putcell
              pop si
              pop cx
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; drawparkobjs - parked cars and cones, far to near (painter's algorithm)
; ------------------------------------------------------------
drawparkobjs: push ax
              push bx
              push cx
              push di
              push si
              xor si, si
object_row_loop:        xor bx, bx
object_car_loop:        mov di, bx
              shl di, 1
              mov ax, [object_position+di]
              sub ax, [parking_position]            ; distance ahead
              cmp ax, 0
              jl object_next
              call row_for_distance
              cmp ax, si
              jne object_next
              mov cl, [object_type+bx]
              mov al, [object_lane+bx]
              xor ah, ah
              push ax                   ; lane
              push si                   ; row
              cmp cl, 2
              je object_is_cone
              xor ch, ch
              mov di, cx
              mov al, [object_colour_table+di]
              xor ah, ah
              push ax
              call drawcar
              jmp object_next
object_is_cone:       call drawcone
object_next:       inc bx
              cmp bx, PARKING_OBJECT_COUNT
              jne object_car_loop
              inc si
              cmp si, 9
              jne object_row_loop
              pop si
              pop di
              pop cx
              pop bx
              pop ax
              ret
; ------------------------------------------------------------
; getsensor - distance to the nearest object ahead in OUR lane
; ------------------------------------------------------------
getsensor:    push ax
              push bx
              push di
              mov word [sensor_distance], 0xFFFF
              xor bx, bx
sensor_loop:       mov al, [object_lane+bx]
              cmp al, [player_lane]
              jne sensor_next_object
              mov di, bx
              shl di, 1
              mov ax, [object_position+di]
              sub ax, [parking_position]
              jle sensor_next_object                ; behind or touching
              cmp ax, [sensor_distance]
              jae sensor_next_object
              mov [sensor_distance], ax       ; a nearer object
sensor_next_object:       inc bx
              cmp bx, PARKING_OBJECT_COUNT
              jne sensor_loop
              pop di
              pop bx
              pop ax
              ret

; ------------------------------------------------------------
; drawsensor - "SENSOR 0.8 m" and an 8 step bar: 3 green, 3 yellow,
; 2 red steps; the nearer the object the more steps are lit
; ------------------------------------------------------------
drawsensor:   push ax
              push bx
              push cx
              push dx
              push si
              xor si, si                ; lit steps
              mov ax, 33
              push ax
              mov ax, 15
              push ax
              mov ax, 0x8F
              push ax
              mov ax, msg_sensor
              push ax
              call printstr
              mov ax, [sensor_distance]
              cmp ax, 0xFFFF
              jne sensor_has_object
              mov ax, 40
              push ax
              mov ax, 15
              push ax
              mov ax, 0x8F
              push ax
              mov ax, msg_no_object
              push ax
              call printstr
              jmp sensor_show_unit
sensor_has_object:        mov bx, 10
              mul bx                    ; dx:ax = distance * 10
              mov al, ah
              mov ah, dl                ; ax = tenths of a metre
              cmp ax, 999
              jbe sensor_tenths_ok
              mov ax, 999
sensor_tenths_ok:         xor dx, dx
              mov bx, 10
              div bx                    ; ax = whole metres, dx = tenth
              mov cx, dx
              mov si, 8
              sub si, ax                ; lit = 8 - metres  (1..8)
              jg sensor_lit_min_ok
              mov si, 1
sensor_lit_min_ok:       cmp si, 8
              jle sensor_lit_max_ok
              mov si, 8
sensor_lit_max_ok:       mov bx, ax
              mov ax, 40
              push ax
              mov ax, 15
              push ax
              mov ax, 0x8F
              push ax
              push bx
              mov ax, 2
              push ax
              call printnum
              mov ax, 42
              push ax
              mov ax, 15
              push ax
              mov ax, 0x8F2E          ; '.'
              push ax
              call putcell
              mov ax, 43
              push ax
              mov ax, 15
              push ax
              mov ax, 0x8F
              push ax
              push cx
              mov ax, 1
              push ax
              call printnum
sensor_show_unit:
              mov ax, 45
              push ax
              mov ax, 15
              push ax
              mov ax, 0x8F
              push ax
              mov ax, msg_metre_unit
              push ax
              call printstr
              xor bx, bx                ; the 8 bar steps
sensor_bar_loop:        mov ax, 0xA0
              cmp bx, 3
              jb sensor_step_colour_chosen
              mov ax, 0xE0
              cmp bx, 6
              jb sensor_step_colour_chosen
              mov ax, 0xC0
sensor_step_colour_chosen:         cmp bx, si
              jb sensor_step_lit_chosen
              mov ax, 0x00              ; step not lit
sensor_step_lit_chosen:        mov cx, ax
              mov dx, bx
              shl dx, 1
              add dx, 32
              push dx
              mov ax, 16
              push ax
              mov ax, 2
              push ax
              mov ax, 1
              push ax
              push cx
              call fillrect
              inc bx
              cmp bx, 8
              jne sensor_bar_loop
              pop si
              pop dx
              pop cx
              pop bx
              pop ax
              ret
