# Sega Rally Championship 2 (PC) — v3 final BYOF

Recompilación estática de RetroValou
(https://github.com/RetroValou/Sega_Rally_2_PC_Recomp) con capa H700 propia:
SDL3 dummy (mando evdev en orden SDL2 + audio ALSA) y EGL fbdev ES3 en
Knulli; SDL kmsdrm/GLES en ROCKNIX (sin probar).

**Confirmado en hardware en RG40XX H / Knulli**: se ve y se controla bien,
clásico 640×480 (x1). Es la base exacta v2.7 que arregló los gráficos
(prototipos GLES de profundidad), sin menú propio ni capturas de
diagnóstico: el x2 se probó y va peor, no merece la pena.

## Instalación

1. Zip completo a `autoinstall`.
2. Prepara tus discos europeos EI-1183 en inglés con `prepare_game.py` en el PC y copia
   el contenido de `SR2_GAME` a `ports/segarally2/gamedata/` (debe existir
   `gamedata/SEGA RALLY 2.exe`). Paso a paso en la guía de gamedata del post.

## Controles

Stick/cruceta dirección · R2/R acelerar · L2/L frenar · A subir
marcha/confirmar · Y bajar marcha · B freno de mano/atrás · X vista ·
Start inicio · Select atrás · **Select+Start salir**.

**En inglés**: la copia probada en hardware es la europea EI-1183 en
inglés; no consta español ni otras ediciones europeas verificadas.
Clásico 100 %, build exacta sin atajos
FAST/HLE ni mipmaps.

## Si falla

No relances: pasa `ports/segarally2/log.txt` entero, con modelo y firmware.
