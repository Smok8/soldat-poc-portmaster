#!/bin/bash
# OpenSoldat for PortMaster (personal learning port by Smok)
# Twin-stick via gptokeyb: left stick move, right stick aim (mouse).
# Desktop OpenGL is provided by the bundled gl4es (libGL.so.1) on GLES devices.
# A local server with bots is started automatically and the client connects
# to it, so you can play solo offline straight away.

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
  type get_controls >/dev/null 2>&1 && get_controls
fi
DEVICE_ARCH=${DEVICE_ARCH:-aarch64}
BINARY="opensoldat.${DEVICE_ARCH}"
SERVER="opensoldatserver.${DEVICE_ARCH}"

# --- Locate the game directory defensively -----------------------------------
SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
CANDIDATES=""
[ -n "$directory" ] && CANDIDATES="$CANDIDATES /${directory#/}/ports/opensoldat"
[ -n "$SCRIPTDIR" ] && CANDIDATES="$CANDIDATES $SCRIPTDIR/opensoldat $SCRIPTDIR"
CANDIDATES="$CANDIDATES /userdata/roms/ports/opensoldat /roms/ports/opensoldat /storage/roms/ports/opensoldat"

GAMEDIR=""
for d in $CANDIDATES; do
  if [ -f "$d/$BINARY" ]; then GAMEDIR="$d"; break; fi
  if [ -f "$d/opensoldat/$BINARY" ]; then GAMEDIR="$d/opensoldat"; break; fi
done

# --- Open the log before any early exit --------------------------------------
if [ -n "$GAMEDIR" ]; then
  LOGFILE="$GAMEDIR/log.txt"
else
  LOGFILE="/tmp/opensoldat-log.txt"
fi
: > "$LOGFILE" 2>/dev/null || LOGFILE="/tmp/opensoldat-log.txt"
exec > >(tee "$LOGFILE") 2>&1

echo "=== OpenSoldat PortMaster launcher ==="
echo "date: $(date)"
echo "script: $0"
echo "directory var: ${directory:-<unset>}  DEVICE_ARCH: $DEVICE_ARCH  CFW: ${CFW_NAME:-<unset>}"
echo "candidates:$CANDIDATES"
echo "GAMEDIR: ${GAMEDIR:-<not found>}"

if [ -z "$GAMEDIR" ]; then
  echo "ERROR: $BINARY not found in any candidate directory."
  echo "Install the zip through PortMaster (autoinstall) or copy the"
  echo "'opensoldat' folder next to OpenSoldat.sh in ports/."
  exit 1
fi

cd "$GAMEDIR" || { echo "ERROR: cannot cd to $GAMEDIR"; exit 1; }
mkdir -p "$GAMEDIR/home" "$GAMEDIR/home/.local/share" "$GAMEDIR/home/.config"
export HOME="$GAMEDIR/home"
export XDG_DATA_HOME="$GAMEDIR/home/.local/share"
export XDG_CONFIG_HOME="$GAMEDIR/home/.config"
chmod +x "./$BINARY" "./$SERVER" 2>/dev/null

# The client seeds its configs from inside soldat.smod (English, windowed,
# shader pipeline), ignoring the loose configs/ folder. Seed/merge ours into
# the SDL pref path so Spanish menus and 640x480 fixed-pipeline graphics
# actually apply, also on installs already seeded by an earlier version.
USERCFGDIR="$GAMEDIR/home/.local/share/OpenSoldat/OpenSoldat/configs"
mkdir -p "$USERCFGDIR"
[ -f "$USERCFGDIR/client.cfg" ] || cp "$GAMEDIR/configs/client.cfg" "$USERCFGDIR/client.cfg" 2>/dev/null
[ -f "$USERCFGDIR/graphics.cfg" ] || cp "$GAMEDIR/configs/graphics.cfg" "$USERCFGDIR/graphics.cfg" 2>/dev/null
if grep -q '"cl_lang"' "$USERCFGDIR/client.cfg" 2>/dev/null; then
  sed -i 's/.*"cl_lang".*/"cl_lang" "es"/' "$USERCFGDIR/client.cfg"
else
  echo '"cl_lang" "es"' >> "$USERCFGDIR/client.cfg"
fi
for kv in 'r_fullscreen 2' 'r_renderwidth 640' 'r_renderheight 480' \
          'r_screenwidth 640' 'r_screenheight 480' 'r_compatibility 1' \
          'r_swapeffect 1'; do
  key="${kv%% *}"; val="${kv##* }"
  if grep -q "\"$key\"" "$USERCFGDIR/graphics.cfg" 2>/dev/null; then
    sed -i "s/.*\"$key\".*/\"$key\" \"$val\"/" "$USERCFGDIR/graphics.cfg"
  else
    echo "\"$key\" \"$val\"" >> "$USERCFGDIR/graphics.cfg"
  fi
done
# Gamepad playability (v4): seed controls/player configs and migrate
# installs already seeded from soldat.smod by earlier versions.
# - cl_player_team 1: join Alpha automatically instead of being stuck in
#   the team menu as spectator (2 = Bravo, 0 = ask; only added if absent,
#   so editing it in the user config sticks).
# - Jetpack on Space (LT via gptokeyb): upstream binds it to MOUSE3,
#   unreachable on a pad. Flag throw moves Space -> G (R3).
# - cl_sensitivity 0.8 + mouse_scale 5120 (v7): aim slower again;
#   v4 aim was too fast and the view left the character.
# - r_zoom -0.45 (v7, migrated from the v5/v6 -0.3 default; other values
#   edited by the user are left untouched): zoom in for bigger characters
#   on 640x480. 0 = original, -0.6 = max zoom in.
[ -f "$USERCFGDIR/controls.cfg" ] || cp "$GAMEDIR/configs/controls.cfg" "$USERCFGDIR/controls.cfg" 2>/dev/null
[ -f "$USERCFGDIR/player.cfg" ] || cp "$GAMEDIR/configs/player.cfg" "$USERCFGDIR/player.cfg" 2>/dev/null
grep -q '"cl_player_team"' "$USERCFGDIR/player.cfg" 2>/dev/null || \
  echo '"cl_player_team" "1"' >> "$USERCFGDIR/player.cfg"
if grep -q '"Space" "+flagthrow"' "$USERCFGDIR/controls.cfg" 2>/dev/null; then
  sed -i 's/"Space" "+flagthrow"/"Space" "+jet"/' "$USERCFGDIR/controls.cfg"
fi
grep -q '"+flagthrow"' "$USERCFGDIR/controls.cfg" 2>/dev/null || \
  echo '"bind" "G" "+flagthrow"' >> "$USERCFGDIR/controls.cfg"
sed -i 's/"cl_sensitivity" "1"/"cl_sensitivity" "0.8"/' "$USERCFGDIR/controls.cfg" 2>/dev/null
sed -i 's/"r_zoom" "-0.3"/"r_zoom" "-0.45"/' "$USERCFGDIR/graphics.cfg" 2>/dev/null
grep -q '"r_zoom"' "$USERCFGDIR/graphics.cfg" 2>/dev/null || \
  echo '"r_zoom" "-0.45"' >> "$USERCFGDIR/graphics.cfg"
echo "client config: $USERCFGDIR (cl_lang es, 640x480, r_compatibility 1, gamepad controls, auto-join team)"

# Map variety (v6): the default mapslist.txt inside soldat.smod has only
# 5 entries (ctf_Ash, Unlim, Arena2, Bigfalls, ctf_Death), so in CTF the
# vote/rotation effectively offered just ctf_Ash/ctf_Death. The server
# reads configs/mapslist.txt from the game directory (its UserDirectory
# is the binary's directory) and seeds the default there if missing.
# Seed our full 34-map CTF list (configs/mapslist-ctf.txt) when the file
# is absent or still exactly that upstream default; a list edited by
# the user is left untouched.
MAPSLIST="$GAMEDIR/configs/mapslist.txt"
MAPSLIST_NORM=""
[ -f "$MAPSLIST" ] && MAPSLIST_NORM="$(tr -d '\r' < "$MAPSLIST" | sed '/^[[:space:]]*$/d' | tr '\n' ' ')"
if [ ! -f "$MAPSLIST" ] || [ "$MAPSLIST_NORM" = "ctf_Ash Unlim Arena2 Bigfalls ctf_Death " ]; then
  cp "$GAMEDIR/configs/mapslist-ctf.txt" "$MAPSLIST" 2>/dev/null && \
    echo "mapslist: seeded full CTF list (34 maps) to configs/mapslist.txt"
else
  echo "mapslist: keeping existing configs/mapslist.txt"
fi

export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# Desktop OpenGL via gl4es (fixed pipeline, r_compatibility 1 in graphics.cfg).
if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
elif [ -f "${controlfolder}/libgl_default.txt" ]; then
  source "${controlfolder}/libgl_default.txt"
else
  export LD_LIBRARY_PATH="$GAMEDIR/gl4es.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
fi
if [[ ":$LD_LIBRARY_PATH:" == *":$GAMEDIR/gl4es.${DEVICE_ARCH}:"* ]]; then
  export SDL_VIDEO_GL_DRIVER="$GAMEDIR/gl4es.${DEVICE_ARCH}/libGL.so.1"
  export SDL_VIDEO_EGL_DRIVER="$GAMEDIR/gl4es.${DEVICE_ARCH}/libEGL.so.1"
  export LIBGL_NOBANNER=0
  export LIBGL_VSYNC=1
  export LIBGL_ES=1
  export LIBGL_BATCH=1
  export LIBGL_NOERROR=1
  export LIBGL_FASTMATH=1
  unset LIBGL_FB LIBGL_NOVAOCACHE LIBGL_USEVBO LIBGL_GL LIBGL_VERSION
  echo "gl4es env: LIBGL_ES=$LIBGL_ES LIBGL_VSYNC=$LIBGL_VSYNC LIBGL_BATCH=$LIBGL_BATCH"
fi

echo "LD_LIBRARY_PATH: $LD_LIBRARY_PATH"
echo "SDL_VIDEO_GL_DRIVER: ${SDL_VIDEO_GL_DRIVER:-<unset>}"
echo "--- ldd $BINARY ---"
ldd "./$BINARY" 2>&1
echo "--- ldd $SERVER ---"
ldd "./$SERVER" 2>&1
echo "--- launching ---"

for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor /sys/class/devfreq/*/governor; do
  [ -w "$gov" ] && echo performance > "$gov" 2>/dev/null
done
echo "cpu governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo unknown)"

if [ -n "$GPTOKEYB" ]; then
  $GPTOKEYB "$BINARY" -c "$GAMEDIR/opensoldat.gptk" &
elif command -v gptokeyb >/dev/null 2>&1; then
  gptokeyb "$BINARY" -c "$GAMEDIR/opensoldat.gptk" &
else
  echo "WARNING: gptokeyb not found; gamepad will not work."
fi

type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$GAMEDIR/$BINARY"

# Local server with bots (configs/server.cfg: CTF, 4+4 bots).
# PortMaster on Knulli runs as root and upstream refuses to start the
# server as root; OPENSOLDAT_ALLOW_ROOT=1 opts in for this local server
# only (patch 0002-allow-root-env.patch).
# Online play: the 1.8 client has no server browser or main menu of its
# own (that lives in the external launcher), so it must be told where to
# connect. Set OPENSOLDAT_CONNECT="IP" or "IP PORT" (default port 23073)
# to skip the local bot server and connect straight to that server.
# OPENSOLDAT_NO_LOCAL_SERVER=1 alone only starts the client, which then
# initialises and exits cleanly without a -connect target.
SERVER_PID=""
if [ -n "$OPENSOLDAT_CONNECT" ]; then
  CONNECT_IP="${OPENSOLDAT_CONNECT%% *}"
  CONNECT_PORT="${OPENSOLDAT_CONNECT#* }"
  [ "$CONNECT_PORT" = "$OPENSOLDAT_CONNECT" ] && CONNECT_PORT=23073
  echo "Connecting to online server $CONNECT_IP:$CONNECT_PORT..."
  "./$BINARY" -log_level 1 -connect "$CONNECT_IP" "$CONNECT_PORT" "$@"
elif [ -z "$OPENSOLDAT_NO_LOCAL_SERVER" ] && [ -x "./$SERVER" ]; then
  echo "Starting local server with bots..."
  OPENSOLDAT_ALLOW_ROOT=1 "./$SERVER" -net_port 23073 > server.log 2>&1 &
  SERVER_PID=$!
  for i in 1 2 3 4 5 6 7 8 9 10; do
    kill -0 "$SERVER_PID" 2>/dev/null || break
    sleep 1
  done
  if kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "Local server running (pid $SERVER_PID), connecting client..."
    "./$BINARY" -log_level 1 -connect 127.0.0.1 23073 "$@"
  else
    wait "$SERVER_PID" 2>/dev/null; SERVER_EXIT=$?
    echo "WARNING: local server died with code $SERVER_EXIT; starting client only."
    echo "--- server.log (tail) ---"
    tail -n 100 server.log 2>/dev/null
    echo "--- end server.log ---"
    SERVER_PID=""
    "./$BINARY" -log_level 1 "$@"
  fi
else
  "./$BINARY" -log_level 1 "$@"
fi
EXITCODE=$?
echo "OpenSoldat exited with code $EXITCODE"
CLIENTLOG="$(ls -t "$GAMEDIR"/home/.local/share/OpenSoldat/OpenSoldat/logs/consolelog*.txt 2>/dev/null | head -n 1)"
if [ -n "$CLIENTLOG" ]; then
  echo "--- client console log (tail): $CLIENTLOG ---"
  tail -n 80 "$CLIENTLOG" 2>/dev/null
  echo "--- end client console log ---"
fi
if [ -f server.log ]; then
  echo "--- server.log (tail) ---"
  tail -n 50 server.log 2>/dev/null
  echo "--- end server.log ---"
fi

if [ -n "$SERVER_PID" ]; then
  kill "$SERVER_PID" 2>/dev/null
  wait "$SERVER_PID" 2>/dev/null
fi

type pm_finish >/dev/null 2>&1 && pm_finish
exit $EXITCODE
