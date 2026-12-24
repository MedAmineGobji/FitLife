@echo off
rem Relie FitLife au projet Firebase fitlife-ba44d. A lancer par double-clic.
setlocal
cd /d "%~dp0"
set "PROJET=fitlife-ba44d"

for %%C in (node npm flutter dart) do (
  where %%C >nul 2>nul
  if errorlevel 1 (
    echo [ERREUR] "%%C" est introuvable. Installez-le ou ajoutez-le au Path.
    goto echec
  )
)

echo.
echo === 1/5 Packages Flutter ===
call flutter pub get
if errorlevel 1 (
  echo Il faut Flutter 3.47 ou plus recent : lancez "flutter upgrade", puis ce script.
  goto echec
)

echo.
echo === 2/5 Outils Firebase ===
where firebase >nul 2>nul
if errorlevel 1 call npm install -g firebase-tools
if errorlevel 1 goto echec
call dart pub global activate flutterfire_cli
if errorlevel 1 goto echec

echo.
echo === 3/5 Connexion Google : utilisez le compte du projet FitLife ===
call firebase login
if errorlevel 1 goto echec

echo.
echo === 4/5 Configuration de l'application ===
call dart pub global run flutterfire_cli:flutterfire configure --project=%PROJET% --platforms=android,ios --android-package-name=com.fitlife.fitlife --ios-bundle-id=com.fitlife.fitlife --yes
if errorlevel 1 goto echec

echo.
echo === 5/5 Regles et index Firestore ===
call firebase deploy --only firestore --project %PROJET%
if errorlevel 1 goto echec

echo.
echo [OK] Firebase est configure. Lancez maintenant : flutter run
pause
exit /b 0

:echec
echo.
echo [ARRET] Copiez les messages ci-dessus pour chercher la cause.
pause
exit /b 1
