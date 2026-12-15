# OpenSoldat → PortMaster (aarch64): cómo se construyó

Port experimental / prueba de concepto de Smok para Anbernic
RG40XX H (H700, Mali-G31, 1 GB RAM, 640x480, Knulli, dos sticks).
**Estado actual: v7** (`opensoldat-portmaster-v7.zip`, MD5
`c1399ff136ed424a2d4fa4d46fb914ea`), probada en hardware real:
arranca, entra en partida local CTF contra bots y se juega, pero
apuntar con stick es muy difícil porque OpenSoldat nació como
juego de ratón. El online **no** está probado y el cliente 1.8
**no tiene buscador de servidores** (ver §14).

> Las secciones 1-8 describen la construcción de la **v1** tal
> como se hizo, incluidos sus riesgos de entonces; las secciones
> 9-14 son el historial de pruebas en hardware y correcciones
> hasta la v7. No leas «qué probar» de una sección antigua como
> pendiente actual.

## 1. Código y dependencias

- Fuente oficial clonado en `src/` (rama 1.8, declarada inacabada).
  Código MIT, contenido base CC-BY-4.0 (`soldat.smod`, ~109 MB, lo
  descarga CMake de opensoldat/base v0.4 con SHA1 verificado).
- Pascal (FreePascal 3.2.2) + CMake. SDL2, OpenAL, FreeType, PhysFS.
- GameNetworkingSockets v1.4.1 **siempre se enlaza** en cliente y
  servidor (salvo build Steam): no se puede desactivar para bots
  offline. Se cross-compiló en C++ con protobuf y OpenSSL arm64.
- El cliente no tiene servidor embebido: para jugar solo se compila
  también `opensoldatserver` y el lanzador lo arranca en local con bots
  (`configs/server.cfg`: CTF, 4+4 bots) y conecta el cliente a
  127.0.0.1:23073.

## 2. Entorno (VM Ubuntu 24.04 x86_64)

Apt tras el proxy: pasar el proxy por línea de comandos (ver
un `apt.sh` propio +
`/tmp/aptsources` con amd64 en archive.ubuntu.com y arm64 en
ports.ubuntu.com, `dpkg --add-architecture arm64`).

```bash
DEBIAN_FRONTEND=noninteractive /tmp/apt.sh install -y --no-install-recommends \
  fpc fpc-source build-essential gcc-aarch64-linux-gnu \
  g++-aarch64-linux-gnu protobuf-compiler libprotobuf-dev libssl-dev \
  pkg-config file unzip python3-pil fonts-dejavu-core
```

Las librerías arm64 no se instalan (la cadena `libsdl2-dev:arm64` no
resuelve en noble): se descargan los .deb y se extraen a
`sysroot-arm64/` (SDL2, OpenAL, PhysFS, FreeType, protobuf, OpenSSL,
zlib, libpng, bzip2, brotli + runtimes).

## 3. Cross-compiler FreePascal aarch64

Ubuntu trae FPC 3.2.2 nativo x86_64 pero no `ppca64`, y su
`fpc-source` viene sin Makefiles raíz. Se descargó el fuente oficial
`fpc-3.2.2.source.tar.gz` de SourceForge y:

```bash
cd fpc-3.2.2
make crossall CPU_TARGET=aarch64 OS_TARGET=linux \
  BINUTILSPREFIX=aarch64-linux-gnu- CROSSOPT="-O2" -j4
make crossinstall CPU_TARGET=aarch64 OS_TARGET=linux \
  BINUTILSPREFIX=aarch64-linux-gnu- INSTALL_PREFIX=$PWD/../fpc-cross
```

Validación: hello-world Pascal → ELF ARM aarch64.

Wrapper `toolchain/bin/fpc` (CMake lo usa vía `FPC=` y
`CMAKE_Pascal_COMPILER`): llama a `ppcrossa64 -n -Tlinux -Paarch64
-XPaarch64-linux-gnu-` con rutas de unidades aarch64 **restringidas**:
sin `fcl-image`, `opengl`, `sdl`, `openal` ni `gtk*`, porque esas
unidades tapan los bindings propios del juego (FreeType, dglOpenGL,
SDL2-for-Pascal). Sí hacen falta `x11` (tipos), `fcl-web`, `fcl-json`,
`fcl-xml`, `iconvenc`, `fcl-base`, `fcl-net`, `rtl*`, etc.
También `-Fl` al sysroot arm64 y a `/usr/lib/gcc-cross/.../13`
(crtbegin.o).

Stub `toolchain/csu_stub.c`: glibc ≥ 2.34 quitó `__libc_csu_init/fini`
y el `cprt0.o` de FPC 3.2.2 aún los referencia; se enlazan
implementaciones vacías con `-k.../csu_stub.o`.

## 4. Parche (`patches/0001-no-x11-aarch64-overlay.patch`)

- `sdl2.pas` / `sdlsyswm.inc`: con `-dSDL_NO_X11` no se usan las
  unidades X/XLib ni se define el driver X11 de SysWM (Knulli es
  KMSDRM, sin servidor X).
- `dglOpenGL.pas`: con `SDL_NO_X11`, tipos X dummy (`TXID`, `PDisplay`,
  `PXVisualInfo`); el GL se carga vía SDL (`DGL_SDL`) y gl4es.
- `server/Server.pas`: `Set8087CW` solo en x86/x86_64 (la guarda
  original `CPUARM` no cubre aarch64).
- `client/Client.pas`: tras montar `soldat.smod`, se monta también el
  directorio del juego como overlay PhysFS, para archivos sueltos como
  `txt/es.mo` sin modificar el `.smod` (checksum intacto).

## 5. Compilación

Toolchain CMake en `toolchain/aarch64.cmake`: compiladores
`aarch64-linux-gnu-*`, `CMAKE_FIND_ROOT_PATH` al sysroot, rutas
explícitas de OpenSSL/protobuf/PhysFS (FindOpenSSL no busca en el
subdir multiarch del sysroot), `protoc` del host,
`-Wl,--allow-shlib-undefined` para las dependencias del SDL2 del
sysroot que resuelven en el firmware.

```bash
mkdir build && cd build
FPC=$PWD/../toolchain/bin/fpc cmake ../src \
  -DCMAKE_TOOLCHAIN_FILE=$PWD/../toolchain/aarch64.cmake \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_CLIENT=1 -DBUILD_SERVER=1 \
  -DBUILD_SCRIPTCORE=0 -DADD_ASSETS=1 \
  -DCMAKE_Pascal_FLAGS="-dSDL_NO_X11 -k--allow-shlib-undefined -k$PWD/../toolchain/csu_stub.o"
make -j4
```

- `BUILD_SCRIPTCORE=0`: PascalScript tiene ensamblador x86/x64 y
  revienta en aarch64 (error interno del compilador). Los bots no
  necesitan scripting.
- Resultado: `opensoldat` y `opensoldatserver` ELF ARM aarch64,
  stripped, sin X11. Cliente NEEDED: physfs, SDL2, GNS, freetype, stb,
  openal, libc. GLIBC máximo 2.34 en el cliente, 2.38 en GNS (igual que
  AssaultCube, que funcionó en Knulli).

## 6. Español

El juego carga traducción gettext desde `txt/<cl_lang>.mo` (PhysFS).
No hay `.mo` en el `.smod` (solo los `.txt` clásicos). Se extrajeron
las 130 cadenas `_()` del fuente, se tradujeron y se generó
`translation/es.mo` (+ `es.po` legible y `make_es_mo.py` reproducible).
`configs/client.cfg` pone `cl_lang es`. El overlay del parche hace que
`txt/es.mo` suelto se encuentre sin tocar el `.smod`.

## 7. Paquete

`port/` → `opensoldat-portmaster.zip` (35 entradas, testzip limpio,
116.387.781 bytes, SHA-256
`aec0eb0ae4cb94922ce483cb18468d2c3c6a8489986770d8ae4fb4d65a78e26f`):

- `OpenSoldat.sh`: lanzador endurecido como AssaultCube (normaliza
  `$directory` relativo de Knulli, detecta carpeta aplanada, log antes
  de salir con `ldd`, gobernador de rendimiento, gl4es con
  `LIBGL_ES=1` + batch/noerror/fastmath) y arranque del servidor local
  con bots + conexión automática del cliente.
- `opensoldat/`: binarios, `soldat.smod`, fuente, `libs.aarch64/`
  (GNS, stb, physfs, freetype, protobuf, crypto, png, bz2, brotli),
  `gl4es.aarch64/` (el parcheado de AssaultCube), `configs/`
  (cliente en español, gráficos 640x480 pipeline fijo
  `r_compatibility 1`, servidor CTF 4+4 bots), `txt/es.mo`,
  `opensoldat.gptk`, portada y licencias.
- Twin-stick gptokeyb: izquierdo moverse/saltar/agacharse, derecho
  apuntar (ratón; en menús cursor + RT clic), RT fuego, LT jetpack,
  A saltar, B tumbarse, X recargar, Y cambiar arma, L1 granada,
  R1 lanzar arma, Start menú, Select marcador. `mouse_scale 3072`.
- Portada 640x480 con icono y textura del propio juego.

## 8. Riesgos de la v1 y qué se probó en hardware (histórico)

1. Arranque y render gl4es en Mali-G31 (pipeline fijo). Si la ventana
   no crea contexto GL, mirar `log.txt` (banner gl4es, ldd).
2. Servidor local: que arranque, cargue bots y el cliente conecte
   (`server.log`). Elegir equipo/arma con cursor y RT.
3. Sensación de apuntado 2D libre con stick derecho (`mouse_scale`
   en el `.gptk` si va lento/nervioso).
4. Partida con bots: fps, audio OpenAL, jetpack, granadas.
5. Menús en español y legibilidad a 640x480.
6. Guardados/ajustes dentro de la carpeta del port al salir y volver.
7. Online: el cliente 1.8 no tiene buscador de servidores ni
   menú principal; solo conexión directa con
   `OPENSOLDAT_CONNECT="IP [PUERTO]"`. No se probó (ver §14).
   El `.smod` va sin modificar, así que su checksum debería ser
   el oficial.

## 9. Primera prueba en hardware y paquete v2 (2026-12-12)

Se probó la v1 en la RG40XX H: el lanzador y las librerías bien,
pero el cliente moría al arrancar con `EDivByZero` y el servidor local
también moría (sin `server.log` en el log principal), y la portada no
se recogía al escanear.

Diagnóstico del cliente: recompilando con `-Xm` se obtiene un binario
idéntico al enviado más su mapa de símbolos; las direcciones de la
traza caen en `gettext.TMOFile.Translate` ← `GameStrings._` ←
`Client.StartGame`. Causa: nuestro `txt/es.mo` se generó sin tabla
hash (`HashTableSize=0`, válido en GNU gettext), y el `TMOFile` de
FreePascal hace `AHash mod HashTableSize` sin comprobar cero →
división por cero en la primera cadena traducida. Reproducido en
local con un programa FPC nativo usando la misma unidad `gettext`:
el `es.mo` viejo da el mismo `EDivByZero`, el nuevo traduce bien.

Arreglo: `translation/make_es_mo.py` genera ahora la tabla hash
(hash PJW de gettext/FPC, sondeo abierto idéntico al de
`TMOFile.Translate`, tamaño primo 173 para 130 cadenas) y se
regeneró `es.mo`. Sin cambios de binario.

Servidor local: sin `server.log` no se pudo confirmar la causa (no
usa gettext; la config CTF 4+4 es válida según los cvars). El
lanzador v2 vuelca la cola de `server.log` en `log.txt` si el
servidor muere y también al salir, espera activa hasta 10 s, y fija
`HOME`/`XDG_*` escribibles dentro del port por si
GameNetworkingSockets necesita guardar identidad/certificados.
Si vuelve a morir, el próximo `log.txt` ya traerá el motivo.

Portada: `gameinfo.xml` estaba mal formado (sin `<gameList>` ni
`<path>`, imagen `./cover.png`). Corregido al formato de AssaultCube
v4: `<path>./OpenSoldat.sh</path>` e
`<image>./opensoldat/cover.png</image>`.

Paquete: `opensoldat-portmaster-v2.zip` (29 entradas de archivo,
testzip limpio, 116.400.095 bytes, SHA-256
`21f4065251d9813568ac4217170a90d18805f38b1aa20345bb0d78df510de4c8`).
Qué probar: que el cliente arranque y se vean los menús en español,
que el servidor local levante y conecte (si no, enviar `log.txt`,
que ya incluye `server.log`), partida con bots, apuntado con stick
derecho, y que la portada aparezca al escanear.

## 10. Segunda prueba en hardware y paquete v3 (2026-12-12)

Se probó la v2: el cliente ya no muere con `EDivByZero` (arreglo
del `es.mo` confirmado), pero el servidor local moría al instante y el
cliente salía en silencio con código 0. El `server.log` traía la causa:
«You are running OpenSoldatServer as root! Don't do that!». En
`src/server/Main.pas`, `RunServer` sale si `FpGeteuid() = 0`, y
PortMaster en Knulli corre como root.

Arreglo (`patches/0002-allow-root-env.patch`): la comprobación solo se
salta si `OPENSOLDAT_ALLOW_ROOT=1`; sin la variable, el comportamiento
upstream queda intacto. El lanzador pone la variable solo para el
servidor local de bots. Servidor recompilado aarch64 (mismo toolchain,
`make opensoldatserver`), stripped, NEEDED sin cambios (physfs, GNS,
libc); el cliente no se recompiló.

Cliente en silencio: es el diseño upstream, no un cuelgue. El cliente
no tiene menú principal propio (lo arranca un launcher externo): sin
`-connect`, `StartGame` inicializa y el programa termina con código 0.
Con el servidor vivo, el lanzador pasa
`-log_level 1 -connect 127.0.0.1 23073`; `connect` es comando diferido
y se ejecuta al final de `StartGame`, entrando en `JoinServer` y en el
bucle de juego (elección de equipo/arma dentro de la partida). El
lanzador ahora vuelca también la cola del log de consola del cliente
(`home/.local/share/OpenSoldat/OpenSoldat/logs/consolelog*.txt`) en
`log.txt`, y `-log_level 1` hace que los `Debug()` del cliente salgan
por stdout al log principal.

Extra encontrado al revisar: el cliente siembra su config desde dentro
de `soldat.smod` (inglés, ventana, pipeline con shaders) e ignora la
carpeta suelta `configs/`, así que `cl_lang es`, 640x480 y
`r_compatibility 1` no se aplicaban en instalación limpia (el español
salía por el locale del sistema). El lanzador v3 siembra/fusiona esas
claves en la ruta SDL de usuario
(`home/.local/share/OpenSoldat/OpenSoldat/configs/`), también sobre
instalaciones ya sembradas por la v1/v2, sin pisar el resto de ajustes.

Paquete: `opensoldat-portmaster-v3.zip` (29 entradas de archivo,
testzip limpio, 116.389.315 bytes, SHA-256
`2beb2f4af893ff0b10e3c797ef63497f951494a94289b30c0e9906e4b76a27f8`).
Qué probar: que el servidor local arranque (ya no root), que el
cliente conecte y entre en la partida CTF contra bots, elección de
equipo/arma con cursor, apuntado con stick derecho, menús en español,
y que la portada aparezca al escanear. Si falla, enviar
`opensoldat/log.txt` (incluye `server.log` y log de consola del
cliente).

## 11. Controles con mando y paquete v4 (2026-12-12)

Se probó la v3: arranca, servidor con bots OK (8 bots, CTF
ctf_Ash), cliente conecta y carga el mapa, pero «algunos botones
funcionan, otros no hacen nada, no sé cómo empezar la partida, la
cámara se mueve». Estudio de controles en el fuente:

- **Sin soporte nativo de mando**: el cliente no usa SDL
  GameController/Joystick (solo están los bindings en
  `3rdparty/SDL2-for-Pascal`). Todo va por gptokeyb (teclado+ratón
  virtuales, ratón en modo relativo).
- **Flujo al entrar**: en CTF, `NetworkClientConnection` muestra el
  menú de equipo y el jugador queda espectador (la cámara se mueve
  con el ratón/stick derecho) hasta elegir equipo. Los menús
  (equipo/armas/Esc) solo aceptan clic de ratón o teclas numéricas
  (`MenuKeyDown`: 1 = Alpha, 2 = Bravo, 5 = espectador; armas 1-0,
  Ctrl+1.. secundarias). La cruceta mapeada a flechas no hacía nada.
- **Jetpack inalcanzable**: `controls.cfg` upstream lo liga a
  `MOUSE3` (botón central); nuestro LT era `mouse_right`, sin acción.
- **Select mal etiquetado**: `back = tab` abre el menú de armas
  (`Tab = +weapons`), no el marcador (eso es F1, en L3).

Arreglos v4:

- **Auto-entrada en equipo**: `cl_player_team 1` (cvar upstream que
  salta el menú de equipo) sembrado en `configs/player.cfg`; el
  lanzador lo añade solo si falta en instalaciones ya sembradas, para
  que editarlo (2 = Bravo, 0 = preguntar) persista. Cambiar de equipo
  en partida: Start → Cambiar de equipo → cruceta → A.
- **Navegación de menús con cruceta**
  (`patches/0003-gamepad-menu-navigation.patch`): `GameMenuNavigate`
  en `GameMenus.pas` cicla los botones activos del menú abierto
  (Esc/equipo/armas/kick/mapa), mueve el cursor visible a la entrada
  y preselecciona la primera en menús de equipo/armas;
  `ControlGame.MenuKeyDown` mapea flechas a navegar y
  Enter/Espacio/W a confirmar solo si hay menú activo (W = A/saltar,
  Espacio = LT/jet en partida). El clic con cursor+RT sigue valiendo.
- **Jetpack en LT**: `controls.cfg` propio con `Space = +jet` y
  bandera a `G` (R3); el lanzador migra configs ya sembradas
  (Space flagthrow→jet, añade G, sensibilidad 0.8→1). Sensibilidad
  `cl_sensitivity 1` (máximo del cvar) y `mouse_scale` 3072→2560 en
  el `.gptk` para apuntar con stick a 640x480.
- **Mapeo final**: izquierdo moverse/saltar/agacharse, derecho
  apuntar/cursor, RT fuego/clic, LT jetpack, A saltar/confirmar,
  B tumbarse, X recargar, Y cambiar arma, L1 granada, R1 soltar arma,
  L3 marcador (F1), R3 tirar bandera (G), Select menú de armas (Tab),
  Start Esc, cruceta navegar menús.
- README con «Cómo empezar la partida» paso a paso y tabla completa.

Nota de build v4: la VM había perdido el toolchain cruzado del
sistema (apt de replay colgado descargando índices). Se descargaron
los .deb de gcc-13/binutils aarch64 + runtimes con un apt aislado
mínimo y se extrajeron a `/tmp/crossroot`; el cliente se compiló con
`ppcrossa64 -Cn` (98.459 líneas, sin errores) y se enlazó con el
`ppas.sh` generado usando el `ld` aarch64 real, reutilizando los
objetos C/C++ ya compilados (stb, GameNetworkingSockets). Binario
ELF ARM aarch64 stripped, NEEDED idénticos a v3, GLIBC máx. 2.34.

Paquete: `opensoldat-portmaster-v4.zip` (31 entradas de archivo,
testzip limpio, 116.402.957 bytes, SHA-256
`c8ebac40c87af30b5ec6947fcb60f55f51398f28f18ba8c45df0b50ff484d777`).
Qué probar: entrar directo en Alpha, menú de armas con cruceta + A,
jetpack con LT, marcador con L3, cambiar de equipo desde Start y
salir desde Start. Si algo falla, enviar `opensoldat/log.txt`.

## 12. Feedback de la v4 y paquete v5 (2026-12-12)

Se probó la v4: jugable, pero (1) la mira iba demasiado deprisa
y la vista se iba del personaje, (2) pidió zoom para ver los
personajes más grandes, (3) en los menús no se veía dónde estaba la
selección, (4) en la selección de mapas la cruceta izquierda/derecha
no cambiaba el mapa.

Arreglos v5 (`patches/0004-aim-zoom-menu-highlight-mapnav.patch` +
configuración):

- **Mira a la mitad de velocidad**: `mouse_scale` 2560→4096 en el
  `.gptk` y `cl_sensitivity` 1→0.8 (sembrado/migrado por el lanzador
  solo desde el valor exacto de la v4, para no pisar ajustes propios).
  Afinable: `mouse_scale` en `opensoldat.gptk` (menor = más rápida) y
  `cl_sensitivity` en la config de controles del usuario. Sin
  aceleración de ratón en el cliente: la velocidad es lineal
  (`mx += xrel * cl_sensitivity` en `ControlGame.pas`).
- **Zoom**: el motor ya tenía `r_zoom`/`ActualZoom` (ortho del mundo
  `exp(zoom)*GameWidth`), pero `r_zoomChange` lo restringía a
  espectadores y rechazaba sembrarlo desde config. El parche permite
  zoom negativo (acercar, personajes más grandes, menos campo de
  visión) hasta -0.6 para jugadores y al arrancar; el positivo (ver
  más) sigue siendo solo para espectadores. Sembrado `r_zoom -0.3`
  (~35 % más grande) en `graphics.cfg`, añadido por el lanzador solo
  si falta para que editarlo persista en
  `home/.local/share/OpenSoldat/OpenSoldat/configs/graphics.cfg`
  (0 = original, -0.6 = máximo). La cámara compensa con
  `exp(ActualZoom)` en `UpdateFrame.pas`, así que puntería y cursor
  siguen alineados; HUD/menús se dibujan aparte y no cambian.
- **Resaltado de menús**: upstream solo desplaza el texto 1 px.
  `RenderMenuHighlight` en `InterfaceGraphics.pas` dibuja una caja
  ámbar translúcida + barra sólida a la izquierda detrás de la
  entrada seleccionada en los menús de armas, Esc, equipo, kick y
  mapa. Además todos los menús preseleccionan una entrada al abrirse
  (el de mapa, «Select»).
- **Mapa con cruceta**: había dos causas. El menú de mapa se abre
  sobre el menú Esc (que sigue activo) y `GameMenuNavigate` daba
  prioridad al Esc, así que la cruceta movía la selección oculta del
  Esc; y aun así izquierda/derecha solo cicla entre los botones
  `<<<<`/`>>>>`/`Select` sin cambiar el mapa. Ahora mapa/kick tienen
  prioridad de navegación y en ellos izquierda/derecha ejecuta
  directamente anterior/siguiente (cambia el mapa/jugador), arriba/
  abajo navega y A confirma. En el resto de menús izquierda/derecha
  sigue navegando la selección.

Nota de build v5: la VM había vuelto a perder las binutils cruzadas y
apt tardaba demasiado en refrescar índices. Se compiló solo el
cliente con `ppcrossa64 -Cn` reutilizando las unidades ya compiladas
(sin `-B`), con shims en `/tmp/crossbin`: `aarch64-linux-gnu-as` →
`clang --target=aarch64-linux-gnu -c` y `aarch64-linux-gnu-ld` →
`ld.lld` con `-L` al sysroot arm64 y symlinks `libpthread.so`/
`libdl.so`/`libc.so` a las `.so.N` del sysroot. Enlace con el
`ppas.sh` generado desde `build/client`. Binario ELF ARM aarch64
stripped, GLIBC máx. 2.34 como la v4; NEEDED añade `libpthread.so.0`
y `libdl.so.2` (lld no aplica el `--as-needed` de GNU ld; ambas están
en la glibc del firmware).

Paquete: `opensoldat-portmaster-v5.zip` (31 entradas, testzip
limpio, 116.391.492 bytes, SHA-256
`f737faf8818f2a0b802e8a63aedf523acd5c550e81d18e29131e48a129ce7e5c`).
Qué probar: velocidad de mira y que la vista no se vaya del
personaje, tamaño de personajes con el zoom (y si -0.3 se queda
corto o se pasa), resaltado ámbar en menús, y cambiar de mapa con
cruceta izquierda/derecha + A en Start → «Cambiar de mapa».

## 13. Variedad de mapas y paquete v6 (2026-12-12)

Surgió la pregunta de si solo había un mapa. Se comprobó: si solo había un mapa. Inventario del `soldat.smod`
(zip, 1.532 entradas): **99 mapas** `.pms` en `maps/` — 34 `ctf_*`,
19 `htf_*`, 17 `inf_*` y 29 sin prefijo (deathmatch/teammatch:
Arena, Bigfalls, Unlim, etc.). El más grande de los CTF es
`ctf_Lanubya.pms` (174 KB); ninguno es problemático por tamaño para
640x480.

Por qué parecía uno solo: el `configs/mapslist.txt` por defecto
dentro del `.smod` trae solo 5 entradas (`ctf_Ash`, `Unlim`,
`Arena2`, `Bigfalls`, `ctf_Death`), o sea 2 mapas CTF. El servidor
(`src/server/Server.pas`) siembra ese archivo en
`UserDirectory/configs/mapslist.txt` si falta — su UserDirectory es
el directorio del binario, es decir `opensoldat/configs/` en el
port — y `LoadMapsList` lo lee de ahí (`sv_maplist`, por defecto
`mapslist.txt`). La rotación (`NextMap`) avanza por esa lista y la
votación del cliente recibe del servidor el conteo/nombre
(`VoteMapCount`/`VoteMapName`), así que con la lista por defecto la
votación en CTF solo podía ofrecer ctf_Ash/ctf_Death.

Arreglo v6 (solo lanzador + plantilla, sin recompilar):

- Nueva plantilla `opensoldat/configs/mapslist-ctf.txt` con los 34
  mapas CTF exactos del `.smod` (generada desde el propio archivo,
  nombres verificados uno a uno, sensibles a mayúsculas), con
  `ctf_Ash` primero para arrancar en el mapa conocido y el resto en
  orden alfabético.
- El lanzador siembra `configs/mapslist.txt` desde la plantilla si
  el archivo no existe o si su contenido es exactamente el por
  defecto upstream (normalizando CRLF y líneas en blanco), cubriendo
  instalaciones v1-v5 donde el servidor ya sembró el defecto. Una
  lista editada por el usuario se respeta tal cual. Lógica probada
  en local en los cuatro casos (ausente, defecto, defecto CRLF,
  editada).
- README actualizado a v6 con la nota de mapas y cómo editar la
  lista.

Paquete: `opensoldat-portmaster-v6.zip` (32 entradas, testzip
limpio, 116.392.476 bytes, SHA-256
`481147aef499cd848fc3a619351ffb85195d3a2c28dca82da7e6b10cc2a1d853`),
bits de ejecución preservados, `bash -n` correcto, porter Smok. Binarios y resto de la v5 sin
cambios (mira, zoom, resaltado, español, portada, root, es.mo,
auto-Alpha).

Qué probar: Start → «Cambiar de mapa», cruceta izquierda/derecha
recorriendo los 34 mapas CTF y A para votar; y que al terminar una
partida la rotación pase al siguiente mapa de la lista.

## 14. Paquete v7 y veredicto: experimental / POC (2026-12-12)

La v7 ajusta solo la sensación de juego sobre la v6: zoom
`r_zoom -0.45` (personajes aún más grandes) y mira más lenta
(`mouse_scale 5120`, con `cl_sensitivity 0.8`). Paquete
`opensoldat-portmaster-v7.zip`, MD5 `c1399ff136ed424a2d4fa4d46fb914ea`,
SHA-256 `3166c971f5256b5758d7c4adc9e15fa67913b50b38b6e6f9d50eabbfd452a178`.

Veredicto tras probarlo en la RG40XX H: arranca, se mueve, se matan
bots y la partida local funciona, pero OpenSoldat es un juego de
ratón en origen y apuntar con stick es muy difícil. El port queda
como **experimental / prueba de concepto**, documentado para quien
quiera retomarlo o forkearlo. Ideas si se retoma: servidor dedicado
propio de la misma versión para online con amigos (el cliente 1.8
no tiene buscador de servidores; se conecta con
`OPENSOLDAT_CONNECT="IP [PUERTO]"`), soporte nativo de mando en el
cliente y ayuda de puntería.
