; ==============================================================
;  vehicle.asm - the car itself: pedals, step per frame, traffic, time and fuel, scrolling
; ==============================================================
K_UP          equ 0                     ; index of the key in key_scancodes
K_DOWN        equ 1
K_SPACE       equ 4
REVERSE_STEP       equ 11                    ; reverse speed (1/256 m per frame)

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
