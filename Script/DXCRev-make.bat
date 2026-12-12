@echo off
rem Compile DXController.u (script part of DXController-Revision) with UCC.
rem Run from Revision\System. Sources: ..\DXController\Classes\*.uc
rem Needs UCC.exe, Editor.dll and Editor.int in Revision\System (not shipped with Revision).
cd /d "%~dp0"
if not exist UCC.exe (
  echo ECHEC : UCC.exe absent de Revision\System ^(copier UCC.exe, Editor.dll, Editor.int^).
  pause
  exit /b 1
)
if exist ..\..\System\DXController.u (
  echo ATTENTION : ..\..\System\DXController.u existe ^(mod du Deus Ex classique^) : UCC le prendrait a la place.
  pause
  exit /b 1
)
rem DXCRevBuild.ini = Revision.ini + EditPackages=DXController (after the last
rem EditPackages line), with Revision's own console. Created once if missing.
if not exist DXCRevBuild.ini (
  powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$t = @(Get-Content 'Revision.ini'); $last = -1;" ^
    "for ($i = 0; $i -lt $t.Count; $i++) { if ($t[$i] -match '^EditPackages=') { $last = $i } };" ^
    "if ($last -lt 0) { exit 1 };" ^
    "$out = @(); for ($i = 0; $i -lt $t.Count; $i++) {" ^
    "  if ($t[$i] -match '^Console=') { $out += 'Console=Revision.RevConsole' } else { $out += $t[$i] };" ^
    "  if ($i -eq $last -and $t[$i] -ne 'EditPackages=DXController') { $out += 'EditPackages=DXController' } };" ^
    "Set-Content -Path 'DXCRevBuild.ini' -Value $out -Encoding ASCII"
  if not exist DXCRevBuild.ini (
    echo ECHEC : impossible de creer DXCRevBuild.ini a partir de Revision.ini.
    pause
    exit /b 1
  )
  echo DXCRevBuild.ini cree a partir de Revision.ini.
)
if exist DXController.u del DXController.u
UCC.exe make INI=DXCRevBuild.ini USERINI=RevisionUser.ini
echo.
if exist DXController.u (echo OK : DXController.u compile.) else (echo ECHEC : voir UCC.log)
pause
