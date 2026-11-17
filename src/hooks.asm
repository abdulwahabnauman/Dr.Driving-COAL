; ---- data of this module ----
TIMER_DIVISOR        equ 39772                 ; 1193180 / 39772 = 30 ticks per second

old_keyboard_vector:        dd 0                      ; original INT 9 vector
old_timer_vector:     dd 0                      ; original INT 8 vector

; ==============================================================
;  hooks.asm  -  install and remove the interrupt handlers
;
;  Chapter 8.2 / 9.2: an interrupt vector is a far pointer stored at
;  address n*4 (offset) and n*4+2 (segment) in the first kilobyte of
;  memory.  We save the old vector, write ours, and restore the old one
;  before the program ends (Example 9.5), otherwise the computer would
;  jump into freed memory after the program exits.
; ==============================================================

installhooks: push ax
              push cx
              push es
              xor ax, ax
              mov es, ax                ; es -> interrupt vector table
              mov ax, [es:9*4]
              mov [old_keyboard_vector], ax           ; save old keyboard vector
              mov ax, [es:9*4+2]
              mov [old_keyboard_vector+2], ax
              mov ax, [es:8*4]
              mov [old_timer_vector], ax        ; save old timer vector
              mov ax, [es:8*4+2]
              mov [old_timer_vector+2], ax
              cli                       ; no interrupt while vectors are half changed
              mov word [es:9*4], keyboard_isr
              mov [es:9*4+2], cs
              mov word [es:8*4], timer_isr
              mov [es:8*4+2], cs
              sti
              mov ax, TIMER_DIVISOR
              call set_timer_divisor               ; 30 ticks per second
              pop es
              pop cx
              pop ax
              ret

removehooks:  push ax
              push es
              xor ax, ax
              call set_timer_divisor               ; divisor 0 = back to 18.2 ticks/s
              mov es, ax                ; es -> interrupt vector table (ax = 0)
              cli
              mov ax, [old_keyboard_vector]
              mov [es:9*4], ax
              mov ax, [old_keyboard_vector+2]
              mov [es:9*4+2], ax
              mov ax, [old_timer_vector]
              mov [es:8*4], ax
              mov ax, [old_timer_vector+2]
              mov [es:8*4+2], ax
              sti
              pop es
              pop ax
              ret