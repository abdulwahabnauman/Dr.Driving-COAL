# Dr. Driving Lite

| Member | Roll no. |
|---|---|
| Abdul Wahab Nauman | 25L-0616 |
| Muhammad Huzaifa | 25L-0700 |

Status: Graphics Mode 
Build: `nasm drdriving.asm -o drdriving.com`  
Run: `drdriving.com` 
Text mode version: [Release `textmode`](https://github.com/abdulwahabnauman/Dr.Driving-COAL/releases/tag/textmode)  

## Overview
The Graphics Mode update moves the whole game from the 80x25 text screen to **VGA mode 13h (320 x 200 pixels, 256 colours)**. The game rules (highway, parking, menu, keys, bonuses) are unchanged, but everything is now drawn pixel by pixel: a perspective road drawn scanline by scanline, a sky gradient with sun, clouds and hills, a city street with lit windows, detailed cars and cones, round dials with needles, turn signals, a hazard triangle, a gearbox indicator, a steering wheel that turns, and an animated menu with buttons.

## How to Run
1. **Build**: install [NASM](https://www.nasm.us/pub/nasm/releasebuilds/) (also add it to your PATH), then from the project root (the folder containing `drdriving.asm` and `src/`) run:
   ```
   nasm drdriving.asm -o drdriving.com
   ```
2. **Start DOSBox** and mount the project folder:
   ```
   mount c C:\path\to\project
   c:
   ```
3. **Run** the game:
   ```
   drdriving.com
   ```
4. **Play**: in the main menu press **L** to choose the layout, then **1** for Highway Mode or **2** for Parking Mode. Press **Esc** in the menu to exit to DOS.

Notes:
- Build from the project root so NASM can find the `src/` files included by `drdriving.asm`.
- Make sure the folder mounted in DOSBox contains the freshly built `drdriving.com`.
- If the game runs too fast or too slow, set `cycles=auto` in the DOSBox config.
- The game needs a VGA display (DOSBox emulates one). It switches back to the normal text mode when you quit.
- The same game in the old 80x25 text screen is available in the `textmode` release.

## Controls

### Main Menu
- 1: Start Highway Mode (Level 1 - Drive 1000 m)
- 2: Start Parking Mode (Level 2 - Precision parking)
- L: Toggle Dashboard Layout (ORIGINAL / SIMPLE)
- Esc: Exit to DOS

### In-Game Vehicle Controls
- Up Arrow: Accelerate (Highway: 120 km/h max, Parking: 20 km/h max)
- Spacebar: Brake / Stop
- Down Arrow: Reverse (at 0 km/h)
- Left / Right Arrow: Steer / Change lane (triggers turn indicators and steering wheel tilt)
- Esc: Return to Main Menu

## Level Rules & Matrix
| Level | Objective | Speed Cap | Time Limit | Win Condition | Fail / Penalties |
|---|---|---|---|---|---|
| Level 1: Highway | Distance sprint | 120 km/h | 60 sec (1,800 frames) | Reach 1,000 m | Crash (-50 score), Out of fuel, Timeout |
| Level 2: Parking | Precision docking | 20 km/h | 90 sec (2,700 frames) | Stop inside green bay 'P' | Touch any cone/car (instant fail), Out of fuel, Timeout |

## How the Graphics Work
- **Screen**: mode 13h is set with `INT 10h`. Video memory is at `A000:0000` and pixel (x, y) is the byte at `y * 320 + x`. The byte is a colour number, not a colour.
- **Palette**: `set_palette` loads 43 game colours (sky gradient, asphalt, orange bonnet, grass, wall and window colours, ...) into the VGA DAC with `OUT 0x3C8` / `OUT 0x3C9`. Colours are used by name (`COL_ORANGE`, `COL_BLUE`, ...).
- **Back buffer**: all drawing goes to a 64000-byte buffer in the 64 KB segment behind the program (`CS + 0x1000`). `present_screen` copies it to `A000` with one `REP MOVSW`, so the picture never flickers.
- **Text**: the 8x8 ROM font is found with `INT 10h AX=1130h`. `draw_char`, `print_text`, `print_text_big` and `print_number` draw it pixel by pixel.
- **Shapes**: `fill_rect`, Bresenham `draw_line` (also thick lines), and ring / circle tables for the dials and the steering wheel.
- **3D view**: the horizon is at screen row 80. A scanline `dy` pixels below the horizon has lanes `dy` pixels wide, and the centre of lane L is `160 + (L - player_lane) * dy`. A distance (in 1/256 m) is turned into `dy` by `depth_to_dy`.
- **Game loop**: one frame per timer tick (INT 8 at 30 Hz), keys from the raw keyboard handler (INT 9).

## Features Implemented
- Phase 1 - Static screen: time bar, distance and score, 3-lane road with lane lines, traffic, orange bonnet, speed box, fuel bar and steering wheel.
- Phase 2 - Highway level: acceleration, braking, reverse at 0 km/h, lane change, moving traffic, crash penalty, time and fuel drain, level complete at 1,000 m.
- Phase 3 - Menu and parking level: animated menu with buttons, level banner, parking bay with the letter P, parked cars and cones, 3-step parking sensor (green / yellow / red), success and failure messages.
- Bonus 1 - Original Dr. Driving Cockpit Layout:
  - Layout Toggle: Pressing L in the menu switches between SIMPLE and ORIGINAL layouts.
  - Round Dials: Needle drawn with a Bresenham line over a ring, with a centre pivot.
  - Analog Speedometer: 0-200 km/h gauge with needle position and digital speed display.
  - Analog Fuel Gauge: E-F dial with a low-fuel icon that turns red when reserves are critical.
  - Gearbox Indicator: Green D (Drive) or red R (Reverse) box.
  - Turn Indicators & Hazards: Green arrows that light during lane changes with auto-reset timers, and a hazard triangle.
  - Lane Guide Panel: Panel showing all 3 lanes with the active lane lit.
  - City Street: Buildings with lit windows replacing open grass.
  - Original Bonnet: Sloping orange bonnet matching the original mobile game.
- Bonus 2 - Dynamic Steering Wheel Rotation:
  - The wheel turns about 20 degrees while Left or Right is held and returns to the centre when released.
- Graphics extras: sky gradient with sun, clouds and hills, perspective road with animated lane lines, cars seen from behind with shadow, wheels, rear window, bumper, tail lights and number plate, and traffic cones.
- Core Integration:
  - Both layouts and all features work in Level 1 (Highway) and Level 2 (Parking).
  - Synchronized with the 30 Hz timer interrupt (INT 8) and the raw keyboard handler (INT 9).

## Who Did What

### Abdul Wahab Nauman 
| Area | Routines (file) |
|---|---|
| Graphics engine | Mode 13h, palette, back buffer, `clear_screen`, `fill_rect`, `present_screen` (`gfx.asm`) |
| Text | ROM font, `draw_char`, `print_text`, `print_text_big`, `print_number`, centred and shadow text (`font.asm`) |
| Shapes | `draw_line` (Bresenham, thick), ring and circle tables (`shapes.asm`) |
| Heads-up display | Time bar, distance / score, level banner (`hud_g.asm`) |
| Game clock | `timer_isr`, `set_timer_divisor`, `waitframe` (`timer.asm`) |
| Highway level | Pedals, `calculate_step`, lane change, traffic movement and lane pattern, crash, time and fuel drain, 32-bit odometer, distance, score, scrolling lines, end of level, message box (`highway.asm`) |
| Menu and main loop | Animated menu with buttons, layout toggle, start / quit (`menu.asm`, `drdriving.asm`) |
| Parking level | `initparking`, `moveparking`, `runparking`, `checkparking`, `find_nearest_object` (`parking.asm`) |
| Parking view | Bay with P, parked cars and cones, parking sensor (`parkview_g.asm`) |
| Game state | Time, time limit, distance and score variables (`game_state.asm`) |
| Bonus 1 (layout and indicators) | Menu key `L` layout toggle, turn indicator timer and direction set on each lane change (`menu.asm`, `highway.asm`) |
| Graphics conversion | Switch of `highway.asm`, `parking.asm` and `drdriving.asm` to the graphics routines |

### Muhammad Huzaifa 
| Area | Routines (file) |
|---|---|
| World geometry | Perspective maths, `depth_to_dy`, lane columns (`world.asm`) |
| Scene | Sky gradient, sun, clouds, hills, scanline road, dashed lane lines, camera shift, city street (`scene_g.asm`) |
| Cars | Car with wheels, rear window, tail lights and number plate, traffic cones, traffic drawing (`cars_g.asm`) |
| Dashboard | Orange bonnet, speed box, fuel bar (`dash_g.asm`) |
| Original layout (Bonus 1) | Round dials, speedometer, fuel gauge, turn indicators, hazard triangle, gear box, lane panel (`gauges_g.asm`) |
| Steering wheel (Bonus 2) | Wheel that turns about 20 degrees with Left / Right (`gauges_g.asm`) |
| Frame composition | `draw_highway_frame`, `draw_parking_frame` and the layout switch (`render_g.asm`) |
| Keyboard and interrupts | `keyboard_isr` (held / pressed keys from port 0x60), `installhooks`, `removehooks` (`input.asm`, `hooks.asm`) |
| Car and traffic state | Vehicle physics and shared traffic variables (`vehicle.asm`, `state.asm`) |

## Project Structure

### Root
- `drdriving.asm`: Main program dispatcher, module inclusions, graphics mode and interrupt initialization, and level router.
- `README.md`: Project documentation, controls, build instructions, and game features.
- `Context.md`: Project context for AI assistants.
- `.gitignore`: Git rules ignoring binary build artifacts and DOSBox environment files.

### Graphics engine
- `src/gfx.asm`: VGA mode 13h, 43-colour palette through the DAC, 64000-byte back buffer, `fill_rect`, `present_screen`.
- `src/font.asm`: Text drawing with the BIOS 8x8 ROM font (normal, big, centred, shadow, numbers).
- `src/shapes.asm`: Bresenham lines, thick lines, ring and circle tables.
- `src/world.asm`: Perspective geometry: horizon, `depth_to_dy`, lane columns.

### Core system
- `src/hooks.asm`: Low-level IVT save and restore procedures for INT 8 (Timer) and INT 9 (Keyboard).
- `src/timer.asm`: INT 8 hardware timer ISR and 30 Hz frame-rate synchronization loop.
- `src/input.asm`: INT 9 keyboard ISR with scancode reading and key press/hold state tracking.
- `src/state.asm`: Shared variables: speed, fuel, player lane, layout, traffic cars and parking objects.
- `src/game_state.asm`: Time, time limit, distance and score variables.

### Vehicle and traffic
- `src/vehicle.asm`: Vehicle physics, acceleration, braking, traffic movement, and fixed-point movement math.
- `src/cars_g.asm`: Traffic cars and cones drawn as fractions of the scanline width, so one routine draws any distance.

### Menu and rendering
- `src/menu.asm`: Animated main menu with buttons, level selection, and layout toggle.
- `src/scene_g.asm`: Sky gradient, sun, clouds, hills, scanline perspective road, animated lane markers, and city street (Bonus 1).
- `src/render_g.asm`: Frame compositor for both SIMPLE and ORIGINAL layouts, in both levels.

### Dashboard and HUD
- `src/dash_g.asm`: Orange bonnet, speed box and fuel bar of the SIMPLE layout.
- `src/gauges_g.asm`: Round dials, speedometer, fuel gauge, turn indicators, hazard triangle, gear box, lane panel, and the turning steering wheel (Bonus 1 and 2).
- `src/hud_g.asm`: Top status HUD (time bar, distance, score) and level banners.

### Levels
- `src/highway.asm`: Level 1 Highway game loop, distance tracking, resource consumption, and modal dialogs.
- `src/parking.asm`: Level 2 Parking game loop, parking slot checks, win/loss conditions, and nearest-object search for the sensor.
- `src/parkview_g.asm`: Parking lot environment, parked cars, cones, bay with P, and the parking sensor bar.
