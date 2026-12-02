; ==============================================================
;  game_state.asm  -  time, distance and score
; ==============================================================
TIME_LIMIT_FRAMES   equ 1800            ; 60 seconds at 30 frames per second
time_left:      dw 1000                 ; frames left
time_max:       dw TIME_LIMIT_FRAMES    ; value that fills the time bar
meters:         dw 420                  ; distance driven in metres
score:          dw 4700