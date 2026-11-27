# Notices

The guest runtime (`runtime/guest`), the Direct3D 9 to OpenGL ES layer (`runtime/d3d9_gles`),
the handheld host (`runtime/host`), the glibc compatibility code (`runtime/compat`),
`runtime/native` and `scripts/run_lift.py` come from the NFSU2 static recompilation project,
<https://github.com/manuelpllull/nfsu2-recompiled-r36s>, released under the MIT License, and are
adapted here for Alien Shooter 2: Reloaded.

The lifter is pcrecomp, <https://github.com/sp00nznet/pcrecomp> (MIT), at commit 35548b8 with
the NFSU2 project's patches. MojoShader (zlib License) is compiled from that project's
`third_party/mojoshader`.

No game code or data is included: the lifted C is generated from your own `AlienShooter.exe`.

## libvorbis

runtime/native/as2_native.c ports libvorbis 1.2.0's mdct.c and lsp.c/lookup.c float path, and runtime/native/vorbis_lookup_data.h is its lookup_data.h: Copyright (c) 2002-2007 Xiph.org Foundation, BSD-style licence (https://github.com/xiph/vorbis/blob/master/COPYING).

## stb_truetype

third_party/stb/stb_truetype.h (v1.26, Sean Barrett) is public domain (or MIT). The GDI text it rasterizes uses the DejaVu fonts installed on the device (/usr/share/fonts/dejavu), which are not shipped here.

## SDL2

build-inputs/devlibs/libSDL2-2.0.so.0 is the device's SDL2 library (zlib licence, https://www.libsdl.org), used only to link against.

## Build inputs

build-inputs/lift holds the function catalog pcrecomp derived from AlienShooter.exe (addresses and basic-block ranges, no code bytes).
