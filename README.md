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

## Who Did What

### Abdul Wahab Nauman 
| Area | Routines (file) |
|---|---|
| Screen primitives | `clrbuf`, `putcell`, `fillrect`, `present`, `printstr`, `printnum`, `string_length`, `drawsprite`, `setpalette`, `setupvideo` (`video.asm`) |
| Heads-up display | Time bar, distance / score text, steering wheel sprites, level banner (`hud.asm`) |
| Game clock | `timer_isr`, `set_timer_divisor`, `waitframe` (`timer.asm`) |
| Highway level | Pedals, `calculate_step`, lane change, traffic movement and lane pattern, crash, time and fuel drain, 32-bit odometer, distance, score, scrolling lines, end of level, message box (`highway.asm`) |
| Menu and main loop | `showmenu`, `drawmenu`, start / quit (`menu.asm`, `drdriving.asm`) |
| Parking level | `initparking`, `moveparking`, `runparking`, `checkparking`, parking sensor logic (`parking.asm`) |
| Bonus 1 (layout and indicators) | Menu key `L` layout toggle with live layout name (`menu.asm`), turn indicator timer and direction set on each lane change (`highway.asm`) |
| Bonus 2 | Rotating steering wheel: `wheel_left` / `wheel_right` sprites and `drawwheel` reading the live key state (`hud.asm`) |

### Muhammad Huzaifa 
| Area | Routines (file) |
|---|---|
| Scene | Sky and grass, three-lane road, dashed lane lines, camera shift, bonnet, city street (`scene.asm`) |
| Cars | `drawcar`, `drawcone`, `drawtraffic` (`cars.asm`) |
| Dashboard | Speed box, fuel bar (red when low), wheel selection (`dash.asm`) |
| Original layout (Bonus 1) | Dial sprite and needle, speedometer, fuel gauge, lane guide arrows, indicators and hazard, gear box (`dial.asm`, `dash2.asm`) |
| Frame composition | `drawframe`, `drawparkframe` and the layout switch (`render.asm`) |
| Keyboard and interrupts | `keyboard_isr` (held / pressed keys from port 0x60), `installhooks`, `removehooks` (`input.asm`, `hooks.asm`) |
| Car and traffic state | `vehicle.asm` |
| Parking view | Bay with the letter P, parked cars and cones, `row_for_distance`, parking background (`parkview.asm`) |
| Bonus 2 | Steering wheel turns about 20 degrees while Left / Right is held |

## Project Structure

### Root
- `drdriving.asm`: Main program dispatcher, module inclusions, master interrupt/video initialization, and level router.
- `README.md`: Project documentation, controls, build instructions, and game features.
- `.gitignore`: Git rules ignoring binary build artifacts and DOSBox environment files.

### Core system
- `src/common.asm`: Global colour attribute and palette definitions.
- `src/video.asm`: 80x25 text video driver, double buffering (`clrbuf`/`present`), DAC palette loading, and 2D drawing primitives.
- `src/hooks.asm`: Low-level IVT save and restore procedures for INT 8 (Timer) and INT 9 (Keyboard).
- `src/timer.asm`: INT 8 hardware timer ISR and 30 Hz vertical frame-rate synchronization loop.
- `src/input.asm`: INT 9 keyboard ISR with scancode reading and key press/hold state tracking.

### Vehicle and traffic
- `src/vehicle.asm`: Vehicle physics simulation, acceleration, braking, aerodynamic drag, and fixed-point movement math.
- `src/cars.asm`: Traffic car generation, 3D perspective scaling, sprite rendering, and collision bounding-box checks.

### Menu and rendering
- `src/menu.asm`: Main menu interface, interactive card rendering, level selection, and layout toggle.
- `src/scene.asm`: Sky/ground rendering, pseudo-3D perspective road projection, camera lateral shifts, animated lane markers, bonnet geometries, and city skyline (Bonus 1).
- `src/render.asm`: Unified painter's algorithm frame compositor for both SIMPLE and ORIGINAL layouts.

### Dashboard and HUD
- `src/dash.asm`: Classic 4-row simple layout dashboard (digital speed and fuel bar).
- `src/dash2.asm`: Original 5-row dashboard, transmission gear selector, turn indicators, and lane panel (Bonus 1).
- `src/dial.asm`: Analog dial gauge rendering, needle vector calculations, speedometer dial, and fuel gauge (Bonus 1).
- `src/hud.asm`: Top status HUD, level banners, and multi-frame rotating steering wheel (Bonus 2).

### Levels
- `src/highway.asm`: Level 1 Highway game loop, distance tracking, resource consumption, and modal dialogs.
- `src/parking.asm`: Level 2 Parking lot game loop, parking slot alignment, and win/loss condition evaluations.
- `src/parkview.asm`: Parking lot environment, parked obstacles, parking bay markers, and ultrasonic distance sensor bar.
