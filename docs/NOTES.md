# Technical notes

The record of this port: what failed, what each problem turned out to be, how it was fixed, and what to
reuse for the next game (FlatOut 2 is the likely next one). Dates: November 2026.

## 1. Why static recompilation

The first attempt was Box64 + Wine (a PortMaster "Westonpack" setup) on the RG34XX-SP:

- every GPU path failed on the Mali blob without DRM (crusty_glx refused the pixel format, gl4es through
  GDI hid Weston, VirGL hung), leaving only llvmpipe;
- with llvmpipe the game ran at **1-2 FPS**: unplayable;
- the game also needs an 800x600 desktop for its menus, while the panel is 720x480, and no compositor
  available could scale it down.

The NFSU2 recompilation project showed the other way: lift the x86 exe to C, compile it for ARM64, and give
it a Win32 + D3D9 runtime on SDL2/GLES. Alien Shooter 2 reached the menu in about a day of work on top of
that runtime, then 18 FPS, then 25-35 FPS in play.

## 2. The lift

- **pcrecomp** at commit 35548b8 with the NFSU2 project's 14 patches (archived in `build-inputs/pcrecomp`).
- Catalog seeds: entry point, exports, vtables (`vtable_scan.py`), RTTI (`rtti.py`), and the targets of
  **switch jump tables** (`scripts/jump_table_seeds.py`): `jmp [reg*4+table]` found in catalogued blocks, the
  table read forwards *and backwards* (MSVC's memcpy indexes its table from the end). The catalog is redone
  until no new table target appears (`scripts/catalog.ps1`, 3-4 passes).
- **Prologue rescue** (`run_lift.py`): seeds pcrecomp dropped as "not an instruction boundary" but that start
  with a standard prologue (`55 8b ec`, `8b ff 55`, `6a ff 68`, `83 ec`, `81 ec`) are disassembled anyway.
  Without it an indirect call into one of them was unresolved.
- `rep ret` normalised to `ret`.
- Result: 15,276 functions, 0 lift failures, ~4.3 M lines of C.
- Files over 8 MB of C are compiled at -O1 (a few enormous functions), the rest at -O2. -O3 was built but
  not measured.

## 3. Runtime work, problem by problem

### Boot

| Symptom | Cause | Fix |
|---|---|---|
| Crash in the runtime self-test | `testLiftedCopy` calls SPEED2.EXE's (NFSU2's) memcpy address | skipped for this exe; the other self-tests made skippable |
| Missing imports (`IsValidCodePage`, ...) | the NFSU2 runtime covered 109 of the 199 imports | `runtime/guest/as2_imports.inc` (~90 imports), looked up before "unsupported" |
| Segfault in libjpeg `read_markers` (D3DX loading a .jpg) | the CRT's `longjmp`, lifted, "returned" to the wrong frame | `config/setjmp.txt`: call sites of `_setjmp3` rewritten to a host `setjmp` keyed by the guest `jmp_buf` (`RECOMP_SETJMP_CALL`), `longjmp` replaced by `as2_longjmp` (restores the guest registers saved in the jmp_buf, then host `longjmp`) |

### Graphics

| Symptom | Cause | Fix |
|---|---|---|
| Black screen | MojoShader rejected D3DX's old 20-byte constant table header ("corrupt CTAB") and `texcrd` (ps_1_x) | patched `parse_constant_table` and implemented `emit_GLSL_TEXCRD` |
| Shaders fail to link (`v_diffuse` undeclared) | fixed-function pixel shader behind a game vertex shader: MojoShader names its outputs `io_10_0` / `io_5_N` | FFP pixel source generated for MojoShader's varyings (`mojoVaryingMask`), cached per vertex shader |
| A pixel shader never compiles | it writes `oDepth` (`gl_FragDepth`), which GLSL ES 1.00 lacks and the Mali blob does not offer (`GL_EXT_frag_depth` absent) | the depth write goes to a dummy global; the colour is drawn |
| Black flashes every few seconds | the game presents with `D3DSWAPEFFECT_COPY` and draws over its previous frame, while the presenter thread alternated 2 buffers | the game draws into one kept buffer, copied into the presenter's slot at each Present; overlays (cursor, keyboard, FPS) go on the copy |
| No text under the loading bar, no menu text | GDI: the game builds its fonts with `CreateFontIndirectA` + `DrawTextA` into DIB sections | GDI emulation (DCs, DIBs, fonts, DrawText with wrapping/alignment); glyphs from **stb_truetype** at the exact size asked (DejaVu Sans Condensed Bold for Arial, DejaVu Sans Mono Bold for Courier), slightly heavier coverage |
| Unreadable small text | first version scaled a 12 px atlas down to 9 px by dropping rows, then the display shrank it again by 0.8 | the TrueType path above; the screen scaler also averages the covered source area, sharpens, and keeps thin bright strokes |
| Ground black, or in fragments | `UpdateTexture`, `UpdateSurface`, `GetRenderTargetData`, `StretchRect`, `CreateOffscreenPlainSurface` unimplemented ("Couldn't create the tempBuffer" in the game's log) | implemented. The ground: tiles rendered into an R5G6B5 render target, read back with `GetRenderTargetData` into a **SYSTEMMEM texture**, locked by the game, copied into managed A8B8G8R8 tiles. The readback must fill the destination's CPU copy (not GL), or the game reads zeros |
| Image offset / bars uneven | — | fixed with the back-buffer scaler (aspect fit, centred) |

### Input

| Symptom | Cause | Fix |
|---|---|---|
| Pad dead | Knulli ships no SDL mapping for the RG34XX-SP's GUID; PortMaster's gamecontrollerdb files it as "ODROID Go 2" (wrong layout) | built-in mapping from Batocera's `es_input.cfg` forced for that device name |
| No cursor | the game sets a Windows cursor (`LoadCursorFromFileA`: `cursores/arrow.ani`, `attack.ANI`) and lets Windows draw it | .cur/.ani decoded to RGBA; the D3D9 layer draws the current one at the pointer |
| Cursor moves, nothing reacts | the game reads the mouse position from **WM_NCHITTEST** (screen coordinates), not WM_MOUSEMOVE | WM_NCHITTEST queued before every mouse message |
| Weapon change | the game uses the mouse wheel | WM_MOUSEWHEEL on R1/L1 |
| Pad play | — | twin-stick aim: while the crosshair cursor is up, the right stick places the pointer around the centre of the view |

### Sound

| Symptom | Cause | Fix |
|---|---|---|
| `DSERR_NODRIVER` | DirectSoundCreate with a device GUID | accepted |
| No sound from SSH launches | PipeWire on Knulli needs `XDG_RUNTIME_DIR=/var/run` | set by the launcher |
| Sounds cut out | 128 mixer voices | 1024 |
| "Freeze" at the menu | `IDirectSoundBuffer::DuplicateSoundBuffer` (method 5) missing | implemented |

## 4. Performance work

Measured in heavy survival fights unless stated. Tools: the runtime's `[NFSU2 PERF]` / `[NFSU2 WAIT]` /
`[D3D9 queue]` log lines (every few seconds), and a ptrace PC/LR sampler (`build-inputs/sampler.c`) +
`symbolize.py` against the binary's symbols (thousands of samples of one thread in ~30 s, no gdb pauses).

| Step | Effect |
|---|---|
| Start | ~18 FPS; render thread 42 ms/frame, game thread waiting on ~90 synchronous D3D calls a frame |
| `GetViewport` answered from a shadow (incl. after `SetRenderTarget` and state blocks) | -26 sync calls/frame |
| Surface locks served from a guest copy (HUD text textures, ~20-45 lock pairs/frame) | -40 to -90 sync calls/frame |
| FFP pixel shader looked up by a compact key instead of hashing generated GLSL per draw | render thread -5% |
| **31 FPS** in survival | |
| libvorbis `mdct_backward` + floor0 `vorbis_lsp_to_curve` native (`config/overrides.txt`) | the music decoder was ~30% of the game thread under x87 emulation |
| Guest heap: best-fit through a size index instead of a first-fit walk | the game's malloc was scanning a long fragmented free list |
| Surface copies keyed by native object (not a global epoch) and dropped only by pixel-writing calls | they were refilled every frame (the campaign creates/frees thousands of textures) |
| Ground streaming calls made asynchronous (`CreateOffscreenPlainSurface`, `GetSurfaceLevel`, `UpdateSurface`, `GetRenderTargetData`, final `Release`s, plain-surface unlock) | sync calls 6 → 0.9 a frame (the one left: locking the readback, which must wait for the GPU) |
| CPU copies of relocked textures capped at 48 MB | the campaign had 200 MB of them (freeze suspect after ~15 min) |
| Sprites (A1R5G5B5) kept 16-bit on the GPU (RGBA5551) | half the texture memory; GPU time unchanged |
| Tried and reverted: command ring of 4096 entries to fit the L2 | the game thread then waited on a full ring |

Where it stands: game thread ~20-28 ms/frame (logic ~60%, D3D call marshalling ~15%, the ground readback
~4 ms), render thread ~20 ms, GPU ~24-26 ms. Further gains would need broad work (x87/flags handling in
the lifter, fewer/larger draws, the ground readback path).

## 5. Diagnostics built in

| Switch | What |
|---|---|
| `touch /tmp/as2_trace` | logs every draw of the next frame (states, textures, shaders) |
| `AS2_TRACE_GLDUMP=1` | with the above: dumps each bound texture as GL holds it (`gl_*.pam`) |
| `AS2_LOCK_LOG=1` | logs surface locks |
| `AS2_SHADER_DUMP=1` | dumps shaders MojoShader rejects |
| `AS2_SOUND_TRACE=1` | DirectSound calls |
| `NFSU2_COM_HISTO=N` | COM call histogram every N frames |
| `NFSU2_D3D_SHORTCUTS=0`, `AS2_ASYNC_SURFACE_LOCKS=0`, `AS2_NO_5551=1`, `AS2_QUEUE_BITS` | turn optimisations off to bisect a bug |
| `sampler <tid> <n> <us>` + `symbolize.py` | where a thread spends its time |
| framebuffer capture | `head -c 1382400 /dev/fb0` (720x480 BGRA, 2880-byte rows) |

The game writes its own log (`gamedata/Logs/error*.log`): it named the missing `tempBuffer`.

## 6. Device notes (RG34XX-SP, Knulli)

- Video: `SDL_VIDEODRIVER=mali`, fbdev, no `/dev/dri`. GLES 2 context; GLES3 entry points are not linked.
- Audio: PipeWire, `XDG_RUNTIME_DIR=/var/run`.
- GPU devfreq: only `simple_ondemand` (no `performance`), 696 MHz; no GPU load file. CPU tops at 1.5 GHz.
- Thermal zones: 0 CPU, 1 GPU, 2 VE, 3 DDR.
- EmulationStation: `/etc/init.d/S31emulationstation stop|start`; edit `roms/ports/gamelist.xml` only while it
  is stopped. Fonts: `/usr/share/fonts/dejavu`.
- `pkill -f` over SSH can kill its own shell when the pattern appears in the command line: bracket a letter.

## 7. Checklist for the next game (FlatOut 2)

1. Check the exe (32-bit PE, D3D9?) and its imports against `guest_*.inc` + `as2_imports.inc`.
2. Lift with the jump-table seeds and the prologue rescue from the start; look for setjmp/longjmp and SEH.
3. Expect D3D9 features this game did not need (cube maps, vertex texture formats, more shader models,
   `StretchRect` between render targets on the GPU, occlusion queries).
4. Bring the diagnostics above first: draw trace, texture dumps, sync-call histogram, the sampler.
5. Watch sync calls early: every D3D call that returns data makes the game wait for the render thread.
6. Look for embedded codecs (Ogg/Vorbis, Bink) and hot math under x87: native overrides pay off.
7. FlatOut 2 is a 3D racer: GPU fill rate and vertex throughput will matter more than here.

## 8. Second pass (2026-11-26): FlatOut 2's improvements, and the frame rate

**Quality of life, as in the FlatOut 2 port.** The port's version (`runtime/native/as2_version.h`, `as2.aarch64
--version`) is shown for the first 10 s; the launcher asks GitHub for the latest release of
`badcats72/alienshooter2-portmaster` and passes a newer one as
`AS2_UPDATE_AVAILABLE`. Select + R1 saves `screenshot_N.ppm` (also `touch /tmp/as2_shot`). The FPS overlay is off
at launch (Select + R3). Launcher: `as2.env` overrides, sudo / tty1 fallbacks, the GPU at its top clock through
`min_freq` (the old `performance` write did nothing: the RG34XX-SP's GPU has only simple_ondemand), the CPU at its
hardware 1.704 GHz with the performance governor (`AS2_CPU_BOOST=0`), all restored on exit.

**Tests with nobody at the pad.** `AS2_TEST_SCRIPT="frame:click:x:y,frame:key:name,frame:shot,..."` (main.cpp),
coordinates in the game's 800x600 (screen x = 40 + x * 0.8). From a cold start the main menu is up at frame ~2500;
survival: SURVIVE (662,315), START NEW GAME (395,372), YES (545,360), in play from frame ~3100. Campaign: CAMPAIGN
(662,276), CONTINUE (477,470) loads the profile's current mission (05 here). Scratchpad scripts: as2t.ps1 / as2run.sh
(a run, screenshots back as PNG), asum.sh (in-game blocks: >= 200 draws a frame), as2prof.ps1 (ptrace sampler).

**The D3D9 layer of FlatOut 2** (d3d9_gles/*, d3d9_render_thread.inc, d3d9_bridge.cpp) replaces this port's: it is
the same code with FlatOut 2's work on top (one FBO per target, tiler hints, lazy buffers, pixel shaders without
discard, lazy shader compiles, GPU StretchRect, notices). FlatOut 2-only behaviour is off here: the particle fix
(FO2_PARTICLE_FIX=1 turns it on), the skipped back-buffer copies (always made), and fo2InRace() returns false (the
frame start clears only depth and stencil). Survival frame rate unchanged (30.8 against 30.9 FPS): not the limit.

**Where the frame went (survival, 800x600).** ~30 FPS; the overlay's GPU time 30.1 ms for a 30.6 ms frame: GPU
bound. With FO2_EXP_NODRAW=1 (no draw reaches the GPU) 44.5 FPS: the CPU's ceiling. Game thread ~20 ms CPU (bridge
~13-18% of it: rt::push, the call shortcuts, filterState), render thread ~20 ms, a third of it in the Mali driver.

**AS2_RENDER_SCALE (default 0.8 in the launcher).** The back buffer is drawn at a fraction of 800x600 while the
game keeps its coordinates: viewport, scissor, clear rectangles, the GPU StretchRect and reads of the back buffer
are scaled when translated to GL pixels; the overlays and the presenter get the physical size (d3d9_gles.cpp,
bbScale / bbPx). Pre-transformed vertices go through u_rhw, computed from the logical viewport, so they follow.
0.8 draws the 640x480 the screen shows: survival 30.4 -> 45.0 / 45.5 FPS (GPU 17.8 ms), menus and text checked on
screenshots (small text a little less even than the scaled-down 800x600; 1 keeps that).

**PGO**, as for FlatOut 2 (build_guest.ps1 -ExtraFlags, -BigOpt; profile runtime compiled from the sources kept in
the FlatOut 2 project, work/pgo/rt-obj; dump with FO2_PROF_DUMP_SEC and LLVM_PROFILE_FILE): survival at 0.8 38.9
(a 74 ms stall in that run) against 45.0 / 45.5 FPS with the survival profile. A campaign profile is merged in
(work/pgo/as2.profdata). The big sources (> 8 MB) were already at -O2 in the old objects (identical binary).

**Campaign** (mission 05, ~250 draws): ~39 FPS, game thread bound (25 ms a frame): sub_0049EE50 23% (walks the
object list calling 5 virtual getters per object to filter it), sub_00468670 11%. Loading: sub_00434ED0 (linear
search of a name table by hash, 1.7 billion iterations over a run) is the loading screens' hot spot, a candidate
for a native, indexed lookup.

**State-block Apply and the bridge's filter (after 1.1.0).** In a survival fight the bridge queued ~10,100 device
calls a frame and dropped 80 as repeats: each of the ~150 state-block Apply calls a frame forgot the whole shadow of
queued state. The bridge now notes which shadowed states a recorded block sets (BeginStateBlock .. EndStateBlock,
d3d9_render_thread.inc noteRecordedState) and an Apply forgets only those (FO2_BLOCK_TOUCH=0: the whole, as before;
blocks from CreateStateBlock still forget everything). Queued calls 10,100 -> 6,500 a frame, rendering unchanged on
screenshots, game thread 19.1 -> 18.5 ms; frame rate within noise (survival and campaign). What is left a frame:
4,300 SetVertexShaderConstantF (different per sprite), 1,240 sampler states, 790 render states, ~640 each of
SetTexture / SetFVF / SetVertexShader, 464 draws with their stream and index sets (logged every 240 frames:
"[D3D9 queue] device calls per frame by method").

**A stutter every 2 s, from the port's own statistics.** In play, a frame of 50-58 ms right after every 120-frame
report (frames 3121, 3721, 3841, ...): the detailed part of the report (every thread's /proc stat, memory, I/O, the
wait breakdown) runs on the render thread and writes to the card. It now runs only with NFSU2_PERF_DETAIL=1 (test
scripts); the one-line frame report stays. FlatOut 2 shares this code: it has the same stutter. (Measurement of
the change pending: the console went to sleep.)

**Draw batching (in progress, AS2_DRAW_BATCH, not installed).** The render thread spends ~48% of its time in the Mali
driver (samples grouped by library: driver 48%, port 30%, libc 20%), ~16 us a draw. A traced survival frame: 645 draws,
464 indexed draws of only 40 meshes (the three most drawn 131, 125 and 111 times, each with its one texture), all with
the same vertex shader, opaque, depth tested. Such draws are now held back on the render thread with their buffers,
textures and vertex shader constants, and the state they were asked with (BatchState: render, sampler and stage
states, shaders, declaration, viewport, scissor); they are drawn grouped by mesh as instances (drawIndexedInstanced,
only the differing constants per instance) when a draw comes with another state, or when any other command than a
state set, a constant, a binding or an indexed draw reaches the render thread (exec), with the batch's state put back
for them. First version: the setters drew the batch on any change, but the game sets its vertex shader back and forth
between draws (SetVertexShader flushed every draw). With the saved state: 643 -> 371 draws a frame, 9.1 -> 6.6 ms of
the render thread in the driver, screenshots identical; the game thread (20 ms) is then the limit, survival ~45 FPS
either way. The DrawPrimitiveUP sprites in between still draw the batch (~180 times a frame). A/B on the RG34XX-SP
(same binary otherwise): survival 46.0 / 45.4 FPS without, 44.0 / 38.5 with; campaign 38.6 without, 38.4 with; the
game thread ~1 ms slower with it. Off by default (AS2_DRAW_BATCH=1 turns it on): the game thread is the limit, the
driver time it saves does not show.

### 1.1.3 (2026-11-27)
- Escape never opened the in-game menu: the game reacts to WM_CHAR 0x1b, and the port's TranslateMessage
  (guest/guest_window.inc) made no character for VK_ESCAPE. Fixed there.
- Render scale 0.8 dropped as default: the game copies 256x256 back-buffer regions into its ground/blood textures
  (StretchRect) over and over; each round trip through the smaller picture degrades them into big blocks. Default 1.
  Campaign mission 05 at 800x600: ~40 FPS.
