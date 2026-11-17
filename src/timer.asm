; ================================================================================
;  timer.asm  -  the game clock
;
;  The 8254 timer chip divides its 1.19318 MHz input clock by a 16-bit divisor
;  then sends the result to IRQ 0 (INT 8)
;  Default divisor 0 (= 65536) gives 18.2 ticks per second
;  Our divisor 39772 gives 30 ticks per second
;
;  At each tick the ISR sets 'tick_flag', then game loop draws one frame per tick
;  so the game runs at the same speed on every computer
; =================================================================================

; ---- data ----
tick_count:    dw 0                      ; counts timer interrupts
tick_flag:     db 0                      ; 1 = new frame's start indication

timer_isr:     
    push ax
    inc word [cs:tick_count]     ; running tick count
    mov byte [cs:tick_flag], 1   ; set indication for next frame
    mov al, 0x20                 ; end of interrupt to the PIC
    out 0x20, al                 ; without it no further timer interrupt will arrive
    pop ax                          
    iret

; -----------------------------------------------------------
; set_timer_divisor - load a new divisor into the timer chip     
; -----------------------------------------------------------
set_timer_divisor:    ; "command door" = 0x43, "data door" = 0x40
    push ax
    mov al, 0x36              ; tell the chip before sending a number,
                              ; low byte first, then high byte
    out 0x43, al              
    pop ax
    out 0x40, al              ; low byte of the divisor
    mov al, ah
    out 0x40, al              ; high byte of the divisor
    ret

; ------------------------------------------------------------
; waitframe - wait until the timer ISR announces the next tick
; ------------------------------------------------------------
waitframe:    
    cmp byte [tick_flag], 0
    je waitframe
    mov byte [tick_flag], 0
    ret