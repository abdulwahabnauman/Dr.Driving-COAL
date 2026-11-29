# Dr. Driving Lite

| Member | Roll no. |
|---|---|
| Abdul Wahab Nauman | 25L-0616 |
| Muhammad Huzaifa | 25L-0700 |

Status: Phase 3 complete (Tag: phase3)  
Build: `nasm drdriving.asm -o drdriving.com`    
Run: `drdriving.com` 

## Overview
Phase 3 expands the game with an interactive Start Menu and introduces Level 2: Precision Parking with an ultrasonic proximity radar. The main program loops continuously, returning to the menu after each level is completed, failed, or exited.

## Controls

### Main Menu
- 1: Start Highway Mode (Level 1 - Drive 1000 m)
- 2: Start Parking Mode (Level 2 - Precision parking)
- Esc: Exit to DOS

### In-Game Vehicle Controls
- Up Arrow: Accelerate (Highway: 120 km/h max, Parking: 20 km/h max)
- Spacebar: Brake / Stop
- Down Arrow: Reverse (at 0 km/h)
- Left / Right Arrow: Steer / Change lane
- Esc: Return to Main Menu

## Level Rules & Matrix
| Level | Objective | Speed Cap | Time Limit | Win Condition | Fail / Penalties |
|---|---|---|---|---|---|
| Level 1: Highway | Distance sprint | 120 km/h | 60 sec (1,800 frames) | Reach 1,000 m | Crash (-50 score), Out of fuel, Timeout |
| Level 2: Parking | Precision docking | 20 km/h | 90 sec (2,700 frames) | Stop inside green bay 'P' | Touch any cone/car (instant fail), Out of fuel, Timeout |

## Features Implemented
- Interactive Start Menu:
  - Mode selection (`1` Highway, `2` Parking, `Esc` Exit) and key control legends.
  - State loop: returning to the menu automatically upon win, loss, or user escape.
- Level 2 - Precision Parking Mode:
  - Custom parking lot environment: tarmac asphalt, boundary hedges, parked cars, traffic cones, and target green parking bay marked with letter "P".
  - Low-speed manoeuvring with forward and full reverse gear physics (speed capped at 20 km/h).
  - Ultrasonic Parking Sensor: Real-time proximity radar displaying distance in tenths of a meter (`SENSOR 0.8 m`) and an 8-stage color warning bar (3 green, 3 yellow, 2 red).
  - Touch Detection & Parking Validation: Contact with any obstacle fails the run ("YOU TOUCHED AN OBJECT!"), while stopping inside the green bay triggers victory ("PARKED SUCCESSFULLY!").
  - 90-second level time limit and fuel tracking.

## Project Structure
- `drdriving.asm`: Main program dispatcher, interrupt lifecycle, and level router.
- `src/menu.asm`: Main menu interface and level selection.
- `src/parking.asm`: Level 2 Parking game loop and outcome checks.
- `src/parkview.asm`: Parking lot scene, obstacles, and ultrasonic sensor bar.
- `src/highway.asm`: Level 1 Highway game loop and logic.
- `src/vehicle.asm`: Acceleration, braking, friction drag, and movement math.
- `src/scene.asm`: 3-lane road perspective and scrolling lane lines.
- `src/cars.asm`: Autonomous traffic cars and vehicle rendering.
- `src/dash.asm`: Bonnet, dashboard, speed container, and fuel bar.
- `src/hud.asm`: Top HUD, score, distance, and time bar.
- `src/render.asm`: Frame assembly pipeline for highway and parking views.
- `src/timer.asm`: INT 8 timer ISR and 30 Hz frame sync loop.
- `src/input.asm`: INT 9 keyboard ISR and key status tables.
- `src/hooks.asm`: IVT save and restore procedures.
- `src/video.asm`: 80x25 text video driver, DAC palette, and drawing primitives.
