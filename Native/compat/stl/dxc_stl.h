// Mini-implementation de la partie de la bibliotheque standard C++ utilisee par le
// code manette (vector, wstring, function, min/max...). Sert uniquement a la
// compilation clang croisee (sans Visual Studio) ; avec MSVC, la vraie STL est utilisee.
#pragma once
#include "../crt/dxc_crt.h"
#include <stdint.h>

// Attention : les placements new passent toujours par static_cast<void*>. Sinon, pour un
// tableau de wchar_t (= TCHAR ici), le compilateur prefere l'operator new(size, const TCHAR*)
// d'Unreal, qui ALLOUE au lieu de construire en place.
#ifndef __PLACEMENT_NEW_INLINE
#define __PLACEMENT_NEW_INLINE
inline void* operator new(size_t, void* p) noexcept { return p; }
inline void  operator delete(void*, void*) noexcept {}
#endif

namespace std {
using ::size_t;
typedef ::int8_t int8_t;   typedef ::uint8_t uint8_t;
typedef ::int16_t int16_t; typedef ::uint16_t uint16_t;
typedef ::int32_t int32_t; typedef ::uint32_t uint32_t;
typedef ::int64_t int64_t; typedef ::uint64_t uint64_t;
typedef ::intptr_t intptr_t; typedef ::uintptr_t uintptr_t;

template<class T> struct remove_reference      { typedef T type; };
template<class T> struct remove_reference<T&>  { typedef T type; };
template<class T> struct remove_reference<T&&> { typedef T type; };
template<class T> constexpr typename remove_reference<T>::type&& move(T&& t) noexcept
{ return static_cast<typename remove_reference<T>::type&&>(t); }
template<class T> constexpr T&& forward(typename remove_reference<T>::type& t) noexcept { return static_cast<T&&>(t); }
template<class T> constexpr T&& forward(typename remove_reference<T>::type&& t) noexcept { return static_cast<T&&>(t); }
template<class T> void swap(T& a, T& b) { T t(move(a)); a = move(b); b = move(t); }

template<class T> constexpr const T& min(const T& a, const T& b) { return (b < a) ? b : a; }
template<class T> constexpr const T& max(const T& a, const T& b) { return (a < b) ? b : a; }
template<class T> constexpr const T& clamp(const T& v, const T& lo, const T& hi) { return v < lo ? lo : (hi < v ? hi : v); }

// ---- maths ----
inline float  sqrt(float x)  { return __builtin_sqrtf(x); }
inline double sqrt(double x) { return __builtin_sqrt(x); }
inline float  fabs(float x)  { return __builtin_fabsf(x); }
inline double fabs(double x) { return __builtin_fabs(x); }
inline float  abs(float x)   { return __builtin_fabsf(x); }
inline double abs(double x)  { return __builtin_fabs(x); }
inline int    abs(int x)     { return x < 0 ? -x : x; }
inline long   abs(long x)    { return x < 0 ? -x : x; }
inline float  exp(float x)   { return (float)::exp(x); }
inline double exp(double x)  { return ::exp(x); }
inline float  pow(float a, float b)   { return (float)::pow(a, b); }
inline double pow(double a, double b) { return ::pow(a, b); }
inline float  log(float x)   { return (float)::log(x); }
inline double log(double x)  { return ::log(x); }
inline float  floor(float x) { return (float)::floor(x); }
inline double floor(double x){ return ::floor(x); }
inline float  ceil(float x)  { return (float)::ceil(x); }
inline double ceil(double x) { return ::ceil(x); }
inline float  tanh(float x)  { return (float)::tanh(x); }
inline double tanh(double x) { return ::tanh(x); }
inline float  atan2(float a, float b) { return (float)::atan2(a, b); }
inline double atan2(double a, double b) { return ::atan2(a, b); }
inline float  fmod(float a, float b) { return (float)::fmod(a, b); }
inline double fmod(double a, double b) { return ::fmod(a, b); }
inline float  round(float x) { return __builtin_roundf(x); }
inline double round(double x){ return __builtin_round(x); }
inline float  lround(float x) = delete;
inline bool   isfinite(float x)  { return __builtin_isfinite(x); }
inline bool   isfinite(double x) { return __builtin_isfinite(x); }
inline bool   isnan(float x)     { return __builtin_isnan(x); }
inline bool   isnan(double x)    { return __builtin_isnan(x); }
inline float  copysign(float a, float b) { return __builtin_copysignf(a, b); }
using ::wcstod; using ::wcstol; using ::wcstoul; using ::wcslen; using ::wcscmp; using ::wcsncmp;
using ::wcschr; using ::wcsstr; using ::memcpy; using ::memset; using ::memcmp; using ::memmove; using ::strlen;
using ::malloc; using ::free; using ::towlower; using ::towupper; using ::iswspace;

// ---- vector ----
template<class T> class vector
{
	T* m_p = nullptr; size_t m_n = 0, m_cap = 0;
	void grow(size_t want)
	{
		if (want <= m_cap) return;
		size_t c = m_cap ? m_cap * 2 : 4; if (c < want) c = want;
		T* np = (T*)::malloc(c * sizeof(T));
		for (size_t i = 0; i < m_n; ++i) { ::new (static_cast<void*>(np + i)) T(std::move(m_p[i])); m_p[i].~T(); }
		::free(m_p); m_p = np; m_cap = c;
	}
public:
	typedef T value_type; typedef T* iterator; typedef const T* const_iterator; typedef size_t size_type;
	vector() {}
	vector(const vector& o) { reserve(o.m_n); for (size_t i = 0; i < o.m_n; ++i) push_back(o.m_p[i]); }
	vector(vector&& o) noexcept : m_p(o.m_p), m_n(o.m_n), m_cap(o.m_cap) { o.m_p = nullptr; o.m_n = o.m_cap = 0; }
	vector(size_t n) { resize(n); }
	vector(size_t n, const T& v) { reserve(n); for (size_t i = 0; i < n; ++i) push_back(v); }
	~vector() { clear(); ::free(m_p); }
	vector& operator=(const vector& o) { if (this != &o) { clear(); reserve(o.m_n); for (size_t i = 0; i < o.m_n; ++i) push_back(o.m_p[i]); } return *this; }
	vector& operator=(vector&& o) noexcept { if (this != &o) { clear(); ::free(m_p); m_p = o.m_p; m_n = o.m_n; m_cap = o.m_cap; o.m_p = nullptr; o.m_n = o.m_cap = 0; } return *this; }
	size_t size() const { return m_n; }
	bool empty() const { return m_n == 0; }
	void reserve(size_t n) { grow(n); }
	void resize(size_t n) { grow(n); while (m_n < n) ::new (static_cast<void*>(m_p + m_n++)) T(); while (m_n > n) m_p[--m_n].~T(); }
	void clear() { while (m_n) m_p[--m_n].~T(); }
	void push_back(const T& v) { if (m_n == m_cap) { T tmp(v); grow(m_n + 1); ::new (static_cast<void*>(m_p + m_n++)) T(std::move(tmp)); } else ::new (static_cast<void*>(m_p + m_n++)) T(v); }
	void push_back(T&& v) { if (m_n == m_cap) { T tmp(std::move(v)); grow(m_n + 1); ::new (static_cast<void*>(m_p + m_n++)) T(std::move(tmp)); } else ::new (static_cast<void*>(m_p + m_n++)) T(std::move(v)); }
	template<class... A> T& emplace_back(A&&... a) { T tmp(std::forward<A>(a)...); push_back(std::move(tmp)); return back(); }
	void pop_back() { m_p[--m_n].~T(); }
	iterator erase(const_iterator it)
	{
		size_t i = (size_t)(it - m_p);
		for (size_t j = i; j + 1 < m_n; ++j) m_p[j] = std::move(m_p[j + 1]);
		m_p[--m_n].~T();
		return m_p + i;
	}
	T& operator[](size_t i) { return m_p[i]; }
	const T& operator[](size_t i) const { return m_p[i]; }
	T& back() { return m_p[m_n - 1]; }   const T& back() const { return m_p[m_n - 1]; }
	T& front() { return m_p[0]; }        const T& front() const { return m_p[0]; }
	T* data() { return m_p; }            const T* data() const { return m_p; }
	iterator begin() { return m_p; }     iterator end() { return m_p + m_n; }
	const_iterator begin() const { return m_p; } const_iterator end() const { return m_p + m_n; }
};

// ---- wstring (basic_string<wchar_t> seulement) ----
class wstring
{
	vector<wchar_t> m_v; // toujours termine par 0
	void ensure() { if (m_v.empty()) m_v.push_back(0); }
public:
	static const size_t npos = (size_t)-1;
	typedef wchar_t value_type;
	wstring() { ensure(); }
	wstring(const wchar_t* s) { ensure(); append(s); }
	wstring(const wchar_t* s, size_t n) { ensure(); append(s, n); }
	wstring(size_t n, wchar_t c) { ensure(); for (size_t i = 0; i < n; ++i) push_back(c); }
	wstring(const wstring& o) : m_v(o.m_v) {}
	wstring(wstring&& o) noexcept : m_v(std::move(o.m_v)) { o.ensure(); }
	wstring& operator=(const wstring& o) { m_v = o.m_v; return *this; }
	wstring& operator=(wstring&& o) noexcept { m_v = std::move(o.m_v); o.ensure(); return *this; }
	wstring& operator=(const wchar_t* s) { clear(); return append(s); }
	size_t size() const { return m_v.size() - 1; }
	size_t length() const { return size(); }
	bool empty() const { return size() == 0; }
	void clear() { m_v.clear(); m_v.push_back(0); }
	const wchar_t* c_str() const { return m_v.data(); }
	const wchar_t* data() const { return m_v.data(); }
	wchar_t& operator[](size_t i) { return m_v[i]; }
	const wchar_t& operator[](size_t i) const { return m_v[i]; }
	wchar_t& back() { return m_v[size() - 1]; }
	void push_back(wchar_t c) { m_v.back() = c; m_v.push_back(0); }
	void pop_back() { m_v.pop_back(); m_v.back() = 0; }
	wstring& append(const wchar_t* s, size_t n) { for (size_t i = 0; i < n; ++i) push_back(s[i]); return *this; }
	wstring& append(const wchar_t* s) { return s ? append(s, ::wcslen(s)) : *this; }
	wstring& append(const wstring& o) { return append(o.c_str(), o.size()); }
	wstring& operator+=(const wstring& o) { return append(o); }
	wstring& operator+=(const wchar_t* s) { return append(s); }
	wstring& operator+=(wchar_t c) { push_back(c); return *this; }
	wstring substr(size_t pos, size_t n = npos) const { if (pos > size()) pos = size(); if (n > size() - pos) n = size() - pos; return wstring(c_str() + pos, n); }
	size_t find(wchar_t c, size_t pos = 0) const { for (size_t i = pos; i < size(); ++i) if (m_v[i] == c) return i; return npos; }
	int compare(const wstring& o) const { return ::wcscmp(c_str(), o.c_str()); }
	void resize(size_t n, wchar_t c = 0) { while (size() > n) pop_back(); while (size() < n) push_back(c); }
	void reserve(size_t n) { m_v.reserve(n + 1); }
	wchar_t* begin() { return m_v.data(); } wchar_t* end() { return m_v.data() + size(); }
	const wchar_t* begin() const { return m_v.data(); } const wchar_t* end() const { return m_v.data() + size(); }
};
inline wstring operator+(const wstring& a, const wstring& b) { wstring r(a); r += b; return r; }
inline wstring operator+(const wstring& a, const wchar_t* b) { wstring r(a); r += b; return r; }
inline wstring operator+(const wchar_t* a, const wstring& b) { wstring r(a); r += b; return r; }
inline wstring operator+(const wstring& a, wchar_t b) { wstring r(a); r += b; return r; }
inline bool operator==(const wstring& a, const wstring& b) { return a.compare(b) == 0; }
inline bool operator!=(const wstring& a, const wstring& b) { return a.compare(b) != 0; }
inline bool operator==(const wstring& a, const wchar_t* b) { return ::wcscmp(a.c_str(), b) == 0; }
inline bool operator!=(const wstring& a, const wchar_t* b) { return ::wcscmp(a.c_str(), b) != 0; }
inline bool operator<(const wstring& a, const wstring& b) { return a.compare(b) < 0; }
inline wstring to_wstring(int v) { wchar_t b[16]; ::swprintf_s(b, 16, L"%d", v); return wstring(b); }
inline wstring to_wstring(unsigned v) { wchar_t b[16]; ::swprintf_s(b, 16, L"%u", v); return wstring(b); }

// ---- function ----
template<class> class function;
template<class R, class... A> class function<R(A...)>
{
	struct Base { virtual ~Base() {} virtual R call(A... a) = 0; virtual Base* clone() const = 0; };
	template<class F> struct Impl : Base
	{
		F f; Impl(const F& x) : f(x) {}
		R call(A... a) override { return f(std::forward<A>(a)...); }
		Base* clone() const override { return new (::malloc(sizeof(Impl))) Impl(f); }
	};
	Base* m_p = nullptr;
	void reset() { if (m_p) { m_p->~Base(); ::free(m_p); m_p = nullptr; } }
public:
	function() {}
	function(decltype(nullptr)) {}
	template<class F> function(F f) { m_p = new (::malloc(sizeof(Impl<F>))) Impl<F>(f); }
	function(const function& o) { if (o.m_p) m_p = o.m_p->clone(); }
	function(function&& o) noexcept : m_p(o.m_p) { o.m_p = nullptr; }
	~function() { reset(); }
	function& operator=(const function& o) { if (this != &o) { reset(); if (o.m_p) m_p = o.m_p->clone(); } return *this; }
	function& operator=(function&& o) noexcept { if (this != &o) { reset(); m_p = o.m_p; o.m_p = nullptr; } return *this; }
	explicit operator bool() const { return m_p != nullptr; }
	R operator()(A... a) const { return m_p->call(std::forward<A>(a)...); }
};

template<class It, class T> It find(It b, It e, const T& v) { for (; b != e; ++b) if (*b == v) return b; return e; }
template<class It, class P> It find_if(It b, It e, P p) { for (; b != e; ++b) if (p(*b)) return b; return e; }
template<class It, class P> bool any_of(It b, It e, P p) { return find_if(b, e, p) != e; }
template<class It, class P> bool none_of(It b, It e, P p) { return find_if(b, e, p) == e; }
template<class It, class P> bool all_of(It b, It e, P p) { for (; b != e; ++b) if (!p(*b)) return false; return true; }
template<class T, size_t N> constexpr size_t size(const T (&)[N]) { return N; }

template<class T> struct numeric_limits;
template<> struct numeric_limits<float> { static constexpr float max() { return 3.402823466e+38F; } static constexpr float lowest() { return -3.402823466e+38F; } static constexpr float epsilon() { return 1.192092896e-07F; } static constexpr float infinity() { return __builtin_inff(); } };
template<> struct numeric_limits<int> { static constexpr int max() { return 2147483647; } static constexpr int min() { return -2147483647 - 1; } };
template<> struct numeric_limits<unsigned> { static constexpr unsigned max() { return 0xFFFFFFFFu; } static constexpr unsigned min() { return 0; } };
} // namespace std
