# Parches de código — Sega Rally 2 v3

Base: RetroValou/Sega_Rally_2_PC_Recomp commit 762edda (MIT).
Aplicar desde la raíz del repo clonado:

    git checkout 762edda
    git apply parche-hal-sdl3-h700.patch
    git apply parche-gfx-gl-v3.patch

- parche-hal-sdl3-h700.patch: capa H700 en platform/linux/hal_sdl3.c
  (SDL3 dummy mando evdev orden SDL2 + ALSA, EGL fbdev ES3 Knulli,
  kmsdrm ROCKNIX, Select+Start salir, español).
- parche-gfx-gl-v3.patch: platform/gl/gfx_gl.c tal como compiló la
  v2.7/v3 confirmada en RG (incluye diagnóstico/capturas gated por
  SR2_DIAG/SR2_CAPTURE_DIR, apagados en v3, y el arreglo clave:
  prototipos glClearDepthf/glDepthRangef).
- build-h700.sh, glibc-compat.c, hal_sdl3.c: script y fuentes de apoyo.
  Build exacta: FAST=0 GAMEHLE=0 ENHANCED=0 (ver COMO-SE-HIZO.md).
  El lift necesita el exe y las 31 DLL ya parcheadas de la copia
  europea preparada con prepare_game.py (BYOF, no van en el pack).

Verificado: git apply --check de ambos parches sobre 762edda y
git apply --check --reverse del parche gfx tras aplicarlo.
