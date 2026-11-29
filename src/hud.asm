; =========================================================================
;  hud.asm - time bar, distance / score text, steering wheel, level banner
; =========================================================================

; ---- data ----
TIME_LIMIT_FRAMES  equ 1800                  ; 60 seconds at 30 frames per second
time_left:         dw 1000   ; test 1800     ; frames left
time_max:          dw TIME_LIMIT_FRAMES      ; value that fills the time bar
meters:            dw 420    ; test 0        ; distance driven in metres
score:             dw 4700   ; test 0
msg_time_label:    db 'Time', 0
msg_distance:      db 'DIST ', 0
msg_of_max:        db ' / 1000 m', 0
msg_score:         db 'SCORE ', 0
msg_crash:         db ' CRASH!  -50 ', 0

wheel_straight:    db 20, 10
        db '......kkkkyykk......'
        db '...kkkkk....kkkkk...'
        db '.kkkk..........kkkk.'
        db 'kkk..............kkk'
        db 'kkkGGGGGwwwwGGGGGkkk'
        db 'kkkGGGGGwwwwGGGGGkkk'
        db 'kkk......GG......kkk'
        db '.kkkk....GG....kkkk.'
        db '...kkkkk.GG.kkkkk...'
        db '......kkkkkkkk......'

; the wheel turn 20 degrees to the left and right 
wheel_left:  db 20, 10
        db '......kyykkkkk......'
        db '...kkkkk....kkkkk...'
        db '.kkkk..........kkkk.'
        db 'kkk...........GGGkkk'
        db 'kkk.....wwwwGGGGGkkk'
        db 'kkkGGGGGwwww.....kkk'
        db 'kkkGGG....GG.....kkk'
        db '.kkkk.....GGG..kkkk.'
        db '...kkkkk...Gkkkkkk...'
        db '......kkkkkkkk......'
wheel_right:  db 20, 10
        db '......kkkkkkyy......'
        db '...kkkkk....kkkkk...'
        db '.kkkk..........kkkk.'
        db 'kkkGGG...........kkk'
        db 'kkkGGGGGwwww.....kkk'
        db 'kkk.....wwwwGGGGGkkk'
        db 'kkk.....GG....GGGkkk'
        db '.kkkk..GGG.....kkkk.'
        db '...kkkkkG...kkkkk...'
        db '......kkkkkkkk......'

msg_banner_highway:     db ' HIGHWAY ', 0x07, ' LEVEL 1 ', 0
msg_banner_parking:     db ' PARKING ', 0x07, ' LEVEL 2 ', 0
; ------------------------------------------------------------------------------------------------
; drawtimebar - vertical bar on the left of screen
; The track is black, the red part grows from the bottom and has (time_left * 16 / time_max) rows
; ------------------------------------------------------------------------------------------------
drawtimebar:  
    push ax
    push bx
    push cx
    push dx
    mov ax, 0                 ; x
    push ax
    mov ax, 1                 ; y
    push ax
    mov ax, 0x3F              ; attribute
    push ax
    mov ax, msg_time_label
    push ax
    call printstr             ; print the label "Time"
    mov ax, 1                 ; x
    push ax
    mov ax, 2                 ; y
    push ax
    mov ax, 2                 ; width
    push ax
    mov ax, 16                ; height
    push ax
    mov ax, BLACK             ; attribute
    push ax
    call fillrect             ; the black track
    mov ax, [time_left]       ; frames left
    mov bx, 16
    mul bx                    ; dx:ax = time_left * 16
    div word [time_max]       ; ax = rows to fill 
    mov cx, ax                ; cx = rows of red
    mov bx, 18                ; total possible red bar cells
    sub bx, cx                ; bx = first row of the red part
    mov ax, 1
    push ax
    push bx
    mov ax, 2
    push ax
    push cx
    mov ax, REDBG
    push ax
    call fillrect
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; -------------------------------------------------------------
; drawhud - distance, score and time bar and the CRASH message
; -------------------------------------------------------------
drawhud:      
    push ax
    cmp byte [level], 1
    jne hud_score               ; the parking level has no distance
    mov ax, 6
    push ax
    mov ax, 0
    push ax
    mov ax, 0x3F            ; white on sky blue
    push ax
    mov ax, msg_distance
    push ax
    call printstr
    mov ax, 11
    push ax
    mov ax, 0
    push ax
    mov ax, 0x3F
    push ax
    push word [meters]
    mov ax, 4
    push ax
    call printnum
    mov ax, 15
    push ax
    mov ax, 0
    push ax
    mov ax, 0x3F
    push ax
    mov ax, msg_of_max
    push ax
    call printstr
hud_score:
    mov ax, 6
    push ax
    mov ax, 1
    push ax
    mov ax, 0x3E            ; yellow on sky blue
    push ax
    mov ax, msg_score
    push ax
    call printstr
    mov ax, 12
    push ax
    mov ax, 1
    push ax
    mov ax, 0x3E
    push ax
    push word [score]
    mov ax, 5
    push ax
    call printnum
    call drawtimebar
    cmp word [crash_timer], 0
    je hud_no_crash
    mov ax, 33
    push ax
    mov ax, 11
    push ax
    mov ax, 0x4F            ; white on red
    push ax
    mov ax, msg_crash
    push ax
    call printstr
hud_no_crash:    
    pop ax
    ret

; ---------------------------------------------------
; drawwheel - the wheel turns about 20 degrees while
; Left or Right is held then goes straight again 
; ---------------------------------------------------
drawwheel:    
    push ax
    push bx
    mov bx, wheel_straight
    cmp byte [key_is_down+K_LEFT], 0
    je wheel_check_right
    mov bx, wheel_left
    jmp wheel_draw
wheel_check_right:          
    cmp byte [key_is_down+K_RIGHT], 0
    je wheel_draw
    mov bx, wheel_right
wheel_draw:
    mov ax, 60
    push ax
    mov ax, 15
    push ax
    push bx
    call drawsprite
    pop bx
    pop ax
    ret

; -------------------------------------------------------
; drawbanner - black pill with the level name at the top
; -------------------------------------------------------
drawbanner:   
    push ax
    push bx
    mov bx, msg_banner_parking
    cmp byte [level], 2
    je banner_text_chosen
    mov bx, msg_banner_highway
banner_text_chosen:
    mov ax, 30
    push ax
    mov ax, 0
    push ax
    mov ax, 0x0F
    push ax
    push bx
    call printstr
    pop bx
    pop ax
    ret