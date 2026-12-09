#!/bin/zsh
# Downloads everything the engine build needs into engine/build/.
#   WINE_SRC  path to the Wine source tarball (see README)
set -euo pipefail

ROOT=${0:A:h}
B=$ROOT/build
WINE_SRC=${WINE_SRC:-$HOME/Downloads/crossover-sources-26.3.0.tar.gz}

LLVM_MINGW=20261020
LLVM_MINGW_SHA256=e9c13e4ede38e715003ffc674d4d00a1088df8235439d1f0c16188ff0704c17e
MOLTENVK=v1.4.2
MOLTENVK_SHA256=f95765a6229cb7b915990a2890ce12ebe36a730b021545d3d52ae69ce4c4024e
SDL2=2.32.10
SDL2_SHA256=5f5993c530f084535c65a6879e9b26ad441169b3e25d789d83287040a9ca5165
GPTK=3.0-3
GPTK_SHA256=d377683937340f914823dbb2e1252b329cbf834ff58907d0293db8cebf0e392e
# Must match MONO_VERSION / GECKO_VERSION in wine/dlls/appwiz.cpl/addons.c.
MONO=10.4.1
MONO_SHA256=a16606ef0724202e6a6848ece6e0cbba64d11e2f11aefe744af1d93c6d9f99bb
GECKO=2.47.4
GECKO_X86_SHA256=2cfc8d5c948602e21eff8a78613e1826f2d033df9672cace87fed56e8310afb6
GECKO_X86_64_SHA256=fd88fc7e537d058d7a8abf0c1ebc90c574892a466de86706a26d254710a82814
WINE_SRC_SHA256=ac99c8ca4b3848f3e81784135f023df266b61c2345726ea55a50b3e030dd6872

mkdir -p "$B"/{src,tools,dl}

verify_sha256() { # file expected
  local file=$1 expected=$2 actual
  actual=$(shasum -a 256 "$file")
  actual=${actual%% *}
  if [[ $actual != $expected ]]; then
    print -u2 -- "SHA-256 mismatch for ${file:t}: expected $expected, got $actual"
    return 1
  fi
}

fetch() { # url dest expected
  local url=$1 dest=$2 expected=$3
  if [[ -f $dest ]]; then
    if ! verify_sha256 "$dest" "$expected"; then
      rm -f "$dest"
      return 1
    fi
    return
  fi
  curl -fL --retry 3 -o "$dest.part" "$url"
  if ! verify_sha256 "$dest.part" "$expected"; then
    rm -f "$dest.part"
    return 1
  fi
  mv -f "$dest.part" "$dest"
}

fetch "https://github.com/mstorsjo/llvm-mingw/releases/download/$LLVM_MINGW/llvm-mingw-$LLVM_MINGW-ucrt-macos-universal.tar.xz" "$B/dl/llvm-mingw.tar.xz" "$LLVM_MINGW_SHA256"
fetch "https://github.com/KhronosGroup/MoltenVK/releases/download/$MOLTENVK/MoltenVK-macos.tar" "$B/dl/moltenvk.tar" "$MOLTENVK_SHA256"
fetch "https://github.com/libsdl-org/SDL/releases/download/release-$SDL2/SDL2-$SDL2.tar.gz" "$B/dl/sdl2.tar.gz" "$SDL2_SHA256"
# Only used for its prebuilt x86_64 dylibs and Apple's D3DMetal; its Wine is not used.
fetch "https://github.com/Gcenx/game-porting-toolkit/releases/download/Game-Porting-Toolkit-$GPTK/game-porting-toolkit-$GPTK.tar.xz" "$B/dl/gptk.tar.xz" "$GPTK_SHA256"

fetch "https://dl.winehq.org/wine/wine-mono/$MONO/wine-mono-$MONO-x86.tar.xz" "$B/dl/wine-mono.tar.xz" "$MONO_SHA256"
fetch "https://dl.winehq.org/wine/wine-gecko/$GECKO/wine-gecko-$GECKO-x86.tar.xz" "$B/dl/wine-gecko-x86.tar.xz" "$GECKO_X86_SHA256"
fetch "https://dl.winehq.org/wine/wine-gecko/$GECKO/wine-gecko-$GECKO-x86_64.tar.xz" "$B/dl/wine-gecko-x86_64.tar.xz" "$GECKO_X86_64_SHA256"

[[ -d "$B/tools/llvm-mingw" ]] || { tar -xf "$B/dl/llvm-mingw.tar.xz" -C "$B/tools" && mv "$B"/tools/llvm-mingw-* "$B/tools/llvm-mingw"; }
[[ -d "$B/tools/MoltenVK" ]]   || tar -xf "$B/dl/moltenvk.tar" -C "$B/tools"
[[ -d "$B/src/sdl2" ]]         || { tar -xzf "$B/dl/sdl2.tar.gz" -C "$B/src" && mv "$B/src/SDL2-$SDL2" "$B/src/sdl2"; }
[[ -d "$B/src/gptk" ]]         || { mkdir -p "$B/src/gptk" && tar -xf "$B/dl/gptk.tar.xz" -C "$B/src/gptk"; }
# WINE_SRC is the user's own file: on a mismatch, stop and say so, but never delete it.
if [[ ! -d "$B/src/sources" ]]; then
  [[ -f "$WINE_SRC" ]] || { print -u2 -- "Wine source tarball not found: $WINE_SRC"; exit 1; }
  verify_sha256 "$WINE_SRC" "$WINE_SRC_SHA256"
  tar -xzf "$WINE_SRC" -C "$B/src"
fi

xattr -dr com.apple.quarantine "$B/tools" "$B/src/gptk" 2>/dev/null || true
# Build tools run natively (arm64); only the libraries Wine links have to be x86_64.
brew list bison mingw-w64 meson glslang >/dev/null 2>&1 || brew install bison mingw-w64 meson glslang

echo "fetch ok"
