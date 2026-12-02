; ============================================================
;  parking.asm - game loop, movement, touch and success check
; ============================================================

; ---- data ----
PARKING_TIME_LIMIT   equ 2700   ; 90 seconds for parking level
msg_touched:         db 'YOU TOUCHED AN OBJECT!', 0
msg_parked:          db 'PARKED SUCCESSFULLY!', 0
parking_messages:    dw msg_parked, msg_touched, msg_time_up, msg_out_of_fuel

runparking:   
    call initparking
parking_loop:       
    call waitframe
    call updatespeed
    call calculate_step
    call updatelane
    call moveparking
    call updatescroll
    call updateresources
    call find_nearest_object
    call draw_parking_frame
    call present_screen
    call checkparking  ; 0 play,1 parked,2 touched,3 time,4 fuel,5 Esc
    cmp ax, 0
    je parking_loop
    cmp ax, 5
    je parking_exit
    dec ax
    shl ax, 1
    mov bx, ax
    push word [parking_messages+bx]
    call showdialog
parking_exit:       
    ret

; ---------------------------------------
; initparking / moveparking / runparking
; ---------------------------------------
initparking:  
    mov byte [level], 2
    mov word [speed], 0
    mov word [max_speed], 20   ; slow: it is a car park
    mov word [fuel], FUEL_TANK_SIZE
    mov word [time_left], PARKING_TIME_LIMIT
    mov word [time_max], PARKING_TIME_LIMIT
    mov word [meters], 0
    mov word [score], 1000
    mov byte [player_lane], 2       ; start in the right lane
    mov byte [scroll], 0
    mov word [scroll_accumulator], 0
    mov byte [reverse], 0
    mov word [player_step], 0
    mov word [parking_position], 0
    mov word [crash_timer], 0
    call clearkeys
    ret

moveparking:  
    push ax
    mov ax, [player_step]
    add [parking_position], ax            ; signed step (negative when reversing)
    cmp word [parking_position], 0x8000
    jb position_ok
    mov word [parking_position], 0        ; cannot reverse past the start
position_ok:         
    pop ax
    ret

; ----------------------------
; checkparking - returns ax
;         0 keep playing
;         1 parked
;         2 touched an object
;         3 time over
;         4 out of fuel
;         5 Esc
; ----------------------------
checkparking: 
    push bx
    push di
    xor bx, bx
touch_object_loop:        
    mov al, [object_lane+bx]
    cmp al, [player_lane]
    jne touch_next_object            ; other lane cannot touch
    mov di, bx
    shl di, 1
    mov ax, [object_position+di]
    sub ax, [parking_position]       ; distance to the object
    cmp ax, 128
    jg touch_next_object             ; more than half a metre ahead
    cmp ax, -1024
    jl touch_next_object             ; long behind us
    mov word [speed], 0
    mov ax, 2                        ; touched!
    jmp check_parking_done
touch_next_object:       
    inc bx
    cmp bx, PARKING_OBJECT_COUNT
    jne touch_object_loop
    cmp byte [player_lane], BAY_LANE ; success right lane, stopped, inside bay
    jne parking_not_successful
    cmp word [speed], 0
    jne parking_not_successful
    cmp byte [reverse], 0
    jne parking_not_successful
    cmp word [parking_position], 34*256     ; whole 4 m long  car behind the front line
    jb parking_not_successful
    cmp word [parking_position], BAY_END+128
    ja parking_not_successful
    mov ax, [time_left]
    xor dx, dx
    mov bx, 10
    div bx
    add ax, 500                      ; 500 points + time bonus
    add [score], ax
    mov ax, 1
    jmp check_parking_done
parking_not_successful:
    mov ax, 3
    cmp word [time_left], 0
    je check_parking_done
    mov ax, 4
    cmp word [fuel], 0
    je check_parking_done
    xor ax, ax
    cmp byte [key_was_pressed+K_ESC], 1
    jne check_parking_done
    mov byte [key_was_pressed+K_ESC], 0
    mov ax, 5
check_parking_done:        
    pop di
    pop bx
    ret

; ------------------------------------------------------------
; find_nearest_object - distance to the nearest object ahead in OUR lane
; (the result in sensor_distance is drawn by draw_sensor_g)
; ------------------------------------------------------------
find_nearest_object:
    push ax
    push bx
    push di
    mov word [sensor_distance], 0xFFFF
    xor bx, bx
nearest_loop:
    mov al, [object_lane+bx]
    cmp al, [player_lane]
    jne nearest_next_object
    mov di, bx
    shl di, 1
    mov ax, [object_position+di]
    sub ax, [parking_position]
    jle nearest_next_object    ; behind or touching
    cmp ax, [sensor_distance]
    jae nearest_next_object
    mov [sensor_distance], ax ; a nearer object
nearest_next_object:
    inc bx
    cmp bx, PARKING_OBJECT_COUNT
    jne nearest_loop
    pop di
    pop bx
    pop ax
    ret
