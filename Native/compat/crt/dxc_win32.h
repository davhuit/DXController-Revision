// Declarations Win32 minimales pour la compilation clang croisee (pas de windows.h).
#pragma once
#include "dxc_crt.h"
#ifdef __cplusplus
extern "C" {
#endif
typedef void* HMODULE_; typedef void* HWND_;
#define WINIMP __declspec(dllimport)
WINIMP void* __stdcall LoadLibraryW(const wchar_t*);
WINIMP void* __stdcall GetProcAddress(void*, const char*);
WINIMP void* __stdcall GetModuleHandleW(const wchar_t*);
WINIMP unsigned long __stdcall GetModuleFileNameW(void*, wchar_t*, unsigned long);
WINIMP unsigned long long __stdcall GetTickCount64(void);
WINIMP unsigned long __stdcall GetTickCount(void);
WINIMP int __stdcall QueryPerformanceCounter(unsigned long long*);
WINIMP int __stdcall QueryPerformanceFrequency(unsigned long long*);
WINIMP int __stdcall WideCharToMultiByte(unsigned, unsigned long, const wchar_t*, int, char*, int, const char*, int*);
WINIMP int __stdcall MultiByteToWideChar(unsigned, unsigned long, const char*, int, wchar_t*, int);
WINIMP void* __stdcall GetForegroundWindow(void);
WINIMP long  __stdcall SetWindowLongW(void*, int, long);
WINIMP long  __stdcall CallWindowProcW(long, void*, unsigned, unsigned, long);
WINIMP int   __stdcall PostMessageW(void*, unsigned, unsigned, long);
WINIMP int   __stdcall IsWindow(void*);
typedef struct tagRECT { long left, top, right, bottom; } RECT;
WINIMP int   __stdcall GetWindowRect(void*, RECT*);
WINIMP int   __stdcall GetClipCursor(RECT*);
WINIMP int   __stdcall ClipCursor(const RECT*);
WINIMP void  __stdcall OutputDebugStringW(const wchar_t*);
WINIMP short __stdcall GetAsyncKeyState(int);
WINIMP int   __stdcall VirtualProtect(void*, unsigned long, unsigned long, unsigned long*);
WINIMP int   __stdcall FlushInstructionCache(void*, const void*, unsigned long);
WINIMP void* __stdcall GetCurrentProcess(void);
WINIMP int __stdcall PathRemoveFileSpecW(wchar_t*);
WINIMP int __stdcall PathAppendW(wchar_t*, const wchar_t*);
WINIMP int __stdcall PathFileExistsW(const wchar_t*);
#ifdef __cplusplus
}
#endif
#define MAX_PATH 260
#define CP_UTF8 65001
#define WINAPI __stdcall
#define DLL_PROCESS_ATTACH 1
#define GWL_WNDPROC (-4)
#define WM_APP 0x8000
#define VK_SHIFT 0x10
#define VK_CONTROL 0x11
#define VK_MENU 0x12
#define VK_LWIN 0x5B
#define VK_RWIN 0x5C
#define WM_SETFOCUS 0x0007
#define WM_KILLFOCUS 0x0008
#define PAGE_EXECUTE_READWRITE 0x40
typedef int BOOL;
typedef void* HMODULE;
typedef void* HWND;
typedef unsigned long long ULONGLONG;
