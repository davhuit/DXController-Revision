// Petits morceaux de runtime C/C++ normalement fournis par la CRT statique de Visual
// Studio, pour la compilation clang croisee (DXC_CROSS uniquement).
#ifdef DXC_CROSS
#include <stddef.h>

extern "C" int _fltused = 0;
// La DLL n'est jamais dechargee avant la fin du processus : pas de destructeurs a la sortie.
extern "C" int __cdecl atexit(void (__cdecl*)()) { return 0; }
extern "C" void __cdecl __std_terminate() { __builtin_trap(); }

// Vtable de type_info : seulement un marqueur pour les descripteurs RTTI des catch.
extern "C" void* DXCFakeTypeInfoVtbl[2] = { 0, 0 };
#pragma comment(linker, "/alternatename:??_7type_info@@6B@=_DXCFakeTypeInfoVtbl")

// Sonde de pile (_chkstk) pour les fonctions a gros cadre de pile (meme code que compiler-rt).
extern "C" __declspec(naked) void __cdecl _chkstk()
{
	__asm {
		push ecx
		cmp  eax, 0x1000
		lea  ecx, [esp+8]
		jb   done
	probe:
		sub  ecx, 0x1000
		test [ecx], ecx
		sub  eax, 0x1000
		cmp  eax, 0x1000
		ja   probe
	done:
		sub  ecx, eax
		test [ecx], ecx
		lea  eax, [esp+4]
		mov  esp, ecx
		mov  ecx, [eax-4]
		push dword ptr [eax]
		sub  eax, esp
		ret
	}
}

// Point d'entree : constructeurs statiques (enregistrement des classes UE), puis DllMain.
typedef void (__cdecl *PVFV)();
#pragma section(".CRT$XCA", read)
#pragma section(".CRT$XCZ", read)
extern "C" __declspec(allocate(".CRT$XCA")) PVFV __xc_a[] = { 0 };
extern "C" __declspec(allocate(".CRT$XCZ")) PVFV __xc_z[] = { 0 };
__declspec(dllexport) int __stdcall DllMain(void*, unsigned long, void*);
extern "C" int __stdcall DXCRevEntry(void* h, unsigned long Reason, void* R)
{
	if (Reason == 1)
		for (PVFV* p = __xc_a; p < __xc_z; ++p) if (*p) (*p)();
	return DllMain(h, Reason, R);
}
#endif
