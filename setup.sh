#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
app="${CX_APP:-/Applications/CrossOver.app}"
origin="$app/Contents/SharedSupport/CrossOver"
bottle="${1:?Pass the absolute path of a stopped CrossOver bottle containing Azur Promilia JP}"
game=drive_c/YostarGames/AZUPRO_JP
launcher="${game}_Gamelauncher/AZUPRO_JP_Gamelauncher.exe"
[[ "$bottle" = /* && -f "$bottle/$game/AzurPromiliaJP.exe" && -f "$bottle/$launcher" ]] ||
    { echo "Expected the default Yostar JP installation in a bottle." >&2; exit 1; }
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
case "$version" in
    26.3|26.3.0) ;;
    *) echo "Requires CrossOver 26.3.0." >&2; exit 1 ;;
esac
[[ ! -e local ]] || { echo "local already exists. Use a fresh checkout." >&2; exit 1; }
export PATH="$(brew --prefix bison)/bin:$PATH" MACOSX_DEPLOYMENT_TARGET=15.0
for tool in x86_64-w64-mingw32-gcc clang bison git make; do command -v "$tool" >/dev/null; done
mkdir -p build local/bottles
cd build
archive=crossover-sources-26.3.0.tar.gz
if [[ ! -f "$archive" ]]; then
    curl -fL "https://media.codeweavers.com/pub/crossover/source/$archive" -o "$archive"
fi
echo "ac99c8ca4b3848f3e81784135f023df266b61c2345726ea55a50b3e030dd6872  $archive" | shasum -a 256 -c -
tar xzf "$archive" sources/wine
(cd sources/wine && patch -p1 -f < "$root/rosetta-nop.patch")
mkdir obj
cd obj
CC="clang -arch x86_64" CXX="clang++ -arch x86_64" OBJC="clang -arch x86_64" \
    ../sources/wine/configure --build=x86_64-apple-darwin --host=x86_64-apple-darwin \
    --enable-archs=x86_64 --disable-tests --without-x --without-freetype --without-gnutls \
    --without-sdl --without-vulkan --without-krb5 --without-gstreamer --without-gphoto \
    --without-sane --without-pcap --without-usb --without-cups --without-coreaudio
make -j"${JOBS:-4}" dlls/ntdll/ntdll.so
cx="$root/local/runtime"
copy="$root/local/bottles/Promilia"
cp -cR "$origin" "$cx"
unix="$cx/lib/wine/x86_64-unix"
install -m 755 dlls/ntdll/ntdll.so "$unix/ntdll.so"
codesign --force --sign - "$unix/ntdll.so"
codesign --verify "$unix/ntdll.so"
cp -cR "$bottle" "$copy"
cp "$cx/lib/dxmt/x86_64-unix/winemetal.so" "$unix/"
for dll in d3d10core d3d11 dxgi winemetal; do
    file="$cx/lib/dxmt/x86_64-windows/$dll.dll"
    cp "$file" "$cx/lib/wine/x86_64-windows/"
    cp "$file" "$copy/drive_c/windows/system32/"
done
export CX_BOTTLE_PATH="$root/local/bottles"
x86_64-w64-mingw32-gcc -D_WIN32_WINNT=0x0a00 -O1 "$root/smoke.c" -o "$root/build/smoke.exe"
"$cx/bin/wine" --bottle Promilia "$root/build/smoke.exe"
