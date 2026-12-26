#!/bin/bash

# Use specific release:
SCRIPT_URL="https://github.com/gstjee/SVT-AV1_hybrid/releases/download/h_v2.33/svt-av1-hybrid-static.tar.gz"

# Or directly pick from dist/ (avoid it as next FFMPEG Build run will fetch from cache due to same URL)
#   SCRIPT_URL="https://raw.githubusercontent.com/gstjee/SVT-AV1_hybrid/main/dist/svt-av1-hybrid-static.tar.gz"

ffbuild_enabled() {
    [[ $TARGET == linux64 ]] || return -1
    (( $(ffbuild_ffver) > 700 )) || return -1
    return 0
}

ffbuild_dockerdl() {
    echo "curl -fsSL \"$SCRIPT_URL\" -o svt-av1-hybrid-static.tar.gz"
}

ffbuild_dockerbuild() {
    mkdir -p "$FFBUILD_DESTDIR$FFBUILD_PREFIX"
    tar -xzf svt-av1-hybrid-static.tar.gz -C "$FFBUILD_DESTDIR$FFBUILD_PREFIX"
    if [ -d "$FFBUILD_DESTDIR$FFBUILD_PREFIX/lib64" ]; then
        mkdir -p "$FFBUILD_DESTDIR$FFBUILD_PREFIX/lib"
        cp -a "$FFBUILD_DESTDIR$FFBUILD_PREFIX/lib64/." "$FFBUILD_DESTDIR$FFBUILD_PREFIX/lib/"
        rm -rf "$FFBUILD_DESTDIR$FFBUILD_PREFIX/lib64"
    fi
    sed -i \
        -e "s|^prefix=.*|prefix=$FFBUILD_PREFIX|" \
        -e "s|^libdir=.*|libdir=\${prefix}/lib|" \
        "$FFBUILD_DESTDIR$FFBUILD_PREFIX/lib/pkgconfig/SvtAv1Enc.pc"
}

ffbuild_configure() {
    echo --enable-libsvtav1
}

ffbuild_unconfigure() {
    (( $(ffbuild_ffver) >= 404 )) || return 0
    echo --disable-libsvtav1
}
