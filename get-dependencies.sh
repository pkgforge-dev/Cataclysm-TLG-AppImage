#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm glslang hicolor-icon-theme sdl3_image sdl3_mixer sdl3_ttf

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building Cataclysm-TLG..."
echo "---------------------------------------------------------------"
REPO="https://github.com/Cataclysm-TLG/Cataclysm-TLG"
VERSION="$(git ls-remote "$REPO" HEAD | cut -c 1-9 | head -1)"
git clone --depth 1 "$REPO" ./Cataclysm-TLG
echo "$VERSION" > ~/version

if [ "$ARCH" = "aarch64" ]; then
  sed -i '/^ifeq (\$(TARGETSYSTEM),LINUX)$/,/^endif$/{
  s/^  CFLAGS += -mcx16$/  ifneq (,$(filter x86_64% i686%,$(shell $(CXX) -dumpmachine)))\n    CFLAGS += -mcx16/
  s/^  CXXFLAGS += -mcx16$/    CXXFLAGS += -mcx16\n  endif/
  }' Cataclysm-TLG/Makefile
fi

cd ./Cataclysm-TLG
export LDFLAGS="${LDFLAGS:-}" && export LDFLAGS="${LDFLAGS/-Wl,-z,pack-relative-relocs/}"
export CXXFLAGS="${CXXFLAGS:-} -Wno-error=maybe-uninitialized -Wno-error=sfinae-incomplete"; for flag in "-Wp,-D_GLIBCXX_ASSERTIONS" "-fcf-protection" "-fstack-clash-protection"; do CXXFLAGS="${CXXFLAGS/$flag/}"; done
make -j$(nproc) PREFIX=/usr PCH=0 RELEASE=1 USE_XDG_DIR=1 LTO=1 RUNTESTS=0 TESTS=0 LINTJSON=0 ASTYLE=0 LOCALIZE=1 LANGUAGES=all install
make -j$(nproc) PREFIX=/usr PCH=0 RELEASE=1 USE_XDG_DIR=1 LTO=1 RUNTESTS=0 TESTS=0 LINTJSON=0 ASTYLE=0 LOCALIZE=1 LANGUAGES=all TILES=1 SOUND=1 install
