#pragma once
#include "dxc_crt.h"
#ifdef __cplusplus
extern "C" {
#endif
_CRTIMP uintptr_t __cdecl _beginthreadex(void*, unsigned, unsigned (__stdcall*)(void*), void*, unsigned, unsigned*);
_CRTIMP void __cdecl _endthreadex(unsigned);
#ifdef __cplusplus
}
#endif
