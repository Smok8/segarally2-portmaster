# Sega Rally Championship 2 (PC) en H700 — cómo se hizo (en curso)

Fecha: 2026-12-26. Estado: **preparado hasta el muro de los discos; sin
binario todavía, sin probar en RG.**

## Base

- RetroValou/Sega_Rally_2_PC_Recomp, clonado en `Sega_Rally_2_PC_Recomp/`,
  commit `762edda` (merge switch-port). Licencia MIT del código; sin datos
  del juego en el repo.
- Recompilación estática del exe/DLL europeos Pentium III parcheados por
  sr2-patcher 0.9.1. Win32/DirectX 6 reimplementados, renderer en el
  subconjunto OpenGL 2.1 / GLES 2.0, SDL3 en Linux, Vita y Switch ya
  funcionando según el proyecto.
- Solo acepta la edición europea EI-1183. Se intento texto en espanol con
  `SR2_LANG=es` / copia MSG_S, pero se confirma en hardware: (2026-12-26) que su
  copia europea en ingles se ve EN INGLES: no afirmar espanol en
  portada/post/guia/README. Otras ediciones europeas sin verificar.
  Voces dobladas FX: trasplante por verificar, no prometido.

## El muro exacto

El binario se genera levantando el exe y las DLL parcheados
(`generated/pcrecomp/`, nunca en el repo). Sin los discos del taller no hay
lift ni binario: `scripts/build.py` exige `games/Raw_Comparison/` y
`extern/` (pcrecomp parcheado, venv, SDL3). No hay release publicada del
proyecto de la que sacar un binario Linux/aarch64.

Siguiente paso: Smok prepara `SR2_GAME` con `prepare_game.py` desde sus
discos europeos y sube solo el exe + 10 DLL parcheados (lista en
`GUIA-GAMEDATA.md`, pocos MB). Con eso: setup parcial, lift, build H700,
paquete v1 completo y prueba en RG.

## Verificado en host (2026-12-26)

- Tests unitarios del repo: cmake + ctest, **6/6 passed** (sr2trace, dx6,
  prof, types, color, replay_metrics).
- `h700/hal_sdl3.c` adaptado compila syntax-only aarch64 con headers SDL3
  propios; `platform/gl/gfx_gl.c` también.
- Launcher `bash -n`, `port.json` JSON válido (versión esquema 4, exp:false),
  `gameinfo.xml` XML válido apuntando a `./segarally2/cover.png`.
- Cover 640×480 arte original PC entero sin recorte, idéntica en raíz,
  carpeta y screenshot.

## Adaptación H700 (`h700/hal_sdl3-h700.patch`)

Sobre `platform/linux/hal_sdl3.c`:

- Knulli/Mali fbdev: SDL3 no tiene driver fbdev, así que SDL va dummy
  (mando evdev en orden SDL2 + audio ALSA, libSDL3 propio de OpenCMR2/CTR) y
  el contexto GLES2 es EGL fbdev propio por dlopen de `libEGL.so.1`
  (`SR2_H700_EGL=fbdev`, patrón OpenCMR2). Present por `eglSwapBuffers`,
  tamaño de panel fijo `SR2_PANEL_W/H`, sin resize de ventana.
- ROCKNIX: SDL kmsdrm + contexto GLES2 de SDL (sin probar).
- Select+Start sale limpio en el propio HAL (sin gptokeyb: en Kero su kill
  dejaba controles muertos cuando no alcanzaba el proceso).
- Audio: stream SDL3 sobre ALSA (`SDL_AUDIODRIVER=alsa`).
- Mando: SDL gamepad nativo, mapping PortMaster con swap a/b x/y reversible
  (`conf/no-swap-buttons`), botones por etiqueta física documentados.
- Idioma: en ingles en la copia EI-1183 probada (el intento
  `SR2_LANG=es`/MSG_S no dio espanol visible). Clasico: distancias 100 %, aniso 0, autosave 1,
  catchup 2, governor performance con restauración.

## Build aarch64 (`h700/build-h700.sh`)

Cuando existan `generated/` y `extern/`: copia el HAL adaptado, make de
`platform/linux` con `CC=aarch64-linux-gnu-gcc`, `FAST=1 GAMEHLE=1
ENHANCED=0`, ventana guest 128 MB (`RECOMP_GUEST_WINDOW=0x8000000`, como
Vita, para 1 GB), SDL3 propio enlazado con rpath `$ORIGIN/libs.aarch64`,
stub `libGLESv2.so` solo para enlazar (en la RG manda el blob/Mesa), mods
DLL como `mods/*.so` junto al binario. Salida a
`package/segarally2/sr2.aarch64` + `mods/`.

Riesgos al compilar el lift aarch64 (del propio proyecto en Switch):
GCC AArch64 con el C generado, shaders de 32 luces en Mali, y el tamaño del
binario/mods. Se caza compilando, con calma.

## Paquete

Layout patrón CTR: metadatos en raíz del zip (`port.json`, `gameinfo.xml`,
cover/screenshot), `SegaRally2.sh` + carpeta `segarally2/` con cover,
README, `libs.aarch64/libSDL3.so.0` + licencia, `gamedata/.keep`,
`conf/.keep`, `mods/.keep`. Sin COMO-SE-HIZO ni datos del juego en el zip.
El zip actual es esqueleto v1 **sin binario**: el lanzador lo dice claro y
sale limpio si falta `sr2.aarch64` o los datos.

## Actualización 2026-12-26 (exe + pack del taller)

- MD5 exe y 10 DLL parcheadas exactos del objetivo eu-p3
  (manifest/builds.toml). Lift exe 632.684 líneas C + 16 DLL presentes.
- **Faltan 14 módulos** no incluidos en el primer pack: Champagn, MainMode,
  MSelect, SegaLogo, VendorLogo, MSG_E/F/G/I/J/S, SR2_MSG, PASSWORD,
  miscdll, spcArcdll. Sin ellos el juego fallará al cargar esas pantallas;
  hay que subir todas las DLL de SR2_GAME (raíz + MUSASHI) y reliftar.
- Build aarch64 OK: FAST/GAMEHLE, ventana guest 128 MB, SDL3 propio,
  EGL fbdev GLES2, glClearDepth/glDepthRange -> f, compat isoc23/fmod,
  GLIBC máximo 2.34, RUNPATH $ORIGIN/libs.aarch64, strip.
- Zip v1 experimental 9,4 MB SHA-256
  e2b9bf54165bb918984938b324613cbd40f759ae972e778c18d027ae141d4725
  (binario + 16 mods; incompleto hasta los 14 módulos). NO PUBLICAR.

## Actualización 2026-12-26 (pack completo, v1 completa)

- Se subió pack completo (todas las DLL raíz + MUSASHI). Eran **15**
  módulos los que faltaban, no 14: Champagn, MainMode, MSelect, SegaLogo,
  VendorLogo, MSG_E/F/G/I/J/S, SR2_MSG, PASSWORD, miscdll, spcArcdll.
- Lift de los 15 OK (líneas C: Champagn 181.326, MainMode 148.145,
  MSelect 257.121, SegaLogo 139.439, VendorLogo 137.647, MSG_* y SR2_MSG
  26.832 cada uno, PASSWORD 70.469, miscdll 26.296, spcArcdll 204.262).
- Build aarch64 incremental OK (exit 0): binario 9,9 MB + **31 mods** .so,
  GLIBC máximo 2.34, RUNPATH $ORIGIN/libs.aarch64, NEEDED SDL3/GLESv2/m/c.
- Zip v1 completa autoinstall sin "menu" en el nombre, post NO PUBLICAR
  hasta prueba en RG del taller (arranque, imagen, sonido, mando, idioma,
  Select+Start). ROCKNIX sin probar.

## v1.1
Log RG limpio exit0, Mali-G31 GLES3.2, lang es 0x040a, música stream.
Menus imagenes inglesas europeas; SR2_MSG->MSG_S (sin espanol visible
en hardware, correccion 2026-12-26). LIGHT_SHADER=0,
FREEZE_LIT=0, distancias 200%, aniso1. conf/classic, conf/gpu-light.


## v1.2 (sin probar RG)

Fotos/log v1.1: coche negro persistió con light_shader=0 (CPU lighting shader off en log), horizonte cortado/difuminado. Diagnóstico: fog del juego no escala con draw_far (docs upstream course.md), 200% dibuja escenografía fogueada plana; mipmaps trilinear difumina lejos. V1.2 distancia 150%, mipmaps/aniso off, freeze/lit_direct/light_tg/light_spec/light_cull/ckey_fix off (atajos FAST sospechosos difuso negro), conf/fast revierte, conf/classic 100%. NO PUBLICAR.

## v1.3/v1.4 diagnóstico coche negro (2026-12-26)
v1.2 seguía negro: log CPU lighting shader off, pero defer_light/defer_texgen seguían activos (carrocerías 0x1000cd30), también scene_cache/course_native/merge_draws/static_vbo/course_vbo/shader_variants. v1.3 mismo binario, todo runtime off y clásico 100%. v1.4 build exacta FAST=0 GAMEHLE=0 ENHANCED=0, -O1 -fno-strict-aliasing, LIFTDEF MEM_PLAIN/LOCAL_REGS como Vita/Switch, clásico 100%. Horizonte: fog no escala con draw_far; 150/200% dibuja escenografía fogueada plana, clásico lo evita.

## v1.5 ES3+diag (2026-12-26)
v1.4 exacta seguia coche negro + mitad superior carrera mal en RG (log-3374cad2, salida 0, Mali-G31 GLES3.2, sin errores GL): no HLE/fast/defer/fog-distancia. Sospecha principal: contexto EGL ES2 aplica reglas ES2 de texturas (NPOT+REPEAT = incompleta negra); desktop/vitaGL/Mesa no lo sufren y el renderer no trata NPOT (gfx_gl.c solo mipmaps POT). v1.5: contexto ES3 primero (renderable ES3, shaders ES1.00 validos), fallback ES2, log config EGL real RGBA/depth/stencil, log texturas NPOT y estadisticas por draw 3D (difuso negro/medio, NPOT+wrap, blend/fog). Parche en h700/hal-es3-v15.patch y h700/gfx_gl-v15-diag.patch. Sin probar en RG; post NO PUBLICAR.

## v1.6 fault-diag (2026-12-26)
v1.5 ES3 entro (log-4f3038d0: EGL config RGBA8888 renderable 0x45 es=3, contexto ES3, Mali-G31 GLES3.2, salida 0) y mismos errores: NPOT/ES2 descartado. El diag no imprimio ni NPOT ni stats (umbral 3000 draws xform=1 no alcanzado o sin NPOT). v1.6: modos fault por marcador conf/fault-* (whitediff=difuso blanco, texonly=solo textura sin difuso/fog, nofog, notex), diag cada 300 draws con fflush. Separa textura vs difuso vs fog en una foto por modo. Post NO PUBLICAR.

## v1.7 diag automatica whitediff (2026-12-26)
Log v1.6 del taller (log-4877eb64): sin marcador fault-* y ni una linea
[diag]: probo v1.6 normal, mismos errores y segunda carrera peor. Ademas el
diag v1.5/v1.6 solo contaba xform==1, que en la build exacta no aparece
(draws xform 0/2): por eso nunca imprimio. v1.7: whitediff AUTOMATICO por
defecto en binario y lanzador (conf/no-whitediff apaga, conf/fault-* sustituye),
stats de TODOS los xform (difuso medio/negro, fog/blend/zoff/zwriteoff,
NPOT+wrap, UV, rango posiciones/w/NaN), uploads/frees/reuploads/cambios de
tamano de textura, draws fondo grandes (>=256x128) con estado completo,
rects scissor distintos/no-full, clears distintos, top-10 combos de estado
(xform/tex_blend/blend/z/cull/fog/ckey/spec/wrap/bucket textura) y estado GL
real al fin de frame (FBO/programa/textura/viewport/scissor/depth/blend/cull/
error). Resumen [diag17] por segmento: al empezar carrera (20 frames pesados
>=60 draws no-2D), al terminar (180 frames ligeros) y periodico cada 600
presents + present 120, para comparar carrera 1 vs 2. Parche acumulado en
h700/gfx_gl-v17-diag.patch. Build exacta FAST=0 GAMEHLE=0, ES3, clasico 100%.
Ojo build: rpath necesita '$$ORIGIN' para make (con $ORIGIN sale RIGIN).
Sin probar en RG; post NO PUBLICAR.

## v1.8 depth24 (2026-12-26)
Log/fotos v1.7 del taller (log-1dba94d7): whitediff activo y coche negro
igual (primera carrera Celica negro, horizonte banda cortada); segunda
etapa solo fondo agua/montana sin pista ni coche, HUD lavado. Diag17:
ES3 real Mali-G31, salida 0, sin errores GL, todo xform=0, NPOT+wrap=0,
scissor unico full 640x480, clears full, glstate sano. Difuso descartado
por whitediff; NPOT/ES2, FAST/HLE/defer y fog-distancia ya descartados.
Lectura nueva: el fondo escribe depth (combos z1/4/1 LEQUAL+write) y la
escena pierde contra el en Mali: FBO era GL_DEPTH_COMPONENT16 (desktop/
vitaGL/Mesa con mas precision efectiva). Segunda etapa fondo pantalla
completa = escena entera depth-fail; primera, banda horizonte y base
carroceria tapada por capas negras/decal. V1.8: target RGBA8 +
DEPTH_COMPONENT24 en ES3 (16 solo fallback ES2), log target/depth,
colores normales (fault none), diag18 stats textura grande
(alpha0/black/mean) y mean-diffuse con alpha. Parche acumulado
h700/gfx_gl-v18-depth24.patch. Sin probar en RG; post NO PUBLICAR.

- v1.8 depth24 entro (log 57554a46) y mismo fallo: depth descartado. Diag18 texturas alpha parcial, tb4 modulate-alpha + blend SRC_ALPHA/INV en casi todo: sospecha alpha oscurece. v1.9 opaque-diag automatica alpha fragmento=1 tras textura (binario parcheado mismo tamano por falta cross-gcc en sesion; fuente fault=opaque guardada en gfx_gl.c).

- v2.0 alpha-selectivo: v1.9 era whitediff+opaque (blanco global, coche algo mejor). v2.0 difuso normal, alpha=1 solo draws sin colour-key; specular off en binario parcheado.

- v2.0 en RG (log 053b25ce) mas roto: alpha=1 sin colour-key no es arreglo.
  v2.1 diag21 automatica SIN cambiar imagen: build exacta recompilada desde
  fuente (specular normal, SR2_GFX_FAULT=none forzado, marcadores fault-*/far150
  ignorados, clasico 100%, ES3 depth24). Solo registro [diag21] por segmento/
  carrera: categorias all/bg (tex>=256x128, nv<=8)/body-like (spec on, ck0,
  tex>=128x128, nv>8)/other; media de medias por draw (muestra <=64 vertices)
  de specular RGBA y difuso RGBA, black/white-spec, fogmean/rango y conteo
  NaN/Inf en fog de vertice, UV, posicion y campos float de iluminacion/estado
  (hal_light completo + fog_start/end/z/fade). Ejemplos bg/body por tex/nv.
  Parche acumulado h700/gfx_gl-v21-diag.patch. Sin probar en RG; NO PUBLICAR.

- v2.1 en RG (log f908ddfb): ES3/depth24, salida 0, sin errores GL.
  Specular cero en TODO (mean-spec 0,0,0,0; black-spec = draws en cada
  segmento; solo alpha medio 6 en un segmento de carrera), NaN/Inf 0/0 en
  fog/UV/posicion/iluminacion en todos los segmentos. Difuso carroceria-like
  ~200,200,200 (ejemplos nv=554/305 tex256) y fondo ejemplos diffmean 7,7,7
  o 255. Fog de carrera es lineal (fog1=HAL_FOG_LINEAR, fog_k sobre eye
  depth), no de vertice: el alpha del specular no manda. Specular/NaN
  descartados como causa; specular cero es lo esperado (juego pre-lit,
  specular off en dx6). Queda textura/UV/alpha contra difuso/fog.
  v2.2 texonly-diag automatica: mismo binario v2.1, launcher
  SR2_GFX_FAULT=texonly (fault=3: c=vec4(t.rgb,ta), fog apagado en shader).
  Nunca probado de verdad (v1.6 marcadores no creados). Si coche sigue negro
  => textura/UV/alpha-blend; si se ve bien => difuso/fog. Sin probar; NO PUBLICAR.

- v2.3 blit-alpha1 (2026-12-26): base normal otra vez
  (SR2_GFX_FAULT=none, difuso/fog/textura como v1.8, clasico 100%, ES3
  depth24, build exacta FAST=0 GAMEHLE=0 recompilada incremental exit 0,
  log work/build-v23.log). Unico cambio de imagen: BLIT_FS del present
  final escribe vec4(rgb, 1.0) en vez de copiar el alpha del FBO. Motivo:
  el FBO se limpia con alpha 0 (diag17 clears argb=00000000) y los draws
  SRC_ALPHA dejan alpha parcial; si la superficie fbdev/Mali lo usa,
  oscurece coche/fondo aunque RGB sea correcto. Parche
  h700/gfx_gl-v23-blit-alpha1.patch. Completa segarally2-v2.3.zip
  SHA-256 f8cd12e74a0eccd63431721a9381eec62d5c2cf7b58c333e547b8e3ff5b6a6b6;
  parche v2.2->v2.3 encima ports/
  segarally2-parche-v2.2-a-v2.3.zip SHA-256
  4569b08b693867da48306802024aafd970a1bc82d75ceadb25a3e861c7d44f3e.
  Sin probar en RG; NO PUBLICAR.

v2.4 captura-FBO (2026-12-26): v2.3 blit alpha=1 probada en RG exactamente
igual (coche negro/fondo mal), alpha de presentacion descartado. Sin cambiar
imagen: captura automatica read-only del FBO resuelto (tras resolve(), antes
del blit) en PPM P6 a segarally2/capturas/ via SR2_CAPTURE_DIR, cada 300
presents + carrera +240/+960, max 24, con stats RGBA/black/alpha en log
[captura]. Parche h700/gfx_gl-v24-capture.patch, build exacta incremental
exit 0 (work/build-v24.log). Comparar PPM interno contra foto panel separa
FBO ya negro (draws/textura) de presentacion/scanout.

v2.5 tex10-orden (2026-12-26): capturas FBO v2.4 del taller (23 PPM,
log 5fd1d636) confirman FBO interno ya con coche negro/fondo mal;
presentacion/scanout descartado. Tex id10 se reutiliza (menu alpha0 48.7%
mean 50,47,52,131; carrera1 opaca mean 145,124,124; antes de etapa2
alpha0 69.4% black 69.5% mean 21,22,16,78). Sin cambiar imagen: volcado
automatico de cada subida id10 a capturas/tex-id10-NN-present-race-WxH.ppm
RGB + -alpha.ppm (max 40, stats/hash FNV [tex10] en log) y orden de draws
por frame [orden25] en los presents de captura (periodic300 y carrera
+240/+960): categorias BG (tex>=256x128 nv<=8), BODY (spec ck0 tex>=128
nv>8), MODEL (tex>=128 nv>8 resto), CLEAR; conteos, first/last,
transiciones y lista de eventos (seq/tex/nv/estado/diffmean, truncada 128).
Parche acumulado h700/gfx_gl-v25-tex10-orden.patch, build exacta
incremental exit 0 (work/build-v25.log). Completa segarally2-v2.5.zip
SHA-256 5bdbb0b6490b41c7bfcdce719a711b2a6fe20fe42a8dadceaf71cc6e5c47b5ab;
parche v2.4->v2.5 segarally2-parche-v2.4-a-v2.5.zip SHA-256
d8ef30d5b76efa8bce0d321085012e1b0fd2a5690d18d7ab5aa33204180348d6.
Sin probar en RG; NO PUBLICAR.

v2.6 diag-uv-tex10 (2026-12-26): v2.5 en RG (log d8ff77e8, capturas
cc0793fb) confirma atlas tex10 de carrera/transmision correcto y opaco
(Peugeot 306 Maxi, mean 147,143,166,255) y BODY tex10 nv=584/296
diff=200 en Select Transmission/Name Entry con coche negro en FBO; en
carrera el coche va con tex59. Sin cambiar imagen: diag26 automatica
(max 16 sondas, >=300 presents o cambio de race) en draws BODY tex10:
copia CPU de la ultima subida id10, UV de vertices (rango/media/fuera/
histograma 4x4), muestreo CPU nearest del atlas en esos UV (orientacion
GL y V invertida, mean/black/alpha0), binding real GL (unidad activa,
bound vs textures[10], programa, u_tex, params, atributo A_UV
en/size/type/norm/stride/buf/ptr) y readback GPU de textures[10] via FBO
temporal restaurado (PPM tex-id10-gpu en capturas/, hash/mean/black/
alpha0, texels distintos de CPU y muestreo GPU en los mismos UV).
Lectura: CPU-sample negro = UV a zona negra o V invertida; CPU bien y
GPU distinto = subida/binding; ambos bien y coche negro = shader/atributo.
Parche acumulado h700/gfx_gl-v26-diag.patch, build exacta incremental
exit 0 (work/build-v26.log, solo warnings conocidos). Completa
segarally2-v2.6.zip SHA-256
61bbc23e1f064f50937dbd9e1d9345d855ce6b1ce6d91c30ffc5ad278ad2628c;
parche v2.5->v2.6 segarally2-parche-v2.5-a-v2.6.zip SHA-256
0d0d5bd77c8a95c645f722fbb2451aaf17e15c8915e0209bea9133cd9dbc7be0.
Sin probar en RG; NO PUBLICAR.

v2.7 depth-prototipos (2026-12-26): v2.6 en RG (log 2bb3b131,
capturas 2acf540f) descarta UV/textura/binding: BODY tex10 nv584,
UV u=0..1 v=0.004..1 mean 0.605,0.521 out=0; muestreo CPU atlas
mean 149,145,170,255 black 2.1% alpha0 0%; binding bound=13=
textures[10], u_tex=0, atributo UV stride36 offset24 correcto;
readback GPU tex10 hash 2bfa8daf = CPU, mean 147,143,166,255.
Causa raiz encontrada en warnings de build: glClearDepthf y
glDepthRangef se llamaban sin prototipo (macro H700 sobre nombres
desktop). Sin prototipo C promueve float a double; en AArch64 el
callee GLES lee s0/s1 (mitad baja del double): 1.0 double tiene
mitad baja 0, asi que clear depth=0 y depth range 0..0. Toda la
escena colapsaba a depth 0 y ganaba el ultimo draw LEQUAL: coche
tapado/negro, banda horizonte y segunda etapa solo fondo. Arreglo
unico v2.7: prototipos void glClearDepthf(float) y
void glDepthRangef(float,float) antes de las macros. Verificado en
desensamblado: fmov s0,#1.0 antes de glClearDepthf y ldr s0/s1
antes de glDepthRangef; build exacta incremental exit 0 sin
warnings implicit (work/build-v27.log), GLIBC max 2.34. Capturas
FBO/diag26 siguen activos para verificar en RG. Parche acumulado
h700/gfx_gl-v27-depth-prototipos.patch. Completa
segarally2-v2.7.zip SHA-256
e3438ef42b2f645bc462beed0f3d4f35074a48bacb905524c0f4fc49c96661bd;
parche v2.6->v2.7 segarally2-parche-v2.6-a-v2.7.zip SHA-256
b17535c008c4a9f9489def0e80bd0892e61382e13ad4556b1314ea2b3abb74db.
Sin probar en RG; NO PUBLICAR.

## v2.8 (2026-12-26) — rápida + menú Select+Y, en pruebas
- v2.7 confirmada en RG40XX H; capturas montaje capturas-v27-montaje.png.
- Build FAST=1 GAMEHLE=1 ENHANCED=0 (h700/build-h700.sh). En esta sesión
  no había aarch64-linux-gnu-gcc en PATH: wrapper clang --target=aarch64
  --sysroot=frogatto arm64-prefix (gcc13) -fuse-ld=lld -mno-outline-atomics
  + libgcc.a whole-archive (outline atomics de objetos gcc) + strip-all;
  mods strip con llvm-strip. GLIBC máx 2.34, RUNPATH $ORIGIN/libs.aarch64.
- Diag17/18/21/25/26 y capturas solo con SR2_DIAG=1 (conf/diag).
- Menú en platform/gl/gfx_gl.c mn_*: pausa en present redibujando frame+
  panel, fuente 3x5 propia, Select+(WEST|NORTH) abre/cierra, cruceta/stick
  navega, B cierra, SALIR+A cierra. Resolución: gl_host_render_size x1/x2
  (render_size_update recrea target). Filtro: MIN/MAG del target al
  presentar. FPS: EMA de presents, texto pequeño. Distancia/detalle:
  conf/port.cfg -> launcher SR2_OPT_* al arrancar (upstream cachea).
  Persistencia conf/port.cfg vía SR2_MENU_CFG.
- Parche código acumulado: h700/gfx_gl-v28-menu.patch.

## v2.8 crash y v2.9 minima (2026-12-26)
v2.8 (FAST/HLE + menu + distancia/detalle 150 + 31 mods nuevos) crasheo segfault 139 en seleccion de coche (MSelect), justo tras activar freeze/static_vbo/fade_gpu/light_shader; demasiados cambios a la vez. v2.9 = build exacta v2.7 confirmada en RG (FAST=0 GAMEHLE=0, atajos runtime off, mods exactos v2.7) + solo menu Select+Y en gfx_gl.c y distancia/detalle desde conf/port.cfg con defecto 100. Rollback v2.8->v2.7 tambien preparado. FAST/HLE queda por aislar despues, de uno en uno.

## v3 final (2026-12-26) — SE PUEDE PUBLICAR
se probó en hardware: v2.9 (exacta + menu Select+Y): x2 va peor y no merece la
pena; pasa del menu. v3 = base exacta v2.7 confirmada en RG40XX H/Knulli
(binario sr2.aarch64 y 31 mods byte a byte v2.7, SHA binario
6303ee6ed4cea0a8d5f0f6a4e283ebb2bebe23379c2e2d3d66bd3588dbd5be46),
x1 clasico 640x480, sin menu propio. Unico cambio de lanzador: ya no
exporta SR2_CAPTURE_DIR/SR2_DIAG (sin capturas FBO diagnosticas ni
tirones de captura; imagen identica) + README/port.json/gameinfo v3.
Completa autoinstall segarally2-v3.zip SHA-256
a803185042c7271955dce54323ce5489bf2e08885a5b16c97bc8798fbb8a3bfc;
parche v2.9->v3 encima de ports/ (lanzador+binario+31 mods exactos)
SHA-256 7e152fa3134b6da0aed0f4ac1902b460c234dd792684c7bfa9ce459031d17522;
parche v2.7->v3 (solo lanzador+README) SHA-256
c8c6978fafda2c5264fea560a9a49212c7d476daede1b747d3b66ef2943c4605.
Post SE PUEDE PUBLICAR con mimo, guia BYOF paso a paso con
prepare_game.py (discos europeos EI-1183), portada publicar v3.
ROCKNIX sin probar. Nada subido por Mini.

Correccion idioma v3 (2026-12-26): la portada decia
"Mensajes en espanol" y era error. Su copia europea EI-1183 es en
ingles y el juego se ve en ingles; no sabemos que otras ediciones
europeas/idiomas funcionan. Corregidos portada publicar (ahora
"En ingles - copia probada"), post, GUIA-GAMEDATA, README del zip,
port.json y gameinfo.xml; reempaquetados completa/parches v3 con los
mismos nombres (hashes nuevos arriba) y pack git. Binario, mods y
lanzador sin tocar: solo textos/metadatos.

Portada nombre nuevo (2026-12-26): la correccion de
idioma se entrego con el mismo nombre de archivo y su cliente mostro
la imagen anterior en cache ("parte azul esta igual"). La portada
vigente es portada-publicar-segarally2-v3-ingles-final.png, verificada
visualmente: panel azul "En ingles - copia probada", con franja a
cuadros abajo para distinguirla de la anterior. Post y pack git
actualizados a ese nombre; no reutilizar el nombre viejo.
