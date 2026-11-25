; =======================================================================
;  render.asm  -  puts the layers of one picture together
;  The layers are drawn from the back to the front (painter's algorithm)
; =======================================================================

; -----------------------------
; drawframe - the highway view
; -----------------------------
drawframe:
    mov ax, 0x0020            ; black spaces
    push ax
    call clrbuf
	call drawbg               ; sky and grass
	call drawroad             ; road with lane lines
	call drawtraffic          ; the other cars
	call drawbonnet           ; orange bonnet
    call drawdash             ; black dashboard
	call drawhud              ; distance, score, time bar
    call drawbanner           ; level name at the top
	call drawwheel            ; steering wheel
    ret
; ---------------------------------
; drawparkframe - the parking view
; ---------------------------------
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
    ret
