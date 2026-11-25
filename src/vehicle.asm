; ==============================================================
;  vehicle.asm - the car itself: pedals, step per frame, traffic, time and fuel, scrolling
; ==============================================================
K_UP          equ 0                     ; index of the key in key_scancodes
K_DOWN        equ 1
K_SPACE       equ 4

TRAFFIC_STEP   equ 42                    ; traffic closes in by itself (1/256 m per frame)
REVERSE_STEP       equ 11                    ; reverse speed (1/256 m per frame)
TRAFFIC_PERIOD     equ 80*256                ; repeat distance of the traffic pattern
COLLISION_DISTANCE      equ 384                   ; closer than 1.5 m = collision

lane_pattern:      db 1,0,2,1,2,0,0,2,1,1,0,2           ; the repeating lane pattern
pattern_index:       db 0
scroll_accumulator:    dw 0
; ------------------------------------------------------------
; updatespeed - the pedals

;   Up arrow    accelerates (+1 km/h per frame, up to max_speed)

;   Space       brakes gradually (-3 km/h per frame) down to 0

;   no key      the car slowly coasts down (-1 km/h every 4th frame)

;   Down arrow  reverses, but ONLY at speed 0 and it never brakes
; ------------------------------------------------------------
updatespeed:  push ax
              mov byte [reverse], 0
              cmp byte [key_is_down+K_SPACE], 0
              jne pedal_brake
              cmp byte [key_is_down+K_UP], 0
              jne pedal_accelerate
              test byte [tick_count], 3      ; only every 4th frame (masking, Sec 4.6)
              jnz check_reverse
              cmp word [speed], 0
              je check_reverse
              dec word [speed]          ; coast
              jmp check_reverse
pedal_accelerate:      mov ax, [speed]
              cmp ax, [max_speed]
              jae check_reverse
              inc word [speed]
              jmp check_reverse
pedal_brake:      mov ax, [speed]
              sub ax, 3
              jae brake_result_ok                ; no borrow: result is still >= 0
              xor ax, ax
brake_result_ok:       mov [speed], ax
check_reverse:   cmp word [speed], 0
              jne pedals_done                 ; Down does nothing while moving
              cmp byte [key_is_down+K_DOWN], 0
              je pedals_done
              cmp byte [key_is_down+K_UP], 0
              jne pedals_done                 ; Up wins over Down
              mov byte [reverse], 1
pedals_done:        pop ax
              ret

; ------------------------------------------------------------
; calculate_step - how far the car moves in one frame (signed, 1/256 m)
;   forward : speed * 19 / 8    (1 km/h = 2.37 units per frame at 30 fps)
;   reverse : -REVERSE_STEP
; ------------------------------------------------------------
calculate_step:     push ax
              push bx
              push cx
              push dx
              mov ax, [speed]
              mov bx, 19
              mul bx
              mov cl, 3
              shr ax, cl                ; divide by 8
              cmp byte [reverse], 0
              je step_done
              mov ax, REVERSE_STEP
              neg ax                    ; moving backwards
step_done:        mov [player_step], ax
              pop dx
              pop cx
              pop bx
              pop ax
              ret
; ------------------------------------------------------------
; assign_next_lane - give car bx the next lane of the repeating lane pattern
; ------------------------------------------------------------
assign_next_lane:      push ax
              push si
              mov al, [pattern_index]
              xor ah, ah
              mov si, ax
              mov al, [lane_pattern+si]
              mov [car_lane+bx], al
              inc byte [pattern_index]
              cmp byte [pattern_index], 12
              jb lane_pattern_done
              mov byte [pattern_index], 0      ; the pattern repeats
lane_pattern_done:        pop si
              pop ax
              ret

; ------------------------------------------------------------
; updatetraffic - the cars come towards the player.  Each frame every
; car gets closer by (our own step + TRAFFIC_STEP).  A car that has been
; passed reappears one pattern period (80 m) further away.
; A car closer than COLLISION_DISTANCE in OUR lane is a collision: the car stops,
; the score drops by 50 and that car is moved far away again.

; ------------------------------------------------------------
updatetraffic: push ax
              push bx
              push cx
              push di
              mov cx, [player_step]
              add cx, TRAFFIC_STEP       ; how much closer the cars get
              xor bx, bx
traffic_update_loop:        mov di, bx
              shl di, 1
              sub [car_distance+di], cx
              cmp word [car_distance+di], COLLISION_DISTANCE
              jg traffic_update_next                 ; still far away
              cmp word [car_distance+di], 0
              jl traffic_respawn               ; already behind us
              mov al, [car_lane+bx]
              cmp al, [player_lane]
              jne traffic_update_next                ; close, but in another lane
              call handle_crash              ; same lane: collision!
traffic_respawn:     add word [car_distance+di], TRAFFIC_PERIOD
              call assign_next_lane
traffic_update_next:       inc bx

              cmp bx, CAR_COUNT
              jne traffic_update_loop
              pop di
              pop cx
              pop bx
              pop ax
              ret
;------------------------------------------------------------
; updateresources - the time bar drains by one frame, the fuel bar
; drains while the car is moving (more at higher speed).
; ------------------------------------------------------------
updateresources: push ax
              push bx
              cmp word [time_left], 0
              je resources_fuel
              dec word [time_left]
resources_fuel:       cmp word [crash_timer], 0
              je resources_after_crash_timer
              dec word [crash_timer]
resources_after_crash_timer:    mov ax, [speed]
              cmp ax, 0
              jne resources_use_fuel
              cmp byte [reverse], 0
              je resources_done                  ; standing still uses no fuel
resources_use_fuel:        mov bl, 10
              div bl                    ; al = speed / 10
              xor ah, ah
              inc ax                    ; fuel used this frame
              sub [fuel], ax
              jae resources_done
              mov word [fuel], 0        ; the tank is empty
resources_done:        pop bx
              pop ax
              ret

	  
			  
; ------------------------------------------------------------
; updatescroll - the dashes of the lane lines move with the speed
; ------------------------------------------------------------
updatescroll: push ax
              mov ax, [scroll_accumulator]
              add ax, [speed]
              cmp ax, 100
              jb scroll_store
              sub ax, 100
              inc byte [scroll]         ; one step of the dash pattern
scroll_store:         mov [scroll_accumulator], ax
              pop ax
              ret
