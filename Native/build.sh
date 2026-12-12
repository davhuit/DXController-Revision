#!/bin/sh
# Compilation croisee de DXCRev.dll depuis Linux (clang + lld-link), sans Visual Studio.
# Prerequis : clang, lld, llvm-dlltool, et les bibliotheques d'import Windows de mingw-w64
# (paquet Debian/Ubuntu mingw-w64-i686-dev). SDL3 est telecharge par fetch-sdl3.sh.
set -e
cd "$(dirname "$0")"
sh ./fetch-sdl3.sh
OUT=build; mkdir -p $OUT
SDK=sdk; SDL=external/SDL3
MINGW_LIB=${MINGW_LIB:-/usr/i686-w64-mingw32/lib}
CFLAGS="--driver-mode=cl --target=i686-pc-windows-msvc -fms-compatibility-version=19.29 /c /O2 /EHsc /GR- /Zc:wchar_t- /GS- /std:c++17 /arch:SSE2 /clang:-fno-math-errno
 /DDXC_CROSS /D_WIN32 /DWIN32 /DUNICODE /D_UNICODE /DNOMINMAX /D_REALLY_WANT_DEBUG /DNDEBUG
 /DSDL_DISABLE_ANALYZE_MACROS /DSDL_DISABLE_ALLOCA
 /DCORE_API=__declspec(dllimport) /DENGINE_API=__declspec(dllimport) /DEXTENSION_API=__declspec(dllimport)
 -imsvc compat/stl -imsvc compat/crt
 /I$SDK/Core/Inc /I$SDK/Engine/Inc /I$SDK/Extension/Inc /I$SDL/include -Wno-everything"
OBJS=""
for f in src/*.cpp compat/dxc_runtime.cpp; do
  o=$OUT/$(basename "$f" .cpp).obj
  clang $CFLAGS "$f" /Fo"$o" 2>&1 | grep -E "error" | head -15 | sed "s|^|$(basename $f): |"; [ -f "$o" ] || FAIL=1
  OBJS="$OBJS $o"
done
[ -z "$FAIL" ] || exit 1
llvm-dlltool -m i386 -d msvcr120.def -l $OUT/msvcr120.lib -k
lld-link /nologo /dll /machine:x86 /out:$OUT/DXCRev.dll /entry:DXCRevEntry /nodefaultlib /safeseh:no $OBJS \
  $SDK/Core/lib/Core.lib $SDK/Engine/lib/Engine.lib $SDK/Extension/lib/Extension.lib $SDL/lib/x86/SDL3.lib \
  $OUT/msvcr120.lib $MINGW_LIB/libkernel32.a $MINGW_LIB/libuser32.a $MINGW_LIB/libshlwapi.a
echo "OK : $OUT/DXCRev.dll"
