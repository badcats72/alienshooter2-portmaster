# Alien Shooter 2: Reloaded — recompiled port

The GOG Windows game, statically recompiled from x86 to ARM64 (pcrecomp, NFSU2 recomp runtime), with
its Direct3D 9 drawn through OpenGL ES 2 on the Mali GPU. Made for the Anbernic RG34XX-SP on Knulli.

## Installation

Copy the contents of the GOG game folder (`AlienShooter.exe`, `*.res`, `Vid/`, `Sound/`, ...) into
`ports/alienshooter2/gamedata/`.

## Controls

| Pad | Game |
|---|---|
| D-pad / left stick | move (Z Q S D) |
| right stick | in game: aim (twin-stick, around the player); menus: mouse pointer |
| R2 / L2 | left click (fire) / right click |
| A / B | Space / Enter |
| X / Y | R (reload) / I (inventory) |
| L1 / R1 | mouse wheel down / up (weapon change) |
| L3 | F (flashlight) |
| R3 | virtual keyboard (profile names), with the mouse speed bar above it (up from the top row, then left / right) |
| Start | Escape (game menu) |
| Select + Start | quit |
| L2 + R2, or Select + R3 | FPS counter on/off |
| Select + R1 | screenshot (`screenshot_N.ppm` in this folder) |

In the game's options: graphics LOW, shaders off.

## Files

- `log.txt` / `log.prev.txt`: this run's and the previous run's log.
- `mem.txt`: memory every 10 s (for hangs).
- `shadercache/`: compiled shaders (rebuilt if deleted).
- `as2_settings.txt`: the mouse speed set on the R3 keyboard's bar.

Licences of the code included in the binary: see `NOTICE.md`.
