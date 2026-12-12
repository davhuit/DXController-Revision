@echo off
rem Compile DXController.u (script part of DXController-Revision) with UCC.
rem Run from Revision\System. Sources: ..\DXController\Classes\*.uc
cd /d "%~dp0"
if exist ..\..\System\DXController.u (
  echo ATTENTION : ..\..\System\DXController.u existe ^(mod du Deus Ex classique^) : UCC le prendrait a la place.
  pause
  exit /b 1
)
if exist DXController.u del DXController.u
UCC.exe make INI=DXCRevBuild.ini USERINI=RevisionUser.ini
echo.
if exist DXController.u (echo OK : DXController.u compile.) else (echo ECHEC : voir UCC.log)
pause
