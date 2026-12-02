[org 0x0100]
jmp start

; ---- graphics engine ----
%include "src/gfx.asm"
%include "src/font.asm"
%include "src/shapes.asm"
%include "src/world.asm"
%include "src/scene_g.asm"
%include "src/cars_g.asm"
%include "src/dash_g.asm"
%include "src/hud_g.asm"
%include "src/gauges_g.asm"
%include "src/parkview_g.asm"
%include "src/render_g.asm"

; TO PLAY SAME GAME IN TEXT MODE REFER
; https://github.com/abdulwahabnauman/Dr.Driving-COAL/releases/tag/bonus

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
%include "src/dial.asm"
%include "src/dash2.asm"
%include "src/render.asm"
%include "src/input.asm"
%include "src/hooks.asm"
%include "src/vehicle.asm"
%include "src/parkview.asm"

start:  
call set_graphics_mode    ; prepare the screen
call installhooks         ; custom keyboard + timer interrupts
menu_again:    
    call showmenu         ; returns ax = 1 highway, 2 parking, 0 exit
    cmp ax, 1
    je play_highway
    cmp ax, 2
    je play_parking
    jmp quit_game
play_highway:    
    call runhighway       ; play the highway level
    jmp menu_again
play_parking:    
    call runparking       ; play the parking level
    jmp menu_again

quit_game: 
call removehooks          ; give the interrupts back to DOS
call restore_text_mode          ; back to normal text mode
mov ax, 0x4c00           
int 0x21
