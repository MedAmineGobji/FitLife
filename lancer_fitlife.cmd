@echo off
rem Demarre l'emulateur Pixel_8, attend Android, puis lance FitLife.
rem Le detail est note dans build\diagnostic.
setlocal enabledelayedexpansion
cd /d "%~dp0"
set "AVD=Pixel_8"
set "SDK=%LOCALAPPDATA%\Android\Sdk"
if defined ANDROID_HOME if exist "%ANDROID_HOME%\emulator\emulator.exe" set "SDK=%ANDROID_HOME%"
set "ADB=%SDK%\platform-tools\adb.exe"
set "EMU=%SDK%\emulator\emulator.exe"
set "DIAG=%~dp0build\diagnostic"
if not exist "%DIAG%" mkdir "%DIAG%"
set "INFO=%DIAG%\infos.txt"

echo Date: %DATE% %TIME%> "%INFO%"
echo SDK: %SDK%>> "%INFO%"
if not exist "%EMU%" (
  echo [ARRET] Emulateur introuvable dans %SDK%
  echo ERREUR: emulator.exe introuvable>> "%INFO%"
  goto fin
)
if not exist "%ADB%" (
  echo [ARRET] adb introuvable dans %SDK%
  echo ERREUR: adb.exe introuvable>> "%INFO%"
  goto fin
)

echo Verification du PC...
"%EMU%" -accel-check>> "%INFO%" 2>&1
"%EMU%" -list-avds>> "%INFO%" 2>&1
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; 'RAM libre Mo: '+[int]($o.FreePhysicalMemory/1024)+' / '+[int]($o.TotalVisibleMemorySize/1024); 'Disque C libre Go: '+[int]((Get-PSDrive C).Free/1GB)">> "%INFO%" 2>&1
"%ADB%" start-server>> "%INFO%" 2>&1
"%ADB%" devices>> "%INFO%" 2>&1

"%ADB%" devices | findstr /r /c:"emulator-.*device" >nul
if not errorlevel 1 goto attente
echo Demarrage de l'emulateur %AVD%...
start "Emulateur" /min cmd /c ""%EMU%" -avd %AVD% -no-snapshot-load > "%DIAG%\emulateur.txt" 2>&1"

:attente
echo Attente d'Android (5 minutes au maximum)...
set /a ESSAI=0
:boucle
set "PRET="
for /f "delims=" %%B in ('""%ADB%" -e shell getprop sys.boot_completed 2>nul"') do set "PRET=%%B"
if "!PRET:~0,1!"=="1" goto lancer
set /a ESSAI+=1
if !ESSAI! geq 60 (
  echo [ARRET] L'emulateur n'a pas demarre.
  echo ERREUR: emulateur non demarre>> "%INFO%"
  "%ADB%" devices>> "%INFO%" 2>&1
  goto fin
)
ping -n 6 127.0.0.1 >nul
goto boucle

:lancer
set "APPAREIL="
for /f "tokens=1" %%D in ('""%ADB%" devices | findstr /b emulator-"') do if not defined APPAREIL set "APPAREIL=%%D"
echo APPAREIL: !APPAREIL!>> "%INFO%"
echo Android est pret. Lancement de FitLife sur !APPAREIL! (plusieurs minutes la premiere fois)...
set "COACH="
if exist app_check.json set "COACH=--dart-define-from-file=app_check.json"
call flutter run -d !APPAREIL! !COACH!
echo FLUTTER_CODE: !ERRORLEVEL!>> "%INFO%"

:fin
echo.
echo Termine. Le journal est dans build\diagnostic
pause
