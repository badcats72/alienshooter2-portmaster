#!/bin/bash
# PortMaster launch script: Alien Shooter 2: Reloaded (GOG), statically recompiled to ARM64.
# Made for the Anbernic RG34XX-SP (Allwinner H700, Mali-G31, 720x480) on Knulli.
#
# Game files: copy the GOG game folder's contents (AlienShooter.exe, *.res, Vid/, Sound/, ...) into
#   ports/alienshooter2/gamedata/
#
# Controls: D-pad / left stick = move (Z Q S D), right stick = mouse, R2 = left click (fire),
# L2 = right click, A = Space, B = Enter, X = R (reload), Y = I, L1/R1 = mouse wheel down/up (weapon change),
# L3 = F (flashlight), R3 = virtual keyboard (with the mouse speed bar), Start = Escape, Select + Start = quit,
# L2 + R2 or Select + R3 = FPS counter on/off, Select + R1 = screenshot (ports/alienshooter2/screenshot_N.ppm).

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
if [ -f "$controlfolder/control.txt" ]; then
  source "$controlfolder/control.txt"
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  get_controls
fi
# Without PortMaster's control.txt (or with one that leaves them empty): sudo for the sysfs writes when not root,
# and the first console for messages.
[ -z "$ESUDO" ] && [ "$(id -u)" != "0" ] && command -v sudo > /dev/null 2>&1 && ESUDO=sudo
[ -z "$CUR_TTY" ] && [ -w /dev/tty1 ] && CUR_TTY=/dev/tty1
wsys() { echo "$2" | $ESUDO tee "$1" > /dev/null 2>&1; }   # sysfs writes, as root or through sudo

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
if [ -n "$directory" ] && [ -d "/$directory/ports/alienshooter2" ]; then
  GAMEDIR="/$directory/ports/alienshooter2"
else
  GAMEDIR="$SCRIPT_DIR/alienshooter2"
fi
cd "$GAMEDIR" || exit 1

# One log per run (the previous one is kept), flushed to the card every 10 s with a memory reading,
# so a run that hangs the console still leaves its last seconds behind.
[ -f log.txt ] && mv -f log.txt log.prev.txt
[ -f mem.txt ] && mv -f mem.txt mem.prev.txt
exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "Alien Shooter 2 Reloaded (recompiled), $(date)"
uname -a

# The game's files: AlienShooter.exe in any case, at the top of gamedata/ or in a folder copied inside it (the game's
# own folder, or a GOG installer's "app"), in which case that folder's content is moved up.
mkdir -p gamedata
findexe() { find "$1" -maxdepth "$2" -type f -iname alienshooter.exe 2>/dev/null | head -1; }
EXE=$(findexe gamedata 1)
if [ -z "$EXE" ]; then
  EXE=$(findexe gamedata 4)
  if [ -n "$EXE" ]; then
    SRC=$(dirname "$EXE")
    echo "Game files found in $SRC: moved up into gamedata/"
    ( cd "$SRC" && for f in * .[!.]*; do [ -e "$f" ] || continue; [ -e "$GAMEDIR/gamedata/$f" ] && continue; mv -f "$f" "$GAMEDIR/gamedata/" 2>/dev/null; done )
    EXE=$(findexe gamedata 1)
  fi
fi
if [ -z "$EXE" ]; then
  echo "Game files not found: copy the PC game into $GAMEDIR/gamedata/"
  [ -n "$CUR_TTY" ] && printf "\033c\nAlien Shooter 2: copy the PC game files into\n%s/gamedata/\n" "$GAMEDIR" > "$CUR_TTY"
  sleep 5
  exit 1
fi
# Tested with the GOG exe (file version 1.3.0.0). Another release is tried anyway: the game shows a notice for its first
# seconds, and it may not work.
EXE_MD5=$(md5sum "$EXE" | cut -d' ' -f1)
if [ "$EXE_MD5" = "27f467c667b27a2b9fdb5468279f0a04" ]; then
  echo "AlienShooter.exe: the tested version (GOG 1.3.0.0)"
else
  echo "AlienShooter.exe: MD5 $EXE_MD5, $(stat -c %s "$EXE") bytes: not the tested version (27f467c667b27a2b9fdb5468279f0a04), trying it"
fi
# Game defaults for a new profile: details LOW and shadows off (the GOG script says HIGH and on). Existing profiles keep
# their own settings; the menus' DEFAULT button gives the same values. The original is kept as common_menu.lgc.orig.
LGC=$(find gamedata/Maps -maxdepth 1 -type f -iname common_menu.lgc 2>/dev/null | head -1)
if [ -n "$LGC" ] && grep -q 'GetValI("GraphDetail", 2)\|GetValI("Shadows", true )' "$LGC"; then
  [ -f "$LGC.orig" ] || cp "$LGC" "$LGC.orig"
  sed -i 's/GetValI("GraphDetail", 2)/GetValI("GraphDetail", 0)/g; s/GetValI("Shadows", true )/GetValI("Shadows", false )/g; s/SetNewGraphDetail( 2, false );/SetNewGraphDetail( 0, false );/g; s|SetNewShadows( true/\*CurShadows\*/, true );|SetNewShadows( false/*CurShadows*/, true );|g' "$LGC"
  echo "Game defaults set to details LOW, shadows off ($LGC)"
fi

# fo2.env-style overrides: optional ports/alienshooter2/as2.env, one VAR=value per line (# comments).
if [ -f as2.env ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%#*}"; line="$(echo "$line" | tr -d '\r' | sed 's/^ *//;s/ *$//')"
    case "$line" in *=*) export "$line";; esac
  done < as2.env
fi

# Per console: video driver, and what each system needs (taken from the FlatOut 2 port, where they were tested).
# The game always renders 800x600 (4:3); the port scales it to the screen, with bars on the sides of a wider one.
# The console: /proc/cpuinfo, the device tree's model and compatible strings, and PortMaster's own detection.
MODEL="$(grep -m1 '^Hardware' /proc/cpuinfo 2>/dev/null; tr '\000' ' ' < /proc/device-tree/model 2>/dev/null; tr '\000' ' ' < /proc/device-tree/compatible 2>/dev/null) ${DEVICE_NAME:-}"
echo "Console: $MODEL"
KMS_VT=0
case "$MODEL" in
  *RG34XX*) DEFAULT_DRIVER=mali ;;                                 # Knulli, RG34XX-SP: the tested console
  *R36S*|*r36s*)   # RK3326, 640x480, dArkOSen. Community fix by Coreilabs for the FlatOut 2 port
           # (github.com/coreilabs/flatout2-fix-r36s-darkosEN, MIT): KMSDRM, ALSA, the text console released.
           DEFAULT_DRIVER=KMSDRM; KMS_VT=1
           export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-alsa}" ALSOFT_DRIVERS="${ALSOFT_DRIVERS:-alsa}"
           export SDL_VIDEO_GL_DRIVER="${SDL_VIDEO_GL_DRIVER:-libGLESv2.so}" SDL_VIDEO_EGL_DRIVER="${SDL_VIDEO_EGL_DRIVER:-libEGL.so}"
           export AS2_CPU_BOOST="${AS2_CPU_BOOST:-0}" ;;           # as tested there: the system's CPU maximum
  *Pixel2*) DEFAULT_DRIVER=wayland                                 # ROCKNIX under Sway, GKD Pixel II
           export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/0-runtime-dir}" WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
           export AS2_SWAP_ABXY="${AS2_SWAP_ABXY:-1}" ;;           # its mapping has A/B and X/Y the other way round
  *RG351*) DEFAULT_DRIVER=KMSDRM                                   # dArkOS, RK3326 (RG351P: 480x320 panel mounted rotated)
           export AS2_SWAP_ABXY="${AS2_SWAP_ABXY:-1}" ;;
  *)  # A console nobody has tested: SDL picks the video driver (mali when there is no DRM device).
      DEFAULT_DRIVER=""; [ -e /dev/dri/card0 ] || DEFAULT_DRIVER=mali ;;
esac
[ -n "${SDL_VIDEODRIVER:-$DEFAULT_DRIVER}" ] && export SDL_VIDEODRIVER="${SDL_VIDEODRIVER:-$DEFAULT_DRIVER}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/var/run}"   # PipeWire's socket on Knulli
[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export NFSU2_SHOW_FPS="${AS2_SHOW_FPS:-0}"              # FPS counter at the top (Select + R3 toggles it; AS2_SHOW_FPS=1: on at launch)
export AS2_TWINSTICK="${AS2_TWINSTICK:-1}"              # 1: in game the right stick aims around the player; 0: mouse
# Drawn at 800x600 and scaled to the screen. AS2_RENDER_SCALE=0.8 draws straight at 640x480 (faster, but the game copies
# parts of the picture into its ground textures again and again: they turn blocky; not recommended).
export AS2_RENDER_SCALE="${AS2_RENDER_SCALE:-1}"
export AS2_SHARPEN="${AS2_SHARPEN:-0.6}"                # text sharpening of the 800x600 -> 640x480 scaling (0 = off)

# Wide view (off: the game keeps a 4:3 view anyway): 1 renders 900x600 (3:2), shown at exactly 720x480 without side bars: more of the map in
# game; the menus keep their 800x600 layout, centred. 0: 800x600 (4:3) with bars. The game keeps its
# resolution in Saves/_global.dat (iScreenX/iScreenY): set to match here.
AS2_WIDE="${AS2_WIDE:-0}"
if [ "$AS2_WIDE" = "1" ]; then AS2_W=900; else AS2_W=800; fi
export AS2_RENDER="${AS2_W}x600"
for f in gamedata/Saves/_global.dat gamedata/Saves/_global.dat.bak; do
  [ -f "$f" ] && sed -i "s/iScreenX=[0-9]*/iScreenX=$AS2_W/; s/iScreenY=[0-9]*/iScreenY=600/" "$f"
done
[ -f gamedata/AlienShooter.cfg ] && sed -i "s/^DefaultScreenX=.*/DefaultScreenX=$AS2_W/; s/^DefaultScreenY=.*/DefaultScreenY=600/" gamedata/AlienShooter.cfg

# Update check (AS2_UPDATE_CHECK=0 skips it): the tag of the port's latest release on GitHub, fetched in the background
# while the launcher prepares the game (at most 4 s). Nothing else is sent or downloaded. Offline, nothing is shown.
UPDATE_TMP="/tmp/as2_latest.$$"; UPDATE_PID=""
if [ "${AS2_UPDATE_CHECK:-1}" != "0" ]; then
  (
    URL=https://api.github.com/repos/badcats72/alienshooter2-portmaster/releases/latest
    if command -v curl > /dev/null 2>&1; then curl -fsSL -m 4 "$URL" 2>/dev/null
    elif command -v wget > /dev/null 2>&1; then wget -qO- -T 4 "$URL" 2>/dev/null; fi \
      | sed -n 's/.*"tag_name" *: *"v\{0,1\}\([0-9][0-9.]*\)".*/\1/p' | head -1 > "$UPDATE_TMP"
  ) &
  UPDATE_PID=$!
fi
newer() {  # 0 when the dotted version $1 is newer than $2
  awk -v a="$1" -v b="$2" 'BEGIN { n = split(a, x, "."); m = split(b, y, "."); if (m > n) n = m
    for (i = 1; i <= n; i++) { if (x[i] + 0 > y[i] + 0) exit 0; if (x[i] + 0 < y[i] + 0) exit 1 } exit 1 }'
}

# GPU at its top clock while the game runs (restored on exit). The RG34XX-SP's GPU offers only
# simple_ondemand (no "performance" governor): its minimum frequency is raised to the highest one instead.
CLOCK_STATE=""
for dev in /sys/class/devfreq/*; do
  gov="$dev/governor"; [ -f "$gov" ] || continue
  old=$(cat "$gov" 2>/dev/null)
  if grep -qw performance "$dev/available_governors" 2>/dev/null && wsys "$gov" performance; then
    CLOCK_STATE="$CLOCK_STATE $gov=$old"
  elif [ -f "$dev/min_freq" ] && [ -f "$dev/available_frequencies" ]; then
    top=$(tr ' ' '\n' < "$dev/available_frequencies" | sort -n | tail -1)
    oldmin=$(cat "$dev/min_freq")
    [ -n "$top" ] && wsys "$dev/min_freq" "$top" && CLOCK_STATE="$CLOCK_STATE $dev/min_freq=$oldmin"
  fi
done
# CPU at its top frequency (Knulli caps the RG34XX-SP at 1.512 GHz of its 1.704: the "overclock" gate),
# with the performance governor, while the game runs; restored on exit. AS2_CPU_BOOST=0 leaves the CPU alone.
if [ "${AS2_CPU_BOOST:-1}" != "0" ]; then
  for pol in /sys/devices/system/cpu/cpufreq/policy*; do
    [ -f "$pol/scaling_max_freq" ] || continue
    hw=$(cat "$pol/cpuinfo_max_freq")
    CLOCK_STATE="$CLOCK_STATE $pol/scaling_max_freq=$(cat "$pol/scaling_max_freq") $pol/scaling_governor=$(cat "$pol/scaling_governor")"
    wsys "$pol/scaling_max_freq" "$hw"
    wsys "$pol/scaling_governor" performance
  done
fi

(
  while sleep 10; do
    { date +%T; free -m | sed -n 2,3p; } >> "$GAMEDIR/mem.txt"
    sync
  done
) &
WATCH_PID=$!

VT_STATE=""
cleanup() {
  kill "$WATCH_PID" 2>/dev/null
  for entry in $CLOCK_STATE $VT_STATE; do wsys "${entry%%=*}" "${entry#*=}"; done
  [ -n "$VT_STATE" ] && [ -w "$CUR_TTY" ] && printf '\033c\033[?25h' > "$CUR_TTY"
  sync
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# R36S profile (Coreilabs' fix): the text console released for KMSDRM while the game runs (put back on exit), and the
# game's input read from the first console.
if [ "$KMS_VT" = "1" ] && [ "${AS2_KMS_VT:-1}" != "0" ]; then
  [ -w "$CUR_TTY" ] && printf '\033c\033[?25l' > "$CUR_TTY"
  for bind in /sys/class/vtconsole/vtcon*/bind; do
    [ -r "$bind" ] || continue
    oldbind=$(cat "$bind")
    wsys "$bind" 0 && VT_STATE="$VT_STATE $bind=$oldbind"
  done
  [ -r "$CUR_TTY" ] && exec < "$CUR_TTY"
fi

chmod +x ./as2.aarch64
# The update check's answer (started above): the game shows "Update available" for its first seconds.
if [ -n "$UPDATE_PID" ]; then
  for i in 1 2 3 4; do kill -0 "$UPDATE_PID" 2>/dev/null || break; sleep 1; done
  kill "$UPDATE_PID" 2>/dev/null
  LATEST=$(cat "$UPDATE_TMP" 2>/dev/null); rm -f "$UPDATE_TMP"
  CURRENT=$(./as2.aarch64 --version 2>/dev/null)
  if [ -n "$LATEST" ] && [ -n "$CURRENT" ] && newer "$LATEST" "$CURRENT"; then
    export AS2_UPDATE_AVAILABLE="v$LATEST"
    echo "Update available: v$LATEST (this port: v$CURRENT)"
  else
    echo "Update check: latest release ${LATEST:-unknown (offline, or no release yet)}, this port v${CURRENT:-?}"
  fi
fi
./as2.aarch64 --cap60
echo "exit code $?"
