# Alien Shooter 2: Reloaded for ARM64 handhelds

Alien Shooter 2: Reloaded (PC, GOG) statically recompiled to native ARM64 Linux, as a PortMaster-style port. You provide the game files, the port does the rest: nothing to compile.

**Transparency:** this port was developed entirely with Claude, Anthropic's AI, which wrote the code. My own part was testing it on a real console, analysing the results and proposing improvements.

[Download it from the Releases](https://github.com/badcats72/alienshooter2-portmaster/releases/latest).

| Campaign: hub | Campaign: a fight in a mission |
|---|---|
| <a href="images/campaign-hub.png"><img src="images/campaign-hub.png" width="360" alt="Campaign hub"></a> | <a href="images/campaign-fight.png"><img src="images/campaign-fight.png" width="360" alt="Campaign fight"></a> |
| **Survival: start of a game** | **Survival: two minutes in** |
| <a href="images/survival-start.png"><img src="images/survival-start.png" width="360" alt="Survival start"></a> | <a href="images/survival-fight.png"><img src="images/survival-fight.png" width="360" alt="Survival fight"></a> |

Anbernic RG34XX-SP, port 1.2.0, with the port's FPS counter. Click an image to see it at its real resolution.

## Tested console

| Console | Chip | CPU | GPU | OS | Render size |
|---|---|---|---|---|---|
| Anbernic RG34XX-SP (2 GB) | H700 | Cortex-A53 | Mali-G31 MP2 | Knulli Scarab | 800x600, shown at 640x480 |

| Moment | Average FPS | Min |
|---|---|---|
| Menus | 60 (capped) | |
| Survival, start of a game | 37 | 34 |
| Survival, fights (two minutes in) | 31 | 25 |
| Campaign, hub | 30 | 26 |
| Campaign, fights in a mission | 28 | 15 |

Measured with the port's own FPS counter while playing (the figures shown on the screenshots above).

**Performance is average.** The game runs at its full 800x600 and the H700 is at its limit with it, on both the CPU and the GPU: it is playable, but not smooth in the biggest fights. Weaker chips such as the RK3326 (R36S, RG351, Odroid Go...) will be clearly slower; they are not supported for now.

**Other consoles are not tested.** The game only knows 4:3 screen modes, so it is always shown in 4:3: on a wider screen (3:2 like the RG34XX-SP, or 16:9) black bars on the sides cannot be avoided. If you try it on another console, please [open an issue](https://github.com/badcats72/alienshooter2-portmaster/issues) with your console, your OS and `ports/alienshooter2/log.txt`.

## What you need

You must own the game. This port does not contain any of its data.

The port was made and tested with the **GOG** release of Alien Shooter 2: Reloaded (English), whose `AlienShooter.exe` is file version 1.3.0.0, 2,166,784 bytes, MD5 `27f467c667b27a2b9fdb5468279f0a04`.

The port is a translation of that exact executable: other releases (Steam, retail CD, other languages or patches, Alien Shooter 2: Vengeance) have a different `AlienShooter.exe` and are not supported for now.

## Install

1. Unzip `AlienShooter2-ARM64-port.zip` into your `ports` folder (`roms/ports` on Knulli). You get `Alien Shooter 2 Reloaded.sh` and an `alienshooter2` folder.
2. Copy everything from your game's folder (`AlienShooter.exe`, `*.res`, `*.cfg`, `Maps/`, `Music/`, `Vid/`, ...) into `alienshooter2/gamedata/`.
3. Refresh your game list and start **Alien Shooter 2 Reloaded**.
4. To create your profile, press **R3** to open the virtual keyboard and type your name.
5. In the game's options: graphics **LOW**, shaders **off**.

**Update:** replace `alienshooter2/as2.aarch64` and `Alien Shooter 2 Reloaded.sh`. Your game files and saves stay as they are.

## Controls

| Pad | Game |
|---|---|
| D-pad / left stick | move |
| Right stick | in play: aim around the player (twin-stick); in menus: mouse pointer |
| R2 / L2 | fire (left click) / right click |
| R1 / L1 | next / previous weapon |
| A / B | Space / Enter |
| X / Y | reload / inventory |
| L3 | flashlight |
| R3 | virtual keyboard, with the **mouse speed** bar above it (up from the top row, then left / right) |
| Start | game menu (Escape) |
| Select + Start | quit |
| L2 + R2, or Select + R3 | FPS counter on / off |
| Select + R1 | screenshot (`ports/alienshooter2/screenshot_N.ppm`) |

At launch the port shows its version for a few seconds, and tells you when a newer release is out (one request to GitHub, nothing downloaded; offline, nothing is shown). While the game runs, the launcher raises the CPU and GPU clocks and puts them back on exit.

## Options

Put them in `ports/alienshooter2/as2.env`, one `VARIABLE=value` per line:

| Variable | Default | |
|---|---|---|
| `AS2_SHOW_FPS` | 0 | 1: FPS counter on at launch |
| `AS2_TWINSTICK` | 1 | 0: the right stick stays a mouse in play |
| `AS2_POINTER_SPEED` | 1.2 | mouse speed in menus, until it is set on the R3 keyboard's bar |
| `AS2_RENDER_SCALE` | 1 | 0.8: draw at 640x480 (faster, but the ground and blood textures turn blocky: not recommended) |
| `AS2_UPDATE_CHECK` | 1 | 0: no check for a newer release at launch |
| `AS2_CPU_BOOST` | 1 | 0: leave the CPU clock as the system sets it |

## Known problems

- Frame rate drops in the biggest fights (see above).
- Only the GOG release is supported, and only the RG34XX-SP is tested.

## Building from source

The release is ready to use. To change the port, see [BUILD.md](BUILD.md); what was done and measured is in [docs/NOTES.md](docs/NOTES.md), and the version history in [CHANGELOG.md](CHANGELOG.md).

## Credits

- The runtime (Win32 layer, Direct3D 9 on OpenGL ES, handheld host) comes from the NFSU2 recompilation project, [manuelpllull/nfsu2-recompiled-r36s](https://github.com/manuelpllull/nfsu2-recompiled-r36s) (MIT), adapted for this game.
- [pcrecomp](https://github.com/sp00nznet/pcrecomp) (MIT), the recompiler; MojoShader (zlib); stb_truetype (public domain / MIT); parts of libvorbis (BSD). Details in [NOTICE.md](NOTICE.md).

## Legal

This project contains no game data. Alien Shooter 2 is a trademark of Sigma Team; this port is not affiliated with or endorsed by Sigma Team or GOG. The code of this repository is under the MIT licence ([LICENSE](LICENSE)).
