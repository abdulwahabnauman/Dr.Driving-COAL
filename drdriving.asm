[org 0x0100]
jmp start

; ---- engine modules ----
%include "src/common.asm"
%include "src/video.asm"
%include "src/hud.asm"
%include "src/timer.asm"

; ---- graphics and vehicle modules ----
%include "src/scene.asm"
%include "src/cars.asm"
%include "src/dash.asm"
%include "src/render.asm"
%include "src/input.asm"
%include "src/hooks.asm"


start:  
call setupvideo           ; prepare the screen
call drawframe            ; build the picture in the back buffer
call present              ; copy it to video memory
mov ah, 0                 ; BIOS keyboard service ah = 0
int 0x16                  ; wait for any key
call restoretext          ; back to normal text mode

mov ax, 0x4c00           
int 0x21
