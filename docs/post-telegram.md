# 🏁 SEGA RALLY CHAMPIONSHIP 2 (PC) — v3 final
## ✅ SE PUEDE PUBLICAR — confirmado en hardware en RG40XX H / Knulli (2026-12-26)

![Portada](portada-publicar-segarally2-v3-ingles-final.png)

¡El Sega Rally 2 de PC de toda la vida, nativo en la RG! 🚗💨
Campeonato de 10 años, Desert / Mountain / Snowy / Riviera, los WRC de
finales de los noventa y ese copiloto cantándote las curvas. Sin emulador
y sin Wine: el código x86 convertido a C por recompilación estática
(RetroValou) y capa H700 propia para que corra en la consola.

✨ **Lo que trae esta v3**
- 🏆 Campeonato completo de 10 años, contrarreloj, práctica y pantalla partida
- 🇬🇧 **En inglés**: la copia probada en hardware es la europea EI-1183
  en inglés; no consta español ni otras ediciones europeas verificadas
- 🎮 Se ve y se controla bien a 640×480 clásico (x1), confirmado en RG40XX H
- 🔊 Música ripeada de tu disco 2 y sonido del juego
- 💾 Guardado automático

🎮 **Controles**
Stick/cruceta dirección · R2/R acelerar · L2/L frenar · A subir marcha ·
Y bajar marcha · B freno de mano · X vista · Start inicio · Select atrás ·
**Select+Start salir**

📀 **BYOF — necesitas tus discos europeos EI-1183 en inglés**
No lleva datos del juego. Prepara tus dos discos europeos EI-1183 en el PC
con la herramienta `prepare_game.py` y copia el resultado a
`ports/segarally2/gamedata/`. Paso a paso, sin prisa, en la guía aparte:
**GUIA-GAMEDATA.md** (qué discos valen, qué comandos pegar y qué copiar).

📦 **Instalación**
- Zip completo `segarally2-v3.zip` → a `autoinstall`.
- Si ya tenías la v2.9 de pruebas: parche `segarally2-parche-v2.9-a-v3.zip`
  descomprimido encima de `ports/`.
- Tus datos en `gamedata/` no se tocan en ninguno de los dos casos.

⚠️ **Honesto, como siempre**
Probado en RG40XX H con Knulli. ROCKNIX sin probar todavía. Sin menú propio
de resolución: el x2 se probó y va peor, así que se queda el clásico x1,
que es como mejor funciona. **Idioma: en inglés**, como la copia europea
EI-1183 probada en hardware; no sabemos si otras ediciones europeas o
idiomas funcionan, no están verificadas. La edición FX española no sirve
para preparar los datos; sus voces dobladas quedan como posible
trasplante futuro, sin prometer.

🔧 **Técnica en corto**
Recompilación estática del exe y las 31 DLL europeas parcheadas por
sr2-patcher, Win32/DirectX 6 reimplementados, renderer GLES con EGL fbdev
en Knulli y SDL3 propio con botones en orden SDL2. El arreglo que lo
desbloqueó: dos prototipos GLES de profundidad — sin ellos Mali leía la
profundidad como 0 y el coche salía negro.
Base: https://github.com/RetroValou/Sega_Rally_2_PC_Recomp ·
https://github.com/pairomaniac/sr2-patcher
Código MIT; el juego es de SEGA y no va ningún dato suyo en el zip.

¡A darle, que el Desert no se pasa solo! 🏁🐁
