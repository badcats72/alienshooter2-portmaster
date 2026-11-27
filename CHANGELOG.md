# Versions

Numbers follow the FlatOut 2 port's: `major.minor.fix`. A small fix raises the last number (1.1.0 → 1.1.1), a
noticeable change the middle one (1.1.0 → 1.2.0), a big new feature the first (1.1.0 → 2.0.0). The number lives in
one place, `runtime/native/as2_version.h`: the game shows it for its first seconds, writes it at the top of `log.txt`,
and `as2.aarch64 --version` prints it (the launcher compares it with the latest release).

## 1.4.0 — 2026-11-27

- **Profiles for other consoles in the launcher**, taken from the FlatOut 2 port: R36S on dArkOSen (KMSDRM, ALSA, the
  text console released, Coreilabs' fix), GKD Pixel II on ROCKNIX (Wayland), RG351 on dArkOS (KMSDRM); an unknown
  console lets SDL pick its video driver. Before, the launcher forced the RG34XX-SP's video driver everywhere.
- `AS2_SWAP_ABXY=1` swaps A/B and X/Y (on by default on the GKD Pixel II and the RG351, whose mapping has them the
  other way round).

## 1.3.1 — 2026-11-27

- **New profiles start with details LOW and shadows off**, the fastest settings, instead of HIGH with shadows. The
  launcher changes these defaults in the game's menu script (`gamedata/Maps/common_menu.lgc`, the original kept as
  `common_menu.lgc.orig`); the Options menu's DEFAULT button gives the same values. Existing profiles keep theirs.

## 1.3.0 — 2026-11-27

- **Other versions of the game are tried** instead of refused. At launch the game tells you for a few seconds whether
  `AlienShooter.exe` is the tested GOG version (1.3.0.0) or not; another version may work, without guarantee.
- The launcher finds `AlienShooter.exe` in any case, and moves the game's files up when its folder was copied into
  `gamedata/`.

## 1.2.0 — 2026-11-27

- **Mouse speed setting in game.** R3 opens the virtual keyboard with a bar above the keys: up from the top row,
  then left / right (0.3 to 3.0, 1.2 by default). The right stick keeps moving the pointer while it is open, to
  try the speed. Kept between runs in `as2_settings.txt` next to the game.

## 1.1.3 — 2026-11-27

- **Start (Escape) opens the game menu again** in play (volumes, options, restart level, main menu). The game waits
  for the Escape character that Windows makes from the key; the port did not make it.
- **The game is drawn at 800x600 again** (scaled to the screen), as in 1.0.0. Drawn straight at 640x480 since 1.1.0,
  the ground and blood textures, which the game copies from the picture again and again, ended up in big blocks.
  `AS2_RENDER_SCALE=0.8` still gives the 640x480 drawing; not recommended.

## 1.1.2 — 2026-11-27

- **The mouse cursor and the crosshair are back where the pointer is.** Since 1.1.0 (the game drawn at 640x480) they
  were drawn for an 800x600 picture: shifted and too far, so aiming looked broken.
- **L2 + R2 shows or hides the FPS counter**, as in the FlatOut 2 port (Select + R3 still does it).

## 1.1.1 — 2026-11-26

- **No more stutter every 2 seconds.** The port's own statistics (every thread's CPU time, memory, file reads)
  were gathered every 120 frames on the render thread: a frame of ~50 ms every 2 s in play. Only for tests now
  (`NFSU2_PERF_DETAIL=1`).
- **A third fewer graphics calls in fights** (~10,100 → ~6,500 a frame): the port no longer forgets everything it
  knows of the graphics state each time the game applies one of its ~150 state blocks a frame, only what that block
  changes.

## 1.1.0 — 2026-11-26

- **About 1.5x the frame rate in fights.** The game is drawn straight at 640x480, the size the screen shows, instead
  of 800x600 scaled down: survival ~30 → ~45 FPS on the RG34XX-SP. `AS2_RENDER_SCALE=1` brings back the 800x600
  drawing (slightly sharper small text).
- **Faster game code**: built with profile-guided optimisation (profiles from survival and campaign).
- **The graphics layer of the FlatOut 2 port** (render targets, tile-GPU hints, buffers and shaders handled lazily).
- **The port's version** at the bottom of the screen for the first seconds, and a **check for a newer release** at
  launch (one request to GitHub, at most 4 s, nothing downloaded; `AS2_UPDATE_CHECK=0` turns it off).
- **Select + R1: screenshot** (`ports/alienshooter2/screenshot_N.ppm`).
- **FPS counter off at launch** (Select + R3 shows it; `AS2_SHOW_FPS=1` at launch).
- **GPU and CPU clocks**: the GPU at its top clock (the old setting did nothing on the RG34XX-SP), the CPU at its
  hardware maximum, both restored on exit (`AS2_CPU_BOOST=0` leaves the CPU alone).
- **`as2.env`** next to the game for settings, one `VARIABLE=value` per line.

## 1.0.0 — 2026-11-02

First playable version: campaign and survival, sound and music, saves, menus and inventory, pad controls with
twin-stick aiming, FPS overlay. Survival ~20-35 FPS, campaign ~15-25 FPS on the RG34XX-SP.
