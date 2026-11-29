# Dr. Driving Lite

| Member | Roll no. |
|---|---|
| Abdul Wahab Nauman | 25L-0616 |
| Muhammad Huzaifa | 25L-0700 |

Status: Bonus Phase complete (Tag: bonus)  
Build: `nasm drdriving.asm -o drdriving.com`  
Run: `drdriving.com` 

## Overview
The Bonus Phase introduces an authentic recreation of the original Dr. Driving mobile title into the game. It adds dual dashboard layout switching, analog gauges with mathematical needle rendering, gearbox indicators, turn signals with automatic timers, hazard warnings, overhead lane guides, city street skyline, and dynamic steering wheel rotation responding to keyboard input.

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

## Features Implemented
- Bonus 1 - Original Dr. Driving Cockpit Layout:
  - Layout Toggle: Pressing L in the menu switches between modern (SIMPLE) and authentic mobile (ORIGINAL) layouts.
  - Analog Dial Engine: Geometric needle renderer supporting 9 radial angles with a center pivot.
  - Analog Speedometer: 0-200 km/h gauge with calculated needle position and digital speed display.
  - Analog Fuel Gauge: E-F dial with active low-fuel icon that turns red when reserves are critical.
  - Gearbox Indicator: Automatic transmission selector showing green D (Drive) or red R (Reverse) alongside a status dot panel.
  - Turn Indicators & Hazards: Green arrow indicators that flash during lane changes with auto-reset timers, and a hazard warning icon.
  - Lane Guide Panel: Overhead panel showing all 3 lanes with the active lane illuminated.
  - City Skyline: Urban street background with building silhouettes replacing open grass.
  - Original Bonnet: Sloping 3-row orange bonnet matching the original mobile game.
- Bonus 2 - Dynamic Steering Wheel Rotation:
  - 3 custom ASCII wheel sprites: straight, left tilt (~20 deg), and right tilt (~20 deg).
  - Rotates dynamically while holding Left or Right arrow keys and returns to center upon release.
- Core Integration:
  - Both layouts and features fully functional across Level 1 (Highway) and Level 2 (Parking).
  - Synchronized with 30 Hz timer interrupt (INT 8) and raw keyboard handler (INT 9).

## Project Structure
- `drdriving.asm`: Main program dispatcher, interrupt lifecycle, and level router.
- `src/dash2.asm`: Original 5-row dashboard, speedometer, gearbox, and lane panel (Bonus 1).
- `src/dial.asm`: Analog dial drawing, needle vector math, fuel gauge, and turn indicators (Bonus 1).
- `src/hud.asm`: Top HUD, banners, and multi-frame rotating steering wheel (Bonus 2).
- `src/menu.asm`: Main menu interface, key handling, and layout toggle.
- `src/scene.asm`: Highway road, scrolling, and city street skyline (Bonus 1).
- `src/render.asm`: Unified frame compositor for both SIMPLE and ORIGINAL layouts.
- `src/highway.asm`: Level 1 Highway game loop and logic.
- `src/parking.asm`: Level 2 Parking game loop and outcome checks.
- `src/parkview.asm`: Parking lot scene, obstacles, and ultrasonic sensor bar.
- `src/vehicle.asm`: Acceleration, braking, friction drag, and movement math.
- `src/timer.asm`: INT 8 timer ISR and 30 Hz frame sync loop.
- `src/input.asm`: INT 9 keyboard ISR and key status tables.
- `src/hooks.asm`: IVT save and restore procedures.
- `src/video.asm`: 80x25 text video driver, DAC palette, and drawing primitives.
