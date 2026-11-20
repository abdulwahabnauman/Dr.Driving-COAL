; ====================================================================
;  highway.asm - start values, game loop, lanes, crash, odometer, end
; ====================================================================
; ---- data ----
FUEL_TANK_SIZE   equ 12040      ; fuel tank size
K_ESC    equ 5
level:   db 1                   ; 1 = highway, 2 = parking

max_speed:     dw 120           ; speed limit of the current level
reverse:       db 0             ; 1 while reversing
player_step:   dw 0             ; signed movement per frame (1/256 m)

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
    call drawframe
    call present
    cmp byte [key_was_pressed+K_ESC], 1
    jne highway_loop
    mov byte [key_was_pressed+K_ESC], 0 ; Esc leaves the level
    ret                       