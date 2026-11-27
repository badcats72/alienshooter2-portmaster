# Building from source

Most players do not need this: the [Release](https://github.com/badcats72/alienshooter2-portmaster/releases) is ready to use. These steps are for changing the port.

This repository holds no game files and no generated code. The build turns **your own** `AlienShooter.exe` into C, then compiles it. The scripts are for Windows PowerShell, and they have only been run on one machine, so expect to adjust things.

## How it works

```
AlienShooter.exe (x86, PE)
   │  pcrecomp: catalog of 15,276 functions (vtables, RTTI, switch jump tables, prologue rescue)
   ▼
lifted C (one C function per x86 function, guest registers and memory at a fixed base)
   │  zig cc -target aarch64-linux-gnu.2.28 -mcpu=cortex_a53 -O2
   ▼
as2.aarch64 = lifted game
            + guest runtime   Win32 HLE: kernel32/user32/gdi32/advapi32, DirectInput, DirectSound, files, threads
            + D3D9 bridge     guest COM objects → native D3D9 calls, queued to a render thread
            + d3d9_gles       a Direct3D 9 implementation on OpenGL ES 2 (MojoShader for the game's shaders)
            + SDL2 host       window (Mali fbdev), audio, pad → keyboard/mouse
            + native code     libvorbis' MDCT and LSP curve (the game's music decoder, hot under x87 emulation)
```

## You need

- The GOG `AlienShooter.exe` (2,166,784 bytes, MD5 `27f467c667b27a2b9fdb5468279f0a04`)
- [pcrecomp](https://github.com/sp00nznet/pcrecomp) at commit 35548b8 with the patches of the [NFSU2 project](https://github.com/manuelpllull/nfsu2-recompiled-r36s)
- [Zig](https://ziglang.org/) 0.17, used as the cross compiler for aarch64
- Python 3 with `capstone` and `pefile`
- `libSDL2-2.0.so.0` from a target console, in a folder of its own (`DevLibs` below)

## Steps

Set these to your own folders, in PowerShell:

```powershell
$repo = "<this repository>"
$py   = "<python.exe>"
$zig  = "<zig.exe>"
$pc   = "<pcrecomp folder>"
$libs = "<folder with libSDL2-2.0.so.0>"
$work = "<folder with AlienShooter.exe>"
$gen  = "$repo\work\gen"

# 1. Lift: x86 -> C (catalog of the functions, then the C)
& "$repo\scripts\catalog.ps1" -Python $py -Pcrecomp $pc -Work $work -Gen $gen

# 2. Guest objects (the lifted C; ~5 min on 16 threads)
& "$repo\scripts\build_guest.ps1" -Zig $zig -Gen $gen -Out "$repo\work\guest-obj" -Pcrecomp $pc -Runtime "$repo\runtime\guest"

# 3. Host + runtime + link -> work\host-build\as2.aarch64
& "$repo\scripts\build_host.ps1" -Zig $zig -Guest "$repo\work\guest-obj" -DevLibs $libs -Out "$repo\work\host-build"
```

The GLES/EGL libraries are linked against stubs generated from the headers (the real ones are the Mali driver's, on the console); SDL2 is the console's own `libSDL2-2.0.so.0`.

Then copy `port/Alien Shooter 2 Reloaded.sh` and `port/alienshooter2/` to the console's `ports/`, put the built `as2.aarch64` in `ports/alienshooter2/`, and the game files in `ports/alienshooter2/gamedata/`.

### Profile-guided optimisation

The released binary is built with PGO of the lifted code, as in the [FlatOut 2 port](https://github.com/badcats72/flatout2-portmaster/blob/main/BUILD.md): build the guest objects with `-ExtraFlags '-fprofile-generate',...`, play survival and campaign on the console to record a profile, merge it with `llvm-profdata`, and build again with `-fprofile-use=<as2.profdata>`. Without it the port works the same, a little slower.

## Repository layout

| Path | What |
|---|---|
| `scripts/` | the lift (`catalog.ps1`, `run_lift.py`, seed scanners) and the builds (`build_guest.ps1`, `build_host.ps1`) |
| `config/` | lift configuration: functions overridden by native code (`overrides.txt`), CRT setjmp/longjmp (`setjmp.txt`) |
| `runtime/guest/` | Win32 HLE and the D3D9 bridge (`as2_imports.inc` holds the imports added for this game) |
| `runtime/d3d9_gles/` | the Direct3D 9 → OpenGL ES 2 layer, the overlays (FPS counter, virtual keyboard) |
| `runtime/host/` | SDL2 host (`main.cpp`) and the pad mapping (`as2_controls.h`) |
| `runtime/native/` | native replacements (`as2_native.c`: setjmp/longjmp, libvorbis hot paths), the port's version |
| `runtime/sdk/`, `third_party/` | headers (dxvk-native D3D9 types, SDL2, GLES/EGL), MojoShader, stb_truetype |
| `port/` | the PortMaster package: launcher, `port.json`, README (the binary goes in `alienshooter2/`) |
| `docs/NOTES.md` | technical notes: every problem met and its fix, performance work, lessons for the next port |

## Tests without a player

`AS2_TEST_SCRIPT` drives the game from the binary itself: `frame:click:x:y`, `frame:move:x:y`, `frame:key:name[:frames]`, `frame:pad:<SDL button name>`, `frame:shot`, `frame:quit`, separated by commas (coordinates in the game's 800x600). From a cold start the main menu is up around frame 2500. `NFSU2_PERF_DETAIL=1` adds a detailed per-thread report to `log.txt` every 120 frames (it costs a frame each time: tests only).
