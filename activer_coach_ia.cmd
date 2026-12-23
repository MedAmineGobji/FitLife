@echo off
rem Cree le jeton App Check de developpement de ce PC pour le coach IA.
rem Le jeton reste dans app_check.json : ne pas le partager.
setlocal
cd /d "%~dp0"
if not exist app_check.json (
  powershell -NoProfile -Command "$t=[guid]::NewGuid().ToString(); [IO.File]::WriteAllText((Join-Path (Get-Location) 'app_check.json'), (@{APP_CHECK_TOKEN=$t} | ConvertTo-Json))"
)
if not exist app_check.json (
  echo Le jeton n'a pas pu etre cree.
  goto fin
)
powershell -NoProfile -Command "(Get-Content -Raw app_check.json | ConvertFrom-Json).APP_CHECK_TOKEN | Set-Clipboard"
echo Le jeton est copie. Collez-le dans la page qui s'ouvre :
echo   FitLife Android, menu a trois points, "Manage debug tokens", "Add debug token".
echo.
echo Lancez ensuite, dans le terminal d'Android Studio :
echo   flutter run --release --dart-define-from-file=app_check.json
start "" "https://console.firebase.google.com/project/fitlife-ba44d/appcheck/apps"

:fin
echo.
pause
