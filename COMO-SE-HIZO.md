# 🛠️ Cómo se hizo el port de OpenSoldat a PortMaster

Resumen técnico. El detalle completo, paso a paso y con cada error,
está en [BUILD.md](BUILD.md).

## El reto

OpenSoldat 1.8 es Pascal (FreePascal) + SDL2, con OpenGL de escritorio
y GameNetworkingSockets enlazado siempre, sin servidor embebido y sin
soporte nativo de mando. Objetivo: Anbernic RG40XX H (H700, Mali-G31,
1 GB RAM, 640x480, Knulli, dos sticks).

## La solución

1. **Cross-compiler FreePascal aarch64**: Ubuntu no trae `ppca64`, así
   que se compiló FPC 3.2.2 desde el fuente oficial
   (`make crossall CPU_TARGET=aarch64`) con un wrapper que restringe
   las unidades para no tapar los bindings propios del juego, y un
   stub para los símbolos `__libc_csu_*` que glibc 2.34 eliminó.
2. **GameNetworkingSockets** cross-compilado en C++ con protobuf y
   OpenSSL arm64 desde un sysroot de .deb extraídos.
3. **Sin X11** (`patches/0001`): Knulli es KMSDRM; tipos X dummy y GL
   cargado vía SDL + gl4es (pipeline fijo, `r_compatibility 1`).
4. **Servidor local de bots**: el lanzador arranca
   `opensoldatserver` en 127.0.0.1:23073 (CTF 4+4) y conecta el
   cliente, porque el cliente solo no tiene menú ni partida local.
   Parche 0002 para que el servidor acepte correr como root solo con
   `OPENSOLDAT_ALLOW_ROOT=1` (PortMaster en Knulli corre como root).
5. **Español**: 130 cadenas gettext traducidas y `es.mo` generado con
   tabla hash PJW (sin ella, el `TMOFile` de FreePascal divide por
   cero: fue el crash de la v1). El `.smod` va intacto; la traducción
   entra por overlay PhysFS.
6. **Mando por gptokeyb twin-stick** + parche 0003 para navegar los
   menús (equipo/armas/Esc/mapa) con cruceta, auto-entrada en Alpha
   y jetpack en LT.
7. **Sensación de juego** (parche 0004): zoom de cámara para
   jugadores (`r_zoom`, hasta -0.6), resaltado ámbar en menús,
   prioridad de navegación del menú de mapa y mira afinada
   (`mouse_scale 5120`, `cl_sensitivity 0.8` en la v7).
8. **Mapas**: la lista por defecto solo ofrecía 2 mapas CTF; la v6
   siembra los 34 mapas CTF del propio `soldat.smod`.

## Veredicto

Funciona en hardware real y se matan bots, pero es un juego de ratón:
apuntar con stick es muy difícil. Queda como experimental/POC,
documentado para forks. El online no se probó: el cliente 1.8 no
tiene buscador de servidores, solo conexión directa con
`OPENSOLDAT_CONNECT="IP [PUERTO]"`; la vía segura sería un servidor
dedicado propio de la misma versión.

## Lecciones para otros ports

- `port.json`: `version` es la versión del esquema PortMaster
  (máximo 4), no la del paquete; mayor da FAILURE de autoinstall.
- Un `.mo` gettext sin tabla hash es válido en GNU gettext y mortal
  en FreePascal.
- El cliente sin `-connect` inicializa y sale con código 0: no es un
  cuelgue, es el diseño upstream con launcher externo.
- La config real del usuario vive en
  `home/.local/share/OpenSoldat/OpenSoldat/configs/`, no en la
  plantilla `configs/` del paquete.

## 🔁 Reproducirlo paso a paso

Base exacta usada: `opensoldat/opensoldat` rama 1.8, commit
`8feeb64` (el `soldat.smod` lo descarga CMake de
`opensoldat/base` v0.4 con SHA1 verificado; no se modifica).
Host: Ubuntu 24.04 x86_64. En este repo van los parches, el
lanzador, la traducción y la toolchain; **no** van binarios ni
assets (esos van en el zip de la release).

```bash
git clone https://github.com/opensoldat/opensoldat.git src
cd src && git checkout 8feeb64 && cd ..
for p in patches/*.patch; do git -C src apply "../$p"; done
```

1. **Sysroot arm64**: las librerías arm64 no se instalan en el
   host; se descargan los `.deb` arm64 (SDL2 2.30, OpenAL,
   PhysFS 3.0.2, FreeType, protobuf 3.21, OpenSSL 3.0, zlib,
   libpng, bzip2, brotli + runtimes) y se extraen con
   `dpkg-deb -x` a `sysroot-arm64/`.
2. **FreePascal cruzado**: compilar FPC 3.2.2 oficial con
   `make crossall CPU_TARGET=aarch64 OS_TARGET=linux
   BINUTILSPREFIX=aarch64-linux-gnu- CROSSOPT="-O2"` y
   `make crossinstall ... INSTALL_PREFIX=$PWD/../fpc-cross`
   (detalle y validación hello-world en BUILD.md §3). El wrapper
   [`toolchain/bin/fpc`](toolchain/bin/fpc) restringe las
   unidades; exporta `OPENSOLDAT_ROOT` si tu copia no está en
   `~/workspace/opensoldat`.
3. **Stub CSU**: compilar [`toolchain/csu_stub.c`](toolchain/csu_stub.c)
   con el gcc aarch64 (glibc ≥ 2.34 quitó `__libc_csu_*`).
4. **Configurar y compilar** con
   [`toolchain/aarch64.cmake`](toolchain/aarch64.cmake):

   ```bash
   mkdir build && cd build
   FPC=$PWD/../toolchain/bin/fpc cmake ../src \
     -DCMAKE_TOOLCHAIN_FILE=$PWD/../toolchain/aarch64.cmake \
     -DCMAKE_BUILD_TYPE=Release -DBUILD_CLIENT=1 -DBUILD_SERVER=1 \
     -DBUILD_SCRIPTCORE=0 -DADD_ASSETS=1 \
     -DCMAKE_Pascal_FLAGS="-dSDL_NO_X11 -k--allow-shlib-undefined -k$PWD/../toolchain/csu_stub.o"
   make -j4
   ```

   `BUILD_SCRIPTCORE=0` es obligatorio: PascalScript revienta en
   aarch64. Resultado esperado: `opensoldat` y
   `opensoldatserver` ELF ARM aarch64, stripped, GLIBC máx.
   2.34 en el cliente (2.38 en GameNetworkingSockets).
5. **Español**: `python3 translation/make_es_mo.py` regenera
   `es.mo` desde [`translation/es.po`](translation/es.po) con
   tabla hash PJW (imprescindible, ver arriba).
6. **Paquete**: estructura PortMaster con `OpenSoldat.sh`,
   `port.json` (`version: 4` fijo), `gameinfo.xml`, portada y
   carpeta `opensoldat/` (binarios, `soldat.smod`, `libs.aarch64/`,
   `gl4es.aarch64/`, `configs/`, `txt/es.mo`, `opensoldat.gptk`).
   Antes de entregar: `bash -n OpenSoldat.sh`, testzip limpio y
   validador de autoinstall.

## 🧪 Pruebas (qué se verificó y dónde)

| Versión | Dónde | Resultado |
|---|---|---|
| v1 | RG40XX H | Crash `EDivByZero`: `es.mo` sin tabla hash; servidor local caído |
| v2 | RG40XX H | Español OK; servidor moría por correr como root |
| v3 | RG40XX H | Servidor+bots OK, cliente conecta; controles confusos |
| v4 | RG40XX H | Auto-Alpha, menús con cruceta, jetpack LT; mira rápida |
| v5 | RG40XX H | Mira lenta, zoom, resaltado ámbar, voto de mapa |
| v6 | Local + hardware | 34 mapas CTF en rotación/votación |
| v7 | RG40XX H | Zoom -0.45, `mouse_scale 5120`; veredicto experimental/POC |

Sin probar: online (sin buscador; solo conexión directa),
otras consolas/firmwares y partidas largas. Detalle de cada
iteración, con errores y causas raíz, en [BUILD.md](BUILD.md).
