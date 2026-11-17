; ---- data of this module ----
KEY_COUNT         equ 10
key_scancodes:     db 0x48, 0x50, 0x4B, 0x4D, 0x39, 0x01, 0x02, 0x03, 0x1C, 0x26
key_is_down:     times KEY_COUNT db 0          ; 1 while the key is held down
key_was_pressed:     times KEY_COUNT db 0          ; set to 1 by the ISR when a key goes down


;  input.asm  -  keyboard interrupt service routine
;
;  Chapter 9.1/9.2: a key press raises IRQ 1 which arrives as INT 9.  The
;  scan code of the key is read from port 0x60; the most significant bit
;  is 0 for "key pressed" and 1 for "key released".
;
;  BIOS INT 16h only reports key PRESSES, but a game must know when a key
;  is held and when it is let go, so we hook INT 9 ourselves.  For every
;  key of key_scancodes the ISR keeps two bytes:
;      key_is_down[k] = 1 while the key is down
;      key_was_pressed[k] = 1 once when it goes down (the game clears it)


keyboard_isr:        push ax
              push bx
              push cx
              push di
              push es
              push cs
              pop es                    ; es = our segment, for SCASB
              in al, 0x60               ; read the scan code
              mov bl, 1                 ; assume "pressed"
              test al, 0x80
              jz key_number_ready
              xor bl, bl                ; bit 7 set: the key was released
key_number_ready:      and al, 0x7F              ; key number without the release bit
              mov di, key_scancodes
              mov cx, KEY_COUNT
              cld
              repne scasb               ; is it one of our keys?
              jne keyboard_isr_done                ; no, ignore it
              sub di, key_scancodes+1        ; di = index of the key
              cmp bl, 0
              je key_store_state                ; a release never makes an event
              cmp byte [cs:key_is_down+di], 0
              jne key_store_state               ; already down: keyboard auto-repeat
              mov byte [cs:key_was_pressed+di], 1
key_store_state:      mov [cs:key_is_down+di], bl
keyboard_isr_done:       mov al, 0x20
              out 0x20, al              ; end of interrupt to the PIC
              pop es
              pop di
              pop cx
              pop bx
              pop ax
              iret
