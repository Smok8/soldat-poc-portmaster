# 🪖 OpenSoldat para PortMaster (experimental)

📸 **Capturas del port (640×480):**

![En juego](screenshots/screenshot.png)

Port de **OpenSoldat** a PortMaster (aarch64) hecho por **Smok**.
OpenSoldat es el shooter 2D lateral gratuito y de código abierto con
jetpacks, bots y modos clásicos como capturar la bandera.
Web oficial: https://opensoldat.com

![OpenSoldat en juego](https://onfoss.org/assets/img/screenshots/opensoldat.jpg)

*Captura de OpenSoldat en partida (vía [onFOSS](https://onfoss.org/resources.html)).*

> **Estado: experimental / prueba de concepto.** El port arranca y se
> juega contra bots en una Anbernic RG40XX H (H700, Knulli), pero
> OpenSoldat nació como juego de ratón y apuntar con stick es muy
> difícil. Se publica documentado por si alguien quiere retomarlo o
> forkearlo, no como port pulido.

## ✨ Qué trae

- Partida local contra bots sin conexión: el lanzador arranca un
  servidor local (CTF, 4 bots por equipo) y el cliente se conecta solo.
- Los 34 mapas CTF del juego en rotación y votación de mapa.
- Menús dentro del juego en español (130 cadenas gettext;
  algún texto secundario puede seguir en inglés).
- Controles twin-stick con gptokeyb, navegación de menús con cruceta
  y resaltado ámbar de la selección.
- Zoom de cámara (`r_zoom -0.45`) para ver los personajes más grandes
  a 640x480 y mira afinada para stick (`mouse_scale 5120`).
- OpenGL de escritorio mediante gl4es incluido (pipeline fijo).

## 📦 Instalación

1. Descarga `opensoldat-portmaster-v7.zip` de las releases.
2. Cópialo sin descomprimir a `ports/autoinstall/` de tu tarjeta SD
   (en Knulli: `/userdata/roms/ports/autoinstall/`).
3. Abre PortMaster para que lo instale y lanza OpenSoldat desde Ports.

Necesitas una consola aarch64 con PortMaster y dos sticks analógicos.
Probado en RG40XX H con Knulli.
MD5 del zip v7: `c1399ff136ed424a2d4fa4d46fb914ea` ·
SHA-256: `3166c971f5256b5758d7c4adc9e15fa67913b50b38b6e6f9d50eabbfd452a178`.

## 🚀 Cómo empezar la partida

El servidor local con bots arranca solo y entras directamente en el
equipo **Alpha**. Al aparecer se abre el menú de armas: elige con
cruceta arriba/abajo y confirma con **A**. Para cambiar de equipo o
salir: **Start** y navega con la cruceta.

## 🎮 Controles

- Stick izquierdo: moverse (arriba saltar, abajo agacharse)
- Stick derecho: apuntar (en menús, cursor; RT hace clic)
- RT: disparar · LT: jetpack (mantener)
- A: saltar (en menús, confirmar) · B: tumbarse
- X: recargar · Y: cambiar de arma
- L1: granada · R1: soltar arma
- L3: marcador · R3: tirar la bandera
- Select: menú de armas · Start: menú Esc
- Cruceta: navegar menús; en cambiar mapa, izquierda/derecha cambia
  el mapa y A vota

Ajustes editables: `mouse_scale` en `opensoldat/opensoldat.gptk`
(menor = mira más rápida), `r_zoom` en
`opensoldat/home/.local/share/OpenSoldat/OpenSoldat/configs/graphics.cfg`
(0 = original, -0.6 = zoom máximo), bots y modo en
`opensoldat/configs/server.cfg`, mapas en
`opensoldat/configs/mapslist.txt`.

## ⚠️ Limitaciones honestas

- **Apuntar con stick es difícil**: es la naturaleza del juego, no un
  fallo del port. Por eso queda como experimental/POC.
- La rama 1.8 de OpenSoldat está declarada inacabada por el proyecto.
- El cliente 1.8 **no tiene buscador de servidores** ni menú principal
  propio. El online no está probado: se puede intentar lanzando con
  `OPENSOLDAT_CONNECT="IP"` o `OPENSOLDAT_CONNECT="IP PUERTO"`
  (puerto por defecto 23073), idealmente contra un servidor dedicado
  propio de la misma versión.
- El scripting del servidor (PascalScript) está desactivado: no tiene
  soporte aarch64. Los bots no lo necesitan.
- Algún texto puede seguir en inglés.
- No es una publicación oficial de PortMaster.

## 🛠️ Cómo se hizo

Compilación cruzada de FreePascal 3.2.2 a aarch64, GameNetworkingSockets
con protobuf/OpenSSL arm64, gl4es para el GL de escritorio, traducción
gettext propia y cuatro parches sobre el fuente. Todo el proceso, con
errores y soluciones, está en [BUILD.md](BUILD.md) y los parches en
[patches/](patches/). Resumen en [COMO-SE-HIZO.md](COMO-SE-HIZO.md).

Nota para empaquetadores: en `port.json`, el campo `version` es la
versión del **esquema** de PortMaster (máximo 4), no la versión del
paquete. Poner un número mayor hace que el autoinstall dé FAILURE.

## 📜 Licencia y créditos

- OpenSoldat: código MIT, contenido base CC-BY-4.0.
  https://opensoldat.com
- Port PortMaster: Smok.

— Smok
