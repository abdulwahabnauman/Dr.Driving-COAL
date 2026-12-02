; ==============================================================
;  state.asm  -  variables shared by the game logic and the drawing code
; ==============================================================
speed:          dw 78                   ; km/h
fuel:           dw 6000                 ; fuel left
player_lane:    db 1                    ; lane of the player: 0 left, 1 middle, 2 right
scroll:         db 0                    ; moves the dashes of the lane lines
layout:         db 1                    ; 1 = original Dr. Driving look, 0 = simple

CAR_COUNT       equ 4                   ; number of traffic cars
car_distance:   dw 20*256, 40*256, 60*256, 80*256    ; distance ahead (1/256 m)
car_lane:       db 1, 0, 2, 1
car_colour:     db COL_BLUE, COL_WHITE, COL_TEAL, COL_RED    ; palette numbers

PARKING_OBJECT_COUNT equ 5              ; number of objects in the parking lot
BAY_START       equ 30*256              ; the bay starts 30 m from the start
BAY_END         equ 38*256              ; ... and ends 38 m from the start
BAY_LANE        equ 1
parking_position:     dw 0              ; position of the car in the parking lot
object_lane:          db 2, 0, 1, 0, 2
object_position:      dw 14*256, 26*256, 40*256, 30*256, 30*256
object_type:          db 0, 1, 0, 2, 2  ; 0 white car, 1 red car, 2 cone
object_colour_table:  db COL_WHITE, COL_RED
sensor_distance:      dw 0xFFFF         ; nearest object ahead (1/256 m)