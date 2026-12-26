#!/bin/bash
# Sega Rally Championship 2 (PC) v3 final BYOF para PortMaster (aarch64). Base exacta v2.7 confirmada en RG40XX H/Knulli, x1 clasico, sin menu propio.
# Recompilacion estatica RetroValou/Sega_Rally_2_PC_Recomp, capa H700 propia:
# SDL3 dummy (mando evdev orden SDL2 + audio ALSA) + EGL fbdev GLES2 en Knulli,
# SDL kmsdrm/GLES2 en ROCKNIX. Datos BYOF en segarally2/gamedata/ (ver GUIA).
# Salir: Select+Start (en el HAL) o menu del juego.
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
[ -f "$controlfolder/control.txt" ] && source "$controlfolder/control.txt"
[ -n "$CFW_NAME" ] && [ -f "$controlfolder/mod_${CFW_NAME}.txt" ] && source "$controlfolder/mod_${CFW_NAME}.txt"
command -v get_controls >/dev/null 2>&1 && get_controls
GAMEDIR=/$directory/ports/segarally2
mkdir -p "$GAMEDIR/conf" "$GAMEDIR/gamedata"
cd "$GAMEDIR/gamedata" || exit 1
[ -s "$GAMEDIR/log.txt" ] && cp -f "$GAMEDIR/log.txt" "$GAMEDIR/log-anterior.txt"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Sega Rally 2 PC v3 final BYOF H700 (base exacta v2.7, x1) ==="
echo "Fecha: $(date) CFW: ${CFW_NAME:-desconocido} Pantalla: ${DISPLAY_WIDTH:-640}x${DISPLAY_HEIGHT:-480} Arch: $(uname -m)"
ls -la "$GAMEDIR/gamedata" | head -30
if [ ! -s "$GAMEDIR/gamedata/SEGA RALLY 2.exe" ]; then
  echo "FALTAN DATOS: prepara tu copia europea EI-1183 con prepare_game.py en el PC"
  echo "y copia el CONTENIDO de SR2_GAME a ports/segarally2/gamedata/"
  echo "de forma que exista segarally2/gamedata/SEGA RALLY 2.exe (ver GUIA-GAMEDATA)."
  sleep 5; exit 1
fi
if [ ! -x "$GAMEDIR/sr2.aarch64" ]; then
  echo "FALTA EL BINARIO sr2.aarch64: esta v1 aun no esta compilada desde los discos."
  sleep 5; exit 1
fi
export LD_LIBRARY_PATH="$GAMEDIR/libs.aarch64:$LD_LIBRARY_PATH"
export HOME="$GAMEDIR/conf"
export SR2_PANEL_W="${DISPLAY_WIDTH:-640}" SR2_PANEL_H="${DISPLAY_HEIGHT:-480}"
export SR2_LANG=es
# v2.3 arreglo blit final alpha=1, base normal: difuso/fog/textura como v1.8,
# sin texonly ni alpha forzado en draws. El FBO tiene alpha parcial (clear
# alpha 0 + draws SRC_ALPHA) y el blit a pantalla lo copiaba; en Mali/fbdev
# eso oscurece. Ahora BLIT_FS escribe vec4(rgb, 1.0).
export SR2_GFX_FAULT=none
echo "v3: como v2.7 confirmada en RG (prototipos depth GLES), sin capturas diagnosticas ni menu propio; x2 probado y descartado por rendimiento."
unset SR2_CAPTURE_DIR SR2_DIAG
# Contexto EGL ES3; base exacta FAST=0 GAMEHLE=0, clasico 100% y todo atajo runtime apagado (como v2.7 confirmada).
export SR2_OPT_DRAW_FAR=100 SR2_OPT_VIEW_FAR=100 SR2_OPT_COURSE_LOD=100 SR2_OPT_LOD_FAR=100
export SR2_OPT_ANISO=0 SR2_OPT_MIPMAPS=0 SR2_OPT_AUTOSAVE=1 SR2_OPT_CATCHUP=2
export SR2_OPT_LIGHT_SHADER=0 SR2_OPT_FREEZE_LIT=0 SR2_OPT_FREEZE=0 SR2_OPT_LIT_DIRECT=0
export SR2_OPT_LIGHT_TG=0 SR2_OPT_LIGHT_SPEC=0 SR2_OPT_LIGHT_CULL=0 SR2_OPT_CKEY_FIX=0
export SR2_OPT_DEFER_LIGHT=0 SR2_OPT_DEFER_TEXGEN=0 SR2_OPT_NATIVE_BG=0
export SR2_OPT_SCENE_CACHE=0 SR2_OPT_COURSE_NATIVE=0 SR2_OPT_VIS_DEFER=0
export SR2_OPT_MERGE_DRAWS=0 SR2_OPT_STATIC_VBO=0 SR2_OPT_COURSE_VBO=0
export SR2_OPT_SHADER_VARIANTS=0 SR2_OPT_FADE_GPU=0 SR2_OPT_UV_CLAMP=0
# Mensajes en espanol: SR2_MSG instalado era ingles; MSG_S es el espanol.
# Menus son imagenes inglesas en discos europeos (asi era), no cambian.
if [ -f "$GAMEDIR/gamedata/MSG_S.dll" ] && [ ! -f "$GAMEDIR/conf/msg-es" ]; then
  cp -f "$GAMEDIR/gamedata/SR2_MSG.dll" "$GAMEDIR/gamedata/SR2_MSG.dll.bak-en" 2>/dev/null || true
  cp -f "$GAMEDIR/gamedata/MSG_S.dll" "$GAMEDIR/gamedata/SR2_MSG.dll" && touch "$GAMEDIR/conf/msg-es" && echo "SR2_MSG -> MSG_S espanol (copia .bak-en)"
fi
case "$CFW_NAME" in
  *ROCKNIX*|*rocknix*)
    export SDL_VIDEODRIVER=kmsdrm SDL_AUDIODRIVER=alsa
    unset SR2_H700_EGL
    echo "ROCKNIX: SDL kmsdrm + GLES2 (sin probar)"
    ;;
  *)
    export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=alsa SR2_H700_EGL=fbdev
    echo "Knulli/otro: SDL dummy + EGL fbdev GLES2"
    ;;
esac
SDL_GAMECONTROLLERCONFIG="${SDL_GAMECONTROLLERCONFIG:-$sdl_controllerconfig}"
if [ ! -f "$GAMEDIR/conf/no-swap-buttons" ]; then
  SDL_GAMECONTROLLERCONFIG=$(echo "$SDL_GAMECONTROLLERCONFIG" | sed -e 's/,a:/,A_SWAP:/;s/,b:/,a:/;s/,A_SWAP:/,b:/;s/,x:/,X_SWAP:/;s/,y:/,x:/;s/,X_SWAP:/,y:/')
fi
export SDL_GAMECONTROLLERCONFIG SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS=1
echo "panel=${SR2_PANEL_W}x${SR2_PANEL_H} lang=$SR2_LANG video=$SDL_VIDEODRIVER audio=$SDL_AUDIODRIVER egl=${SR2_H700_EGL:-sdl}"
echo "SDL_GAMECONTROLLERCONFIG=$SDL_GAMECONTROLLERCONFIG"
ls -la /dev/input 2>/dev/null; grep -E "^N: Name=|^H: Handlers=" /proc/bus/input/devices 2>/dev/null
free -m 2>/dev/null || true
ORIG_GOV=""
if [ -w /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]; then
  ORIG_GOV=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || true)
  for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do echo performance > "$g" 2>/dev/null || true; done
  echo "governor performance (antes: ${ORIG_GOV:-?})"
fi
chmod +x "$GAMEDIR/sr2.aarch64" "$GAMEDIR"/mods/*.so "$GAMEDIR"/libs.aarch64/*.so* 2>/dev/null
command -v pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$GAMEDIR/sr2.aarch64" >/dev/null 2>&1 || true
"$GAMEDIR/sr2.aarch64"
EXIT=$?
echo "Sega Rally 2 exit code: $EXIT"
if [ -n "$ORIG_GOV" ]; then
  for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do echo "$ORIG_GOV" > "$g" 2>/dev/null || true; done
fi
command -v pm_finish >/dev/null 2>&1 && pm_finish >/dev/null 2>&1 || true
exit $EXIT
