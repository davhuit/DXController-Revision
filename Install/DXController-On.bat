@echo off
setlocal
rem DXController-Revision. Turns the mod on: changes only the lines of the README in the three ini files.
rem It must be in Deus Ex\Revision\System, next to them.
set "DXC_SYS=%~dp0."
echo DXController-Revision
echo.
if not exist "%DXC_SYS%\RevisionDefault.ini" goto notfound
if not exist "%DXC_SYS%\Revision.ini" goto noini
if not exist "%DXC_SYS%\RevisionUser.ini" goto noini
if not exist "%DXC_SYS%\DXController.u" goto nofiles
if not exist "%DXC_SYS%\DXCRev.dll" goto nofiles
if not exist "%DXC_SYS%\SDL3.dll" goto nofiles
tasklist /fi "imagename eq Revision.exe" 2>nul | find /i "Revision.exe" >nul && goto running
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $e=[Text.Encoding]::GetEncoding(28591); $ok=$true; foreach($f in 'Revision.ini','RevisionDefault.ini','RevisionUser.ini'){ $p=Join-Path $env:DXC_SYS $f; $b=$p+'.before-DXController'; if(-not (Test-Path -LiteralPath $b)){Copy-Item -LiteralPath $p -Destination $b}; $t=[IO.File]::ReadAllText($p,$e); if($f -eq 'RevisionUser.ini'){ $t=$t.Replace('Class=Revision.RevJCDentonMale','Class=DXController.DXCPlayer'); $want=@('Class=DXController.DXCPlayer') } else { $t=$t.Replace('Input=Extension.InputExt','Input=DXCRev.PadInput').Replace('Console=Revision.RevConsole','Console=DXController.ControllerConsole').Replace('Root=Revision.RevRootWindow','Root=DXController.ControllerRootWindow'); $want=@('Input=DXCRev.PadInput','Console=DXController.ControllerConsole','Root=DXController.ControllerRootWindow') }; [IO.File]::WriteAllText($p,$t,$e); foreach($w in $want){ if(-not $t.Contains($w)){ Write-Host ('NOT FOUND in '+$f+': '+$w); $ok=$false } } }; if(-not $ok){ exit 2 }"
if errorlevel 2 goto partly
if errorlevel 1 goto failed
echo DONE: the mod is on.
echo The first time, a copy of each ini file was kept (.before-DXController).
echo.
echo In Steam, also turn off Steam Input for Deus Ex: Properties, Controller.
echo Start a NEW GAME: saves made without the mod are not supported.
echo.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('TERMIN\u00C9 : le mod est activ\u00E9.\nLa premi\u00E8re fois, une copie de chaque fichier ini a \u00E9t\u00E9 gard\u00E9e (.before-DXController).\n\nDans Steam, d\u00E9sactivez aussi Steam Input pour Deus Ex : Propri\u00E9t\u00E9s, Manette.\nCommencez une NOUVELLE PARTIE : les sauvegardes faites sans le mod ne sont pas prises en charge.'))"
goto end
:notfound
echo ERROR: Revision not found. Put this file in Deus Ex\Revision\System.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : Revision introuvable. Mettez ce fichier dans Deus Ex\\Revision\\System.'))"
goto end
:noini
echo ERROR: start Revision once, up to the main menu, close it, and try again.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : lancez Revision une fois, jusqu\u0027au menu principal, fermez-le et r\u00E9essayez.'))"
goto end
:nofiles
echo ERROR: DXController.u, DXCRev.dll or SDL3.dll is missing in Revision\System.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : il manque DXController.u, DXCRev.dll ou SDL3.dll dans Revision\\System.'))"
goto end
:running
echo ERROR: the game is still open. Close it and try again.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : le jeu est encore ouvert. Fermez-le et r\u00E9essayez.'))"
goto end
:partly
echo WARNING: some lines were not found, see above. Change them by hand (README).
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ATTENTION : certaines lignes n\u0027ont pas \u00E9t\u00E9 trouv\u00E9es, voir plus haut. Changez-les \u00E0 la main (README).'))"
goto end
:failed
echo ERROR: the ini files could not be changed. Change them by hand (README).
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : les fichiers ini n\u0027ont pas pu \u00EAtre modifi\u00E9s. Changez-les \u00E0 la main (README).'))"
:end
echo.
pause
