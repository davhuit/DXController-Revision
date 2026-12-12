#!/usr/bin/env python3
# Verifie que chaque fonction importee par DXCRev.dll existe dans les DLL fournies.
# Usage : check-imports.py build/DXCRev.dll <dossier contenant Core.dll, Engine.dll...> [SDL3.dll]
import sys, subprocess, re, os
def exports(f):
    out = subprocess.run(['llvm-objdump', '-p', f], capture_output=True, text=True).stdout
    names = set()
    on = False
    for l in out.splitlines():
        if re.match(r'\s*Ordinal\s+RVA\s+Name', l): on = True; continue
        if on:
            p = l.split()
            if len(p) >= 3 and p[0].isdigit(): names.add(p[2])
    return names
out = subprocess.run(['llvm-objdump', '-p', sys.argv[1]], capture_output=True, text=True).stdout.split('Export Table:')[0]
cur = None; imps = {}
for l in out.splitlines():
    m = re.match(r'\s+DLL Name: (\S+)', l)
    if m: cur = m.group(1); imps[cur] = []; continue
    m = re.match(r'\s+\d+\s+(\S+)$', l)
    if cur and m: imps[cur].append(m.group(1))
ok = True
search = sys.argv[2:]
for dll, names in imps.items():
    path = next((os.path.join(d, dll) for d in search if os.path.isfile(os.path.join(d, dll))), None)
    if not path:
        print(f'{dll}: {len(names)} imports (DLL systeme, non verifiee)'); continue
    ex = exports(path); miss = [n for n in names if n not in ex]
    print(f'{dll}: {len(names)} imports, manquants: {miss}'); ok &= not miss
sys.exit(0 if ok else 1)
