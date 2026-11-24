[org 0x0100]
jmp start

; ---- engine modules ----
%include "src/common.asm"
%include "src/video.asm"
%include "src/hud.asm"
%include "src/timer.asm"
%include "src/highway.asm"
%include "src/menu.asm"
%include "src/parking.asm"

; ---- graphics and vehicle modules ----
%include "src/scene.asm"
%include "src/cars.asm"
%include "src/dash.asm"
%include "src/render.asm"
%include "src/input.asm"
%include "src/hooks.asm"
%include "src/vehicle.asm"


start:  
call setupvideo           ; prepare the screen
call installhooks         ; custom keyboard + timer interrupts
call runhighway           ; play the highway level
call removehooks          ; give the interrupts back to DOS
call restoretext          ; back to normal text mode

mov ax, 0x4c00           
int 0x21
