// En-tete commun de la DLL. Avec Visual Studio : vrais en-tetes Windows.
// Avec la compilation clang croisee (DXC_CROSS) : declarations minimales de compat/.
#pragma once
#ifdef DXC_CROSS
#include "../compat/crt/dxc_win32.h"
#else
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <shlwapi.h>
#endif
#include <cassert>

#pragma pack(push,4)
#include <Engine.h>
#include <Extension.h>
#pragma pack(pop)
