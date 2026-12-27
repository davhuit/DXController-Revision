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
echo.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('TERMIN\u00C9 : le mod est d\u00E9sactiv\u00E9. Vous pouvez maintenant supprimer ses fichiers :\nDXController.u, DXCRev.dll et SDL3.dll.\nLes sauvegardes faites avec le mod en ont besoin pour se charger.'))"
goto end
:notfound
echo ERROR: Revision not found. Put this file in Deus Ex\Revision\System.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : Revision introuvable. Mettez ce fichier dans Deus Ex\\Revision\\System.'))"
goto end
:noini
echo ERROR: start Revision once, up to the main menu, close it, and try again.
powershell -NoProfile -Command "Write-Host ([regex]::Unescape('ERREUR : lancez Revision une fois, jusqu\u0027au menu principal, fermez-le et r\u00E9essayez.'))"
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
