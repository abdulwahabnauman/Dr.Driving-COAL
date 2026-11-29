# Dr. Driving Lite

| Member | Roll no. |
|---|---|
| Abdul Wahab Nauman | 25L-0616 |
| Muhammad Huzaifa | 25L-0700 |

Status: Phase 1 complete (Tag: phase1)  
Build: `nasm drdriving.asm -o drdriving.com`   
Run: `drdriving.com`

## Overview
Phase 1 implements the core display subsystem and static scene renderer for Dr. Driving Lite in x86 16-bit real mode. The program initializes the screen, constructs the entire driving cockpit and roadway in an off-screen buffer, transfers the completed frame to video memory, and waits for a keystroke before safely exiting to DOS.

## Features Implemented
- Video Subsystem: 80x25 text mode (0x03) with blinking disabled (0x1003) to enable all 16 solid background colors.
- Custom VGA Palette: Direct DAC programming through I/O ports 0x3C8 and 0x3C9 for Dr. Driving colors (sky blue, asphalt grey, grass green, bonnet orange, car blue).
- Double Buffering: 4,000-byte off-screen back buffer blitted directly to video memory at segment 0xB800 via fast `rep movsw`.
- Road & Scene Geometry: 3-lane perspective roadway with outer edge lines, dashed lane dividers, roadside grass, and horizon.
- Vehicle Cockpit: First-person perspective showing the orange bonnet, black dashboard, speed display container, and fuel bar.
- Sprite System: ASCII character-cell sprite engine with color mapping table and classic steering wheel sprite.
- Static HUD: Top status bar displaying distance, score, and vertical time bar.
- Drawing Primitives: Subroutines for cell placement, rectangle fills, string printing, and decimal number rendering.

## Project Structure
- `drdriving.asm`: Main program entry point and lifecycle control.
- `src/common.asm`: Global constants and color definitions.
- `src/video.asm`: Video initialization, palette programming, double buffer, and drawing primitives.
- `src/scene.asm`: Road perspective calculations and background drawing.
- `src/cars.asm`: Car sprite definitions and static traffic placement.
- `src/dash.asm`: Bonnet and dashboard rendering routines.
- `src/hud.asm`: Top HUD and steering wheel drawing.
- `src/render.asm`: Painter's algorithm frame assembly pipeline.
