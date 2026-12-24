@echo off
setlocal
rem DXController-Revision. Turns the mod off: changes only the lines of the README in the three ini files.
rem It must be in Deus Ex\Revision\System, next to them.
set "DXC_SYS=%~dp0."
echo DXController-Revision
echo.
if not exist "%DXC_SYS%\RevisionDefault.ini" goto notfound
if not exist "%DXC_SYS%\Revision.ini" goto noini
if not exist "%DXC_SYS%\RevisionUser.ini" goto noini
tasklist /fi "imagename eq Revision.exe" 2>nul | find /i "Revision.exe" >nul && goto running
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $e=[Text.Encoding]::GetEncoding(28591); $ok=$true; foreach($f in 'Revision.ini','RevisionDefault.ini','RevisionUser.ini'){ $p=Join-Path $env:DXC_SYS $f; $t=[IO.File]::ReadAllText($p,$e); if($f -eq 'RevisionUser.ini'){ $t=$t.Replace('Class=DXController.DXCPlayer','Class=Revision.RevJCDentonMale'); $want=@('Class=Revision.RevJCDentonMale') } else { $t=$t.Replace('Input=DXCRev.PadInput','Input=Extension.InputExt').Replace('Console=DXController.ControllerConsole','Console=Revision.RevConsole').Replace('Root=DXController.ControllerRootWindow','Root=Revision.RevRootWindow'); $want=@('Input=Extension.InputExt','Console=Revision.RevConsole','Root=Revision.RevRootWindow') }; [IO.File]::WriteAllText($p,$t,$e); foreach($w in $want){ if(-not $t.Contains($w)){ Write-Host ('NOT FOUND in '+$f+': '+$w); $ok=$false } } }; if(-not $ok){ exit 2 }"
if errorlevel 2 goto partly
if errorlevel 1 goto failed
echo DONE: the mod is off. Its files can now be deleted:
echo DXController.u, DXCRev.dll and SDL3.dll.
echo Saves made with the mod need it to load.
goto end
:notfound
echo ERROR: Revision not found. Put this file in Deus Ex\Revision\System.
goto end
:noini
echo ERROR: start Revision once, up to the main menu, close it, and try again.
goto end
:running
echo ERROR: the game is still open. Close it and try again.
goto end
:partly
echo WARNING: some lines were not found, see above. Change them by hand (README).
goto end
:failed
echo ERROR: the ini files could not be changed. Change them by hand (README).
:end
echo.
pause
