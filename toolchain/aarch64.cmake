# Cross toolchain: x86_64 host -> aarch64-linux (PortMaster / H700)
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# Ajusta OS_ROOT a tu copia de trabajo (o exporta OPENSOLDAT_ROOT)
if(DEFINED ENV{OPENSOLDAT_ROOT})
  set(OS_ROOT "$ENV{OPENSOLDAT_ROOT}")
else()
  set(OS_ROOT "$ENV{HOME}/workspace/opensoldat")
endif()
set(CMAKE_SYSROOT "${OS_ROOT}/sysroot-arm64")

set(CMAKE_C_COMPILER aarch64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)
set(CMAKE_AR aarch64-linux-gnu-ar)
set(CMAKE_RANLIB aarch64-linux-gnu-ranlib)
set(CMAKE_STRIP aarch64-linux-gnu-strip)

set(CMAKE_FIND_ROOT_PATH "${OS_ROOT}/sysroot-arm64" /usr/aarch64-linux-gnu)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# Pascal cross compiler (wrapper around ppcrossa64)
set(CMAKE_Pascal_COMPILER "${OS_ROOT}/toolchain/bin/fpc")

# Dependencies from extracted arm64 sysroot
set(OPENSSL_ROOT_DIR "${OS_ROOT}/sysroot-arm64/usr")
set(OPENSSL_INCLUDE_DIR "${OS_ROOT}/sysroot-arm64/usr/include")
set(OPENSSL_CRYPTO_LIBRARY "${OS_ROOT}/sysroot-arm64/usr/lib/aarch64-linux-gnu/libcrypto.so")
set(OPENSSL_SSL_LIBRARY "${OS_ROOT}/sysroot-arm64/usr/lib/aarch64-linux-gnu/libssl.so")
set(Protobuf_INCLUDE_DIR "${OS_ROOT}/sysroot-arm64/usr/include")
set(Protobuf_LIBRARY "${OS_ROOT}/sysroot-arm64/usr/lib/aarch64-linux-gnu/libprotobuf.so")
set(Protobuf_LITE_LIBRARY "${OS_ROOT}/sysroot-arm64/usr/lib/aarch64-linux-gnu/libprotobuf-lite.so")
set(Protobuf_PROTOC_LIBRARY "${OS_ROOT}/sysroot-arm64/usr/lib/aarch64-linux-gnu/libprotoc.so")
set(Protobuf_PROTOC_EXECUTABLE /usr/bin/protoc)
set(PHYSFS_LIBRARY "${OS_ROOT}/sysroot-arm64/usr/lib/aarch64-linux-gnu/libphysfs.so")
set(PHYSFS_INCLUDE_DIR "${OS_ROOT}/sysroot-arm64/usr/include")

# Linker: allow unresolved symbols from sysroot shared libs (their deps
# resolve on the console firmware / bundled libs)
add_link_options(-Wl,--allow-shlib-undefined)
