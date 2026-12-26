# 📀 Sega Rally 2 — guía paso a paso para preparar tus datos (BYOF)

El zip del port **no lleva el juego**: lo preparas tú en tu PC desde tus
propios discos, con la herramienta `prepare_game.py` del proyecto
RetroValou. Son unos 10 minutos y solo se hace una vez. Sin prisa, paso a
paso. 🐁

## 0. Qué necesitas antes de empezar

- **Tus dos discos europeos de PC en inglés** de Sega Rally Championship 2
  (es la copia probada en hardware; otras ediciones europeas o idiomas
  no están verificadas y no sabemos si funcionan):
  - Disco 1 (instalación): **EI-1183-1**
  - Disco 2 (juego, con las pistas de música): **EI-1183-2**
- Un PC con Windows (la guía está pensada para Windows).
- **Python 3.11 o superior** instalado. Si no lo tienes: instálalo desde
  https://www.python.org/downloads/ y, durante la instalación, marca la
  casilla **«Add python.exe to PATH»**.
- El archivo **`prepare_game.py`**, que va adjunto con esta guía (también
  está en el repo: https://github.com/RetroValou/Sega_Rally_2_PC_Recomp,
  carpeta `scripts/`).

> ⚠️ **Qué NO vale para preparar:** la edición española de FX Interactive
> (traducida y doblada) no sirve para este paso, ni la edición
> *25th Anniversary*, ni discos de Dreamcast/arcade Model 3. La
> herramienta solo acepta los dos discos europeos EI-1183. Si solo tienes
> la FX, este port no se puede preparar con ella.

## 1. Haz imágenes de tus dos discos

La herramienta trabaja con imágenes de disco, no con los CD metidos en la
unidad. Con **ImgBurn** (gratis) en Windows:

1. Mete el disco 1, abre ImgBurn y elige **«Create image file from disc»**.
2. Guarda la imagen en una carpeta nueva, por ejemplo `C:\SR2_DISCS`.
   - Disco 1: vale `.iso` o `.cue` + `.bin`.
3. Repite con el disco 2, en la misma carpeta.
   - Disco 2: **tiene que ser `.cue` + `.bin`**, porque la música va en
     pistas de audio del CD. Un `.iso` del disco 2 no trae la música.

Al final, en `C:\SR2_DISCS` deberías tener las imágenes de ambos discos
(por ejemplo, `Sega Rally 2 (Europe) (Disc 1) (Install Disc).cue/.bin` y
el Disc 2 equivalente). Los nombres exactos dan igual: la herramienta los
reconoce por el contenido.

## 2. Prepara los archivos del juego con prepare_game.py

1. Pon `prepare_game.py` donde quieras, por ejemplo en tu Escritorio o en
   `C:\SR2_DISCS`. No importa la carpeta, importa el comando.
2. Abre una ventana de comandos: pulsa **Win+R**, escribe `cmd` y Enter.
3. Pega este comando y pulsa Enter:

```
py prepare_game.py C:\SR2_DISCS C:\SR2_GAME
```

   - El primer camino es la carpeta con las imágenes de tus discos.
   - El segundo es la carpeta donde se creará el juego preparado
     (`C:\SR2_GAME`; si no existe, la crea sola).
   - Si `prepare_game.py` no está en la carpeta desde la que abres `cmd`,
     pon su camino completo, por ejemplo
     `py C:\Users\tu-usuario\Desktop\prepare_game.py C:\SR2_DISCS C:\SR2_GAME`.

4. Déjala trabajar. La primera vez descarga **sr2-patcher 0.9.1** (MIT,
   verificado por SHA-256), instala el juego en `C:\SR2_GAME`, ripea las
   13 pistas de música del disco 2, aplica los parches y comprueba cada
   archivo uno a uno (exe europeo, MUSASHI, BINDATA, música, DLLs…).
5. Cuando termine bien, la última línea dice:

```
[prepare_game] done: C:\SR2_GAME is the port's game folder.
```

   Esa carpeta `C:\SR2_GAME` es la que va a la consola.

**Si no tienes el disco 2** (o no quieres música), añade `--no-music` al
final del comando: el juego funcionará sin banda sonora.

```
py prepare_game.py C:\SR2_DISCS C:\SR2_GAME --no-music
```

**Errores típicos en este paso:**

- *No reconoce los discos / los rechaza*: casi seguro no son los europeos
  EI-1183 (FX, aniversario, otra región). Revisa el punto 0.
- *«No filesystem in …bin»*: la imagen está dañada o el `.cue` apunta a un
  `.bin` que no es el suyo. Vuelve a ripear ese disco con ImgBurn.
- *«py no se reconoce»*: Python no está en el PATH. Reinstálalo marcando
  «Add python.exe to PATH», o usa `python` en vez de `py`.

## 3. Copia el juego preparado a la consola

1. Instala primero el port: zip completo `segarally2-v3.zip` a la carpeta
   `autoinstall` de la tarjeta, y enciende la consola una vez para que se
   instale (o descomprime el parche encima de `ports/` si ya lo tenías).
2. Con la tarjeta en el PC (o por red), copia **el contenido** de
   `C:\SR2_GAME` dentro de:

```
ports/segarally2/gamedata/
```

3. Comprueba que existe exactamente este archivo (sin carpeta intermedia):

```
ports/segarally2/gamedata/SEGA RALLY 2.exe
```

   - ✅ Bien: `gamedata/SEGA RALLY 2.exe`, `gamedata/music/…`, las DLL…
   - ❌ Mal: `gamedata/SR2_GAME/SEGA RALLY 2.exe` (sobra un nivel).
4. La carpeta `music` tiene que copiarse entera (ahí va la banda sonora).
   Los archivos `*.bak` puedes dejarlos fuera, no hacen falta.
5. En total ocupa **alrededor de 1 GB** con la música. Deja sitio en la
   tarjeta.

## 4. A jugar

Lanza **Sega Rally Championship 2** desde PortMaster. **El juego se ve
en inglés**, como la copia europea EI-1183 probada en hardware: no consta
español en esta versión ni que otras ediciones europeas funcionen.

🎮 Stick/cruceta dirección · R2/R acelerar · L2/L frenar · A subir marcha ·
Y bajar marcha · B freno de mano · X vista · Start inicio · Select atrás ·
**Select+Start salir**

## 5. Si algo falla

- **Pantalla con «FALTAN DATOS»**: no existe
  `ports/segarally2/gamedata/SEGA RALLY 2.exe`. Revisa el punto 3, casi
  siempre sobra o falta un nivel de carpeta.
- **Sin música**: el disco 2 se ripeó como `.iso` o se usó `--no-music`.
  Repite los pasos 1-2 con `.cue` + `.bin` del disco 2.
- **Cualquier otra cosa**: no relances. Pasa el archivo
  `ports/segarally2/log.txt` entero, diciendo tu modelo de consola y
  firmware. Con eso se ve qué ha pasado de verdad.
