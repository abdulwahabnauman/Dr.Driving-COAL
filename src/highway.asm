; ====================================================================
;  highway.asm - start values, game loop, lanes, crash, odometer, end
; ====================================================================
; ---- data ----
FUEL_TANK_SIZE   equ 12040      ; fuel tank size
K_LEFT   equ 2
K_RIGHT  equ 3
K_ESC    equ 5
K_ENTER       equ 8
level:        db 1              ; 1 = highway, 2 = parking
endcode:      db 0

max_speed:     dw 120           ; speed limit of the current level
reverse:       db 0             ; 1 while reversing
player_step:   dw 0             ; signed movement per frame (1/256 m)
crash_timer:   dw 0             ; frames the CRASH message stays visible
odometer:      dw 0, 0          ; odometer, 32 bit, in 1/256 m
last_meters:   dw 0
indicator_timer:      db 0      ; frames the turn indicator stays lit
indicator_direction:  db 0      ; 1 = left, 2 = right
msg_level_complete:   db 'LEVEL COMPLETE!', 0
msg_time_up:          db 'TIME IS UP!', 0
msg_out_of_fuel:      db 'OUT OF FUEL!', 0
msg_press_enter:      db 'Press Enter to continue', 0
end_messages:         dw msg_level_complete, msg_time_up, msg_out_of_fuel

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
    call checkend             ; ax = 0 playing, 1 done, 2 time, 3 fuel, 4 Esc
    cmp ax, 0
    je highway_loop
    cmp ax, 4
    je highway_exit
    cmp ax, 1
    jne highway_show_message
    mov ax, [time_left]       ; time left is turned into bonus points
    xor dx, dx
    mov bx, 10
    div bx
    add [score], ax
    mov ax, 1
highway_show_message:        
    dec ax
    shl ax, 1
    mov bx, ax
    push word [end_messages+bx]    ; message for this ending
    call showdialog
highway_exit:       
    ret                   

; ------------------------------------------------------------
; updatelane - Left / Right arrow one lane to the side
; Already at the edge lane nothing happens 
; key_was_pressed is set once per key press by the ISR
; The turn indicator of the dashboard lights up for 20 frames 
; ------------------------------------------------------------
updatelane:   
    cmp byte [indicator_timer], 0
    je lane_check_left
    dec byte [indicator_timer]    ; the indicator burns down
lane_check_left:       
    cmp byte [key_was_pressed+K_LEFT], 0
    je lane_check_right
    mov byte [key_was_pressed+K_LEFT], 0
    cmp byte [player_lane], 0
    je lane_check_right           ; already in the left lane
    dec byte [player_lane]
    mov byte [indicator_timer], 20
    mov byte [indicator_direction], 1
lane_check_right:      
    cmp byte [key_was_pressed+K_RIGHT], 0
    je lane_done
    mov byte [key_was_pressed+K_RIGHT], 0
    cmp byte [player_lane], 2
    je lane_done                  ; already in the right lane
    inc byte [player_lane]
    mov byte [indicator_timer], 20
    mov byte [indicator_direction], 2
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

; ----------------------------------
; checkend - has the level ended?
; returns ax 
;         0 keep playing, 
;         1 level complete (1000 m)
;         2 time over
;         3 out of fuel
;         4 Esc pressed 
; ----------------------------------
checkend:     
    cmp byte [key_was_pressed+K_ESC], 1
    jne check_distance
    mov byte [key_was_pressed+K_ESC], 0
    mov ax, 4
    ret
check_distance:          
    cmp word [meters], 1000
    jb check_time
    mov ax, 1
    ret
check_time:          
    cmp word [time_left], 0
    jne check_fuel
    mov ax, 2
    ret
check_fuel:          
    cmp word [fuel], 0
    jne check_still_playing
    mov ax, 3
    ret
check_still_playing:          
    xor ax, ax
    ret

; -------------------------------------------------
; showdialog - a message box over the last picture 
; waiting for 'Enter' key
; [bp+4] = address of the message
; -------------------------------------------------
showdialog:   
    push bp
    mov bp, sp
    push ax
    push bx
    mov ax, 21
    push ax
    mov ax, 8
    push ax
    mov ax, 38
    push ax
    mov ax, 8
    push ax
    mov ax, ORANGE
    push ax
    call fillrect             ; orange frame
    mov ax, 22
    push ax
    mov ax, 9
    push ax
    mov ax, 36
    push ax
    mov ax, 6
    push ax
    mov ax, BLACK
    push ax
    call fillrect             ; black inside
    push word [bp+4]
    call string_length        ; ax = length of the message
    shr ax, 1
    mov bx, 40
    sub bx, ax                ; x that centres the message
    push bx
    mov ax, 10
    push ax
    mov ax, 0x0E              ; yellow
    push ax
    push word [bp+4]
    call printstr
    mov ax, 33
    push ax
    mov ax, 12
    push ax
    mov ax, 0x0F
    push ax
    mov ax, msg_score
    push ax
    call printstr
    mov ax, 39
    push ax
    mov ax, 12
    push ax
    mov ax, 0x0F
    push ax
    push word [score]
    mov ax, 5
    push ax
    call printnum
    mov ax, 28
    push ax
    mov ax, 13
    push ax
    mov ax, 0x07
    push ax
    mov ax, msg_press_enter
    push ax
    call printstr
    call present
dialog_wait_key:       
    cmp byte [key_was_pressed+K_ENTER], 0
    jne dialog_done
    cmp byte [key_was_pressed+K_ESC], 0
    je dialog_wait_key
dialog_done:        
    call clearkeys
    pop bx
    pop ax
    pop bp
    ret 2