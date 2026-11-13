[org 0x0100]
jmp start

; ---- engine modules ----
%include "src/common.asm"
%include "src/video.asm"

; ---- graphics and vehicle modules ----

start:        mov ax, 0x4c00           
              int 0x21
