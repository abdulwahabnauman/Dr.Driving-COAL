# Dr. Driving Lite

| Member | Roll no. |
|---|---|
| Abdul Wahab Nauman | 25L-0616 |
| Muhammad Huzaifa | 25L-0700 |

Status: Phase 2 complete (Tag: phase2)  
Build: `nasm drdriving.asm -o drdriving.com`  
Run: `drdriving.com` 

## Overview
Phase 2 transforms the static graphics engine into an interactive real-time highway driving game. It introduces custom low-level interrupt handlers for frame timing and non-blocking multi-key input, vehicle physics, animated road scrolling, dynamic traffic AI, collision detection, and resource management.

## Controls
- Up Arrow: Accelerate (up to 120 km/h)
- Spacebar: Brake / Stop
- Down Arrow: Reverse (operable at 0 km/h)
- Left / Right Arrow: Change lane (3-lane road)
- Esc: Exit game and return to DOS

## Level Rules & Matrix
| Level | Objective | Speed Cap | Time Limit | Win Condition | Fail / Penalties |
|---|---|---|---|---|---|
| Level 1: Highway | Distance sprint | 120 km/h | 60 sec (1,800 frames) | Reach 1,000 m | Crash (-50 score), Out of fuel, Timeout |

## Features Implemented
- Hardware Interrupt Service Routines (ISRs):
  - INT 8 (PIT 8254 Timer): Reprogrammed Channel 0 divisor for a stable ~30 Hz tick rate, providing frame synchronization via `waitframe`.
  - INT 9 (Keyboard Controller): Intercepts port 0x60 make/break scan codes, maintaining held (`key_is_down`) and pressed (`key_was_pressed`) state arrays for simultaneous multi-key input.
  - Safe Hook Management: Intercepts and cleanly restores original IVT vectors on program exit.
- Vehicle Physics:
  - Responsive throttle acceleration, strong braking, natural road friction coasting, and reverse gear.
  - Fixed-point 1/256-meter step calculation for velocity accumulation.
- Road Animation & Traffic AI:
  - Downward road dash animation synchronized with vehicle speed (`updatescroll`).
  - Autonomous multi-car traffic advancing across lanes and cycling patterns.
- Gameplay & Resource Management:
  - Collision detection between player and traffic: -50 score penalty and visual CRASH message.
  - 32-bit odometer tracking distance traveled in meters.
  - Fuel consumption with dynamic warning color (bar turns red when fuel drops below 3,000 units).
  - Countdown time limit.
  - End-of-level evaluation (1,000 m target victory, fuel exhaustion, or timeout) with modal dialog boxes.

## Project Structure
- `drdriving.asm`: Main program lifecycle with interrupt hook management.
- `src/timer.asm`: INT 8 timer ISR and 30 Hz frame sync loop.
- `src/input.asm`: INT 9 keyboard ISR and key status tables.
- `src/hooks.asm`: IVT save and restore procedures.
- `src/vehicle.asm`: Acceleration, braking, friction drag, and movement math.
- `src/highway.asm`: Highway game loop, collision detection, and dialog boxes.
- `src/video.asm`, `src/scene.asm`, `src/cars.asm`, `src/dash.asm`, `src/hud.asm`, `src/render.asm`: Core graphics, road scrolling, traffic, and HUD modules.
