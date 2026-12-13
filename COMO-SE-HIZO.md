# Cómo se hizo el port de OpenSoldat a PortMaster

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
