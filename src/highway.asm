; ====================================================================
;  highway.asm - start values, game loop, lanes, crash, odometer, end
; ====================================================================
; ---- data ----
FUEL_TANK_SIZE   equ 12040      ; fuel tank size
K_LEFT   equ 2
K_RIGHT  equ 3
K_ESC    equ 5
level:   db 1                   ; 1 = highway, 2 = parking

max_speed:     dw 120           ; speed limit of the current level
reverse:       db 0             ; 1 while reversing
player_step:   dw 0             ; signed movement per frame (1/256 m)
crash_timer:   dw 0             ; frames the CRASH message stays visible
odometer:      dw 0, 0          ; odometer, 32 bit, in 1/256 m
last_meters:   dw 0

; ------------------------------------------
; clearkeys - forget all pending key events 
; ------------------------------------------
clearkeys:    
    push ax
    push cx
    push di
    push es
    push cs
    pop es
    mov di, key_was_pressed
    mov cx, KEY_COUNT
    xor al, al
    cld
    rep stosb                 ; fill the event bytes with zero
    pop es
    pop di
    pop cx
    pop ax
    ret
; --------------------------------------------------
; inithighway - start values of a new highway level
; --------------------------------------------------
inithighway:  
    mov byte [level], 1
    mov word [speed], 0
    mov word [max_speed], 120
    mov word [fuel], FUEL_TANK_SIZE
    mov word [time_left], TIME_LIMIT_FRAMES
    mov word [time_max], TIME_LIMIT_FRAMES
    mov word [meters], 0
    mov word [score], 0
    mov byte [player_lane], 1
    mov byte [scroll], 0
    mov byte [reverse], 0
    mov word [player_step], 0
    mov word [car_distance], 20*256   ; the four cars start 20, 40, 60, 80 m ahead
    mov word [car_distance+2], 40*256
    mov word [car_distance+4], 60*256
    mov word [car_distance+6], 80*256
    mov byte [car_lane], 1
    mov byte [car_lane+1], 0
    mov byte [car_lane+2], 2
    mov byte [car_lane+3], 1
    mov byte [pattern_index], 0
    mov word [crash_timer], 0
    mov word [odometer], 0
    mov word [odometer+2], 0
    mov word [last_meters], 0
    mov word [scroll_accumulator], 0
    call clearkeys
    ret

; ------------------------------------
; runhighway - play the highway level
; ------------------------------------
runhighway:   
    call inithighway
highway_loop:       
    call waitframe            ; one frame per timer tick
    call updatespeed          ; Up / Space / Down
    call calculate_step       ; speed is distance per frame
    call updatelane           ; Left / Right
    call updatetraffic        ; move other cars
    call updateresources      ; time and fuel
    call move_car             ; distance and score
    call updatescroll         ; lane line animation
    call drawframe
    call present
    cmp byte [key_was_pressed+K_ESC], 1
    jne highway_loop
    mov byte [key_was_pressed+K_ESC], 0 ; Esc leaves the level
    ret                       

; -----------------------------------------------------
; updatelane - Left / Right arrow one lane to the side
; Already at the edge lane nothing happens 
; key_was_pressed is set once per key press by the ISR
; -----------------------------------------------------
updatelane:   
    cmp byte [key_was_pressed+K_LEFT], 0
    je lane_check_right
    mov byte [key_was_pressed+K_LEFT], 0
    cmp byte [player_lane], 0
    je lane_check_right                ; already in the left lane
    dec byte [player_lane]
lane_check_right:      
    cmp byte [key_was_pressed+K_RIGHT], 0
    je lane_done
    mov byte [key_was_pressed+K_RIGHT], 0
    cmp byte [player_lane], 2
    je lane_done                  ; already in the right lane
    inc byte [player_lane]
lane_done:        
    ret

; -------------------------------------
; handle_crash - the car hit something
; stop, lose 50 points but not below 0
; -------------------------------------    
handle_crash:      
    push ax
    mov word [speed], 0
    mov word [player_step], 0
    mov ax, [score]
    sub ax, 50
    jae crash_score_ok
    xor ax, ax
crash_score_ok:         
    mov [score], ax
    mov word [crash_timer], 30 ; show "CRASH" for one second
    pop ax
    ret

; --------------------------------------------------
; move_car - odometer, distance in metres and score
; The odometer is a 32 bit number in 1/256 m
; Requires ADD/ADC and SUB/SBB  
;
; Metres = odometer / 256
; Score: +10 for every new metre
; --------------------------------------------------
move_car:     
    push ax
    push bx
    push dx
    mov ax, [player_step]
    cmp ax, 0
    jl move_backward
    add [odometer], ax             ; forward: 32 bit addition
    adc word [odometer+2], 0
    jmp update_meters
move_backward:       
    neg ax
    sub [odometer], ax             ; reverse: 32 bit subtraction
    sbb word [odometer+2], 0
    jnc update_meters
    mov word [odometer], 0         ; never below the start line
    mov word [odometer+2], 0
update_meters:     
    mov ax, [odometer+1]           ; bytes 1 and 2 of the odometer = odometer / 256
    mov [meters], ax
    sub ax, [last_meters]
    jbe no_new_metre               ; no new metre or going backwards
    mov bx, 10
    mul bx
    add [score], ax
no_new_metre:    
    mov ax, [meters]
    mov [last_meters], ax
    pop dx
    pop bx
    pop ax
    ret