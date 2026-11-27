# Alien Shooter 2: Reloaded for ARM64 handhelds

Alien Shooter 2: Reloaded (PC, GOG) statically recompiled to native ARM64 Linux, as a PortMaster-style port. You provide the game files, the port does the rest: nothing to compile.

> [!IMPORTANT]
> **Keep your expectations low.** This port is a way to *access* the game on a handheld, not a comfortable handheld version of it. The frame rate is uneven, with real drops in big fights, and the game was made for a keyboard and a mouse: the pad controls are a workaround, not a natural fit. It is playable, but do not expect a smooth experience.

**Transparency:** this port was developed entirely with Claude, Anthropic's AI, which wrote the code. My own part was testing it on a real console, analysing the results and proposing improvements.

[Download it from the Releases](https://github.com/badcats72/alienshooter2-portmaster/releases/latest).

| Campaign: hub | Campaign: a fight in a mission |
|---|---|
| <a href="images/campaign-hub.png"><img src="images/campaign-hub.png" width="360" alt="Campaign hub"></a> | <a href="images/campaign-fight.png"><img src="images/campaign-fight.png" width="360" alt="Campaign fight"></a> |
| **Survival: start of a game** | **Survival: two minutes in** |
| <a href="images/survival-start.png"><img src="images/survival-start.png" width="360" alt="Survival start"></a> | <a href="images/survival-fight.png"><img src="images/survival-fight.png" width="360" alt="Survival fight"></a> |

Anbernic RG34XX-SP, port 1.1.3, with the port's FPS counter. Click an image to see it at its real resolution.

## Virtual keyboard and mouse speed: press R3

<a href="images/virtual-keyboard.png"><img src="images/virtual-keyboard.png" width="480" alt="Virtual keyboard with the mouse speed bar"></a>

Press **R3** (click the right stick) at any time to open the on-screen keyboard: you need it to type your profile name. The **MOUSE SPEED** bar above the keys sets how fast the right stick moves the pointer in the menus: go up from the top row of keys, then left / right. You can try the new speed with the right stick while the keyboard is open; it is remembered for your next sessions. R3 again closes the keyboard.

## Tested console

| Console | Chip | CPU | GPU | OS | Render size |
|---|---|---|---|---|---|
| Anbernic RG34XX-SP (2 GB) | H700 | Cortex-A53 | Mali-G31 MP2 | Knulli Scarab | 800x600 |

The game runs at 800x600, its smallest mode. The RG34XX-SP's screen is 720x480, so the picture is scaled down to 640x480 to fit its height, with black bars on the sides.

| Moment | Average FPS | Min |
|---|---|---|
| Menus | 60 (capped) | |
| Survival, start of a game | 37 | 34 |
| Survival, fights (two minutes in) | 31 | 25 |
| Campaign, hub | 30 | 26 |
| Campaign, fights in a mission | 28 | 15 |

Measured with the port's own FPS counter while playing (the figures shown on the screenshots above).

**Performance is average.** The game runs at its full 800x600 and the H700 is at its limit with it, on both the CPU and the GPU: it is playable, but not smooth in the biggest fights. On weaker chips such as the RK3326 (R36S, RG351...), performance will be clearly lower, and the game is not guaranteed to be playable there.

**Other consoles are not tested.** The launcher has profiles for consoles that run the FlatOut 2 port, meant to let the game start there: the R36S on dArkOSen (with [Coreilabs](https://github.com/coreilabs/flatout2-fix-r36s-darkosEN)' fix), the GKD Pixel II on ROCKNIX and the RG351 on dArkOS; on other consoles, it lets the system pick the video driver. None of them has been tried with this game, and on their RK3326 chip the game will be much slower. The game only knows 4:3 screen modes, so it is always shown in 4:3: on a wider screen (3:2 like the RG34XX-SP, or 16:9) black bars on the sides cannot be avoided. If you try it on another console, please [open an issue](https://github.com/badcats72/alienshooter2-portmaster/issues) with your console, your OS and `ports/alienshooter2/log.txt`.

## What you need

You must own the game. This port does not contain any of its data.

The officially supported version is the **GOG** release of Alien Shooter 2: Reloaded (English). Its `AlienShooter.exe` reports file version 1.3.0.0 (the game's own Readme says v1.2): 2,166,784 bytes, MD5 `27f467c667b27a2b9fdb5468279f0a04`.

**Other versions** (Steam, retail CD, other languages or patches) may work: the port tries them anyway. At launch it tells you for a few seconds whether your `AlienShooter.exe` is the tested version or not. The port is a translation of the GOG executable, so another version works only as far as its code matches the GOG one: it can crash or misbehave, and nothing is guaranteed. If you try one, please [open an issue](https://github.com/badcats72/alienshooter2-portmaster/issues) with `ports/alienshooter2/log.txt`, whether it works or not. Alien Shooter 2: Vengeance is a different game and will not work.

## Install

1. Unzip `AlienShooter2-ARM64-port.zip` into your `ports` folder (`roms/ports` on Knulli). You get `Alien Shooter 2 Reloaded.sh` and an `alienshooter2` folder.
2. Copy everything from your game's folder (`AlienShooter.exe`, `*.res`, `*.cfg`, `Maps/`, `Music/`, `Vid/`, ...) into `alienshooter2/gamedata/`. If you copy the game's folder itself into `gamedata/`, the launcher moves its content up.
3. Refresh your game list and start **Alien Shooter 2 Reloaded**.
4. To create your profile, press **R3** to open the virtual keyboard and type your name.
5. New profiles start with details **LOW** and shadows **off**, the fastest settings: the launcher sets these defaults in the game's menu script (`Maps/common_menu.lgc`, original kept as `.orig`). If you bring a profile from your PC, set them yourself in Options > Graphics.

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

At launch the port shows for a few seconds its version, whether your `AlienShooter.exe` is the tested version, and whether a newer release of the port is out (one request to GitHub, nothing downloaded; offline, nothing is shown). While the game runs, the launcher raises the CPU and GPU clocks and puts them back on exit.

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
| `AS2_SWAP_ABXY` | 0 (1 on GKD Pixel II and RG351) | 1: swap A/B and X/Y, for consoles whose mapping has them the other way round |

## Known problems

- Frame rate drops in the biggest fights (see above).
- Only the GOG release is officially supported; other versions may work, without guarantee (see [What you need](#what-you-need)).
- Only the RG34XX-SP is tested; the profiles for other consoles are untested.

## Building from source

The release is ready to use. To change the port, see [BUILD.md](BUILD.md); what was done and measured is in [docs/NOTES.md](docs/NOTES.md), and the version history in [CHANGELOG.md](CHANGELOG.md).

## Credits

- The runtime (Win32 layer, Direct3D 9 on OpenGL ES, handheld host) comes from the NFSU2 recompilation project, [manuelpllull/nfsu2-recompiled-r36s](https://github.com/manuelpllull/nfsu2-recompiled-r36s) (MIT), adapted for this game.
- [pcrecomp](https://github.com/sp00nznet/pcrecomp) (MIT), the recompiler; MojoShader (zlib); stb_truetype (public domain / MIT); parts of libvorbis (BSD). Details in [NOTICE.md](NOTICE.md).

## Legal

This project contains no game data. Alien Shooter 2 is a trademark of Sigma Team; this port is not affiliated with or endorsed by Sigma Team or GOG. The code of this repository is under the MIT licence ([LICENSE](LICENSE)).
