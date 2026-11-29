; =======================================================================
;  render.asm  -  puts the layers of one picture together
;  The layers are drawn from the back to the front (painter's algorithm)
; ==============================================================

; drawframe - the highway view, simple or original layout (Bonus 1)
drawframe:
              mov ax, 0x0020          ; black spaces
              push ax
              call clrbuf
              cmp byte [layout], 0
              jne frame_original_layout
              call drawbg               ; simple: sky and grass
              jmp frame_road
frame_original_layout:       call drawcity             ; original: street with buildings
frame_road:       call drawroad             ; road with lane lines
              call drawtraffic          ; the other cars
              call drawbonnet           ; orange bonnet
              call drawdash             ; dashboard (simple or dials)
              call drawhud              ; distance, score, time bar
              call drawbanner           ; level name at the top
              call drawwheel            ; steering wheel
              cmp byte [layout], 0
              je frame_done
              call drawlanepanel        ; lane guide arrows
frame_done:       ret

; drawparkframe - the parking view (simple or original layout)
drawparkframe:
              mov ax, 0x0020
              push ax
    call clrbuf
    call drawparkbg           ; sky, hedge and asphalt
    call drawroad             ; lane lines of the lot
    call drawbay              ; the green bay with the letter P
    call drawparkobjs         ; parked cars and cones
	call drawsensor           ; parking sensor bar
    call drawbonnet
    call drawdash
    call drawhud
              call drawbanner           ; "PARKING - LEVEL 2"
              call drawwheel
              cmp byte [layout], 0
              je park_frame_done
              call drawlanepanel        ; lane guide arrows
park_frame_done:       ret
