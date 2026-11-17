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
	call drawwheel            ; steering wheel
    ret