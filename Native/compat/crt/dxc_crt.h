// Declarations C minimales pour la compilation clang (cible i686-pc-windows-msvc,
// /Zc:wchar_t-). Les fonctions viennent de msvcr120.dll (livree avec Revision).
// Inutile avec Visual Studio, qui a ses propres en-tetes.
#pragma once
#ifndef _WCHAR_T_DEFINED
typedef unsigned short wchar_t;
#define _WCHAR_T_DEFINED
#endif
#include <stddef.h>
#include <stdarg.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
#define _CRTIMP __declspec(dllimport)
_CRTIMP void*  __cdecl memcpy(void*, const void*, size_t);
_CRTIMP void*  __cdecl memmove(void*, const void*, size_t);
_CRTIMP void*  __cdecl memset(void*, int, size_t);
_CRTIMP int    __cdecl memcmp(const void*, const void*, size_t);
_CRTIMP size_t __cdecl strlen(const char*);
_CRTIMP int    __cdecl strcmp(const char*, const char*);
_CRTIMP int    __cdecl strncmp(const char*, const char*, size_t);
_CRTIMP char*  __cdecl strchr(const char*, int);
_CRTIMP char*  __cdecl strstr(const char*, const char*);
_CRTIMP size_t __cdecl wcslen(const wchar_t*);
_CRTIMP int    __cdecl wcscmp(const wchar_t*, const wchar_t*);
_CRTIMP int    __cdecl wcsncmp(const wchar_t*, const wchar_t*, size_t);
_CRTIMP wchar_t* __cdecl wcschr(const wchar_t*, wchar_t);
_CRTIMP wchar_t* __cdecl wcsrchr(const wchar_t*, wchar_t);
_CRTIMP wchar_t* __cdecl wcsstr(const wchar_t*, const wchar_t*);
_CRTIMP wchar_t* __cdecl wcscpy(wchar_t*, const wchar_t*);
_CRTIMP wchar_t* __cdecl wcsncpy(wchar_t*, const wchar_t*, size_t);
_CRTIMP wchar_t* __cdecl wcscat(wchar_t*, const wchar_t*);
_CRTIMP int    __cdecl _wcsicmp(const wchar_t*, const wchar_t*);
_CRTIMP int    __cdecl _wcsnicmp(const wchar_t*, const wchar_t*, size_t);
_CRTIMP wchar_t* __cdecl _wcsupr(wchar_t*);
_CRTIMP double __cdecl wcstod(const wchar_t*, wchar_t**);
_CRTIMP long   __cdecl wcstol(const wchar_t*, wchar_t**, int);
_CRTIMP unsigned long __cdecl wcstoul(const wchar_t*, wchar_t**, int);
_CRTIMP wchar_t* __cdecl wcstok_s(wchar_t*, const wchar_t*, wchar_t**);
_CRTIMP int    __cdecl wcscpy_s(wchar_t*, size_t, const wchar_t*);
_CRTIMP int    __cdecl wcsncpy_s(wchar_t*, size_t, const wchar_t*, size_t);
_CRTIMP int    __cdecl wcscat_s(wchar_t*, size_t, const wchar_t*);
_CRTIMP int    __cdecl swprintf_s(wchar_t*, size_t, const wchar_t*, ...);
_CRTIMP int    __cdecl _snwprintf_s(wchar_t*, size_t, size_t, const wchar_t*, ...);
_CRTIMP int    __cdecl _vsnwprintf(wchar_t*, size_t, const wchar_t*, va_list);
_CRTIMP int    __cdecl _snwprintf(wchar_t*, size_t, const wchar_t*, ...);
_CRTIMP int    __cdecl _wtoi(const wchar_t*);
_CRTIMP double __cdecl _wtof(const wchar_t*);
_CRTIMP int    __cdecl iswspace(unsigned short);
_CRTIMP int    __cdecl iswdigit(unsigned short);
_CRTIMP int    __cdecl iswalpha(unsigned short);
_CRTIMP int    __cdecl iswalnum(unsigned short);
_CRTIMP int    __cdecl iswupper(unsigned short);
_CRTIMP wchar_t __cdecl towupper(wchar_t);
_CRTIMP wchar_t __cdecl towlower(wchar_t);
_CRTIMP int    __cdecl toupper(int);
_CRTIMP int    __cdecl tolower(int);
_CRTIMP int    __cdecl abs(int);
_CRTIMP long   __cdecl labs(long);
_CRTIMP double __cdecl atof(const char*);
_CRTIMP int    __cdecl atoi(const char*);
_CRTIMP void*  __cdecl malloc(size_t);
_CRTIMP void*  __cdecl calloc(size_t, size_t);
_CRTIMP void*  __cdecl realloc(void*, size_t);
_CRTIMP void   __cdecl free(void*);
_CRTIMP void   __cdecl qsort(void*, size_t, size_t, int (__cdecl*)(const void*, const void*));
_CRTIMP double __cdecl exp(double);
_CRTIMP double __cdecl pow(double, double);
_CRTIMP double __cdecl log(double);
_CRTIMP double __cdecl sqrt(double);
_CRTIMP double __cdecl fabs(double);
_CRTIMP double __cdecl floor(double);
_CRTIMP double __cdecl ceil(double);
_CRTIMP double __cdecl fmod(double, double);
_CRTIMP double __cdecl sin(double);
_CRTIMP double __cdecl cos(double);
_CRTIMP double __cdecl tan(double);
_CRTIMP double __cdecl atan(double);
_CRTIMP double __cdecl atan2(double, double);
_CRTIMP double __cdecl acos(double);
_CRTIMP double __cdecl asin(double);
_CRTIMP double __cdecl tanh(double);
_CRTIMP int    __cdecl _finite(double);
_CRTIMP int    __cdecl _isnan(double);
_CRTIMP void*  __cdecl _alloca(size_t);
_CRTIMP void*  __cdecl _aligned_malloc(size_t, size_t);
_CRTIMP void   __cdecl _aligned_free(void*);
_CRTIMP int    __cdecl _wcsnicmp(const wchar_t*, const wchar_t*, size_t);
_CRTIMP int    __cdecl _stricmp(const char*, const char*);
_CRTIMP int    __cdecl _strnicmp(const char*, const char*, size_t);
_CRTIMP int    __cdecl rand(void);
_CRTIMP void   __cdecl srand(unsigned);
_CRTIMP int    __cdecl _vsnprintf(char*, size_t, const char*, va_list);
_CRTIMP int    __cdecl sprintf(char*, const char*, ...);
_CRTIMP int    __cdecl swprintf(wchar_t*, size_t, const wchar_t*, ...);
_CRTIMP int    __cdecl _snprintf(char*, size_t, const char*, ...);
_CRTIMP float  __cdecl strtof(const char*, char**);
_CRTIMP double __cdecl strtod(const char*, char**);
_CRTIMP long   __cdecl strtol(const char*, char**, int);
_CRTIMP int    __cdecl _wcsicoll(const wchar_t*, const wchar_t*);
#ifdef __cplusplus
}
#endif
#define _TRUNCATE ((size_t)-1)
#define _countof(a) (sizeof(a)/sizeof((a)[0]))
#ifdef __cplusplus
template<size_t N> inline int wcsncpy_s(wchar_t (&d)[N], const wchar_t* s, size_t n) { return ::wcsncpy_s(d, N, s, n); }
template<size_t N> inline int wcscpy_s(wchar_t (&d)[N], const wchar_t* s) { return ::wcscpy_s(d, N, s); }
template<size_t N> inline int wcscat_s(wchar_t (&d)[N], const wchar_t* s) { return ::wcscat_s(d, N, s); }
template<size_t N, class... A> inline int swprintf_s(wchar_t (&d)[N], const wchar_t* f, A... a) { return ::swprintf_s(d, N, f, a...); }
template<size_t N, class... A> inline int _snwprintf_s(wchar_t (&d)[N], size_t c, const wchar_t* f, A... a) { return ::_snwprintf_s(d, N, c, f, a...); }
#endif
