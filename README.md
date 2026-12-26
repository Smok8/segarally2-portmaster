# 🏁🚗 Sega Rally Championship 2 v3 para PortMaster (BYOF)

¡El Sega Rally 2 de PC de toda la vida, nativo en la pequeña! Campeonato de 10 años, Desert / Mountain / Snowy / Riviera, los WRC de finales de los noventa y ese copiloto cantándote las curvas. Sin emulador y sin Wine: el código x86 convertido a C por recompilación estática (RetroValou) y capa H700 propia para que corra en la consola.

| Portada | En juego | En juego |
| :---: | :---: | :---: |
| [![Portada](screenshots/cover.png)](screenshots/cover.png) | [![En juego](screenshots/screenshot-1.png)](screenshots/screenshot-1.png) | [![En juego](screenshots/screenshot-2.png)](screenshots/screenshot-2.png) |

*Capturas in-game del propio port en RG40XX H (montaje v2.7 del taller); la portada es arte del paquete.*

## 📥 Descarga

**[⬇️ Descargar segarally2-v3.zip](https://github.com/Smok8/segarally2-portmaster/releases/download/v3/segarally2-v3.zip)** — release v3 normal y visible, con la guía y `prepare_game.py` como assets extra.

MD5: `f7ba1e3d77a0e66acfb7a13e908b26d2` · SHA-256: `0a35690748ee04b916c2daf42ef7c806139ce21e6a87c2d404cfd91d0d620551` · Tamaño: 13957662 bytes

## ✨ Qué trae

- 🏆 Campeonato completo de 10 años, contrarreloj, práctica y pantalla partida
- 🇬🇧 **En inglés**: la copia probada es la europea EI-1183 en inglés; no consta español ni otras ediciones europeas verificadas (la edición FX española no sirve para preparar los datos)
- 🎮 Se ve y se controla bien a 640×480 clásico (x1), confirmado en RG40XX H / Knulli; el x2 se probó y va peor
- 🔊 Música ripeada de tu disco 2 y sonido del juego · 💾 guardado automático

## 📥 Instalación (BYOF, tus discos)

No se incluye el juego: necesitas tus dos discos europeos EI-1183 en inglés. Guía completa en [GUIA-GAMEDATA.md](GUIA-GAMEDATA.md).

1. Copia el zip a `ports/autoinstall` de la SD, abre PortMaster y se instala solo.
2. En el PC prepara tus discos con `prepare_game.py` (adjunto en la release) siguiendo la guía.
3. Copia el contenido de `SR2_GAME` a `ports/segarally2/gamedata/` (debe existir `gamedata/SEGA RALLY 2.exe`, sin carpeta intermedia). Ocupa alrededor de 1 GB con la música.

## 🎮 Controles

- **Stick/cruceta:** dirección
- **R2/R:** acelerar · **L2/L:** frenar
- **A:** subir marcha · **Y:** bajar marcha
- **B:** freno de mano · **X:** vista
- **Start:** inicio · **Select:** atrás · **Select+Start:** salir

## 🔧 Cómo se ha hecho

Todo el proceso en [COMO-SE-HIZO.md](COMO-SE-HIZO.md): recompilación estática del exe y las 31 DLL europeas parcheadas por sr2-patcher, Win32/DirectX 6 reimplementados, renderer GLES con EGL fbdev en Knulli y SDL3 propio con botones en orden SDL2, y el arreglo que lo desbloqueó —dos prototipos GLES de profundidad, sin ellos la Mali leía la profundidad como 0 y el coche salía negro—. Compilación en [BUILD.md](BUILD.md), parches en `parches-codigo/`, paquete sin datos del juego en `package/`.

Bases: [RetroValou/Sega_Rally_2_PC_Recomp](https://github.com/RetroValou/Sega_Rally_2_PC_Recomp) y [pairomaniac/sr2-patcher](https://github.com/pairomaniac/sr2-patcher). Código MIT; el juego es de SEGA y no va ningún dato suyo en el zip ni en el repo.

⚠️ ROCKNIX sin probar todavía. Si algo falla, pasa `ports/segarally2/log.txt` entero con consola y firmware, sin relanzar a ciegas.
