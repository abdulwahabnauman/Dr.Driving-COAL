; ============================================================
;  parking.asm - game loop, movement, touch and success check
; ============================================================

; ---- data ----
PARKING_TIME_LIMIT   equ 2700   ; 90 seconds for parking level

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
    call getsensor
    call drawparkframe
    call present
    cmp byte [key_was_pressed+K_ESC], 1
    jne parking_loop
    mov byte [key_was_pressed+K_ESC], 0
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