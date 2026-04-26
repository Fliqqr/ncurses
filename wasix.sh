#!/bin/bash

set -xe

if [[ -z "${WASI_SDK_PATH}" ]]; then
    echo "WASI_SDK_PATH environment variable is not set."
    exit 1
fi

if [[ -z "${WASIX_SYSROOT}" ]]; then
    echo "WASIX_SYSROOT environment variable is not set. Using the default"
    exit 1
fi

export CC="wasixcc"
export CXX="wasix++"
export AR="wasixar"
export RANLIB="wasixranlib"
export NM="wasixnm"
export CFLAGS="\
--sysroot=$WASIX_SYSROOT \
--target=wasm32-wasi \
-matomics \
-mbulk-memory \
-mmutable-globals \
-pthread \
-mthread-model posix \
-ftls-model=local-exec \
-fno-trapping-math \
-D_WASI_EMULATED_MMAN \
-D_WASI_EMULATED_SIGNAL \
-D_WASI_EMULATED_PROCESS_CLOCKS \
-DUSE_TIMEGM \
-DOPENSSL_NO_SECURE_MEMORY \
-DOPENSSL_NO_DGRAM \
-DOPENSSL_THREADS \
-O3 \
-g \
-fwasm-exceptions \
-flto"

./configure --enable-static --disable-shared --host=wasm32-wasi --without-tests --without-cxx-binding

make -j4

$RANLIB lib/libncurses.a