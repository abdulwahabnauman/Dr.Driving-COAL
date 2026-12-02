; ==============================================================
;  render_g.asm  -  puts the layers of one picture together
;  The layers are drawn from the back to the front (painter's algorithm).
; ==============================================================

; ------------------------------------------------------------
; draw_highway_frame - the highway view (simple or original layout)
; ------------------------------------------------------------
draw_highway_frame:
              mov byte [road_style], 0  ; grass at both sides ...
              cmp byte [layout], 0
              je highway_style_ready
              mov byte [road_style], 1  ; ... or pavement in the city
highway_style_ready:
              call draw_sky
              cmp byte [layout], 0
              je highway_no_city
              call draw_city_walls      ; original layout: buildings
highway_no_city:
              call draw_road
              call draw_traffic_g
              call draw_bonnet
              cmp byte [layout], 0
              jne highway_dash_original
              call draw_dash_simple
              jmp highway_dash_done
highway_dash_original:
              call draw_dash_original
highway_dash_done:
              call draw_hud_g
              call draw_banner_g
              call draw_wheel
              cmp byte [layout], 0
              je highway_frame_done
              call draw_lane_panel
highway_frame_done:
              ret

; ------------------------------------------------------------
; draw_parking_frame - the parking view
; ------------------------------------------------------------
draw_parking_frame:
              mov byte [road_style], 2  ; asphalt car park
              call draw_parking_background
              call draw_road            ; lane lines of the lot
              call draw_bay
              call draw_parking_objects
              call draw_sensor_g
              call draw_bonnet
              cmp byte [layout], 0
              jne parking_dash_original
              call draw_dash_simple
              jmp parking_dash_done
parking_dash_original:
              call draw_dash_original
parking_dash_done:
              call draw_hud_g
              call draw_banner_g
              call draw_wheel
              cmp byte [layout], 0
              je parking_frame_done
              call draw_lane_panel
parking_frame_done:
              ret