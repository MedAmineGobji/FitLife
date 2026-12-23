@echo off
rem Enregistre ce PC (empreinte SHA-1 de debogage) pour la connexion Google,
rem puis met a jour google-services.json. A lancer une fois par ordinateur.
setlocal
cd /d "%~dp0"
set "PROJET=fitlife-ba44d"
set "APPLI=1:535883277512:android:f726efebfa563da354f1fd"
set "CLE=%USERPROFILE%\.android\debug.keystore"
set "CERT=%TEMP%\fitlife_debug_cert.der"

set "KEYTOOL=%ProgramFiles%\Android\Android Studio\jbr\bin\keytool.exe"
if not exist "%KEYTOOL%" if defined JAVA_HOME set "KEYTOOL=%JAVA_HOME%\bin\keytool.exe"
if not exist "%KEYTOOL%" (
  echo keytool est introuvable. Installez Android Studio ou definissez JAVA_HOME.
  goto echec
)
if not exist "%CLE%" (
  echo Cle de debogage absente : lancez d'abord "flutter run" une fois.
  goto echec
)

echo === 1/3 Lecture de l'empreinte SHA-1 ===
rem "android" est le mot de passe public, identique sur tous les PC, de la cle
rem de debogage creee par Android.
"%KEYTOOL%" -exportcert -alias androiddebugkey -keystore "%CLE%" -storepass android -file "%CERT%"
if errorlevel 1 goto echec
set "SHA="
for /f "usebackq delims=" %%H in (`powershell -NoProfile -Command "(Get-FileHash -Algorithm SHA1 -LiteralPath $env:CERT).Hash.ToLower()"`) do set "SHA=%%H"
del "%CERT%" >nul 2>nul
if not defined SHA goto echec
echo SHA-1 : %SHA%

echo.
echo === 2/3 Enregistrement dans Firebase ===
call firebase apps:android:sha:list %APPLI% --project %PROJET% | findstr /i "%SHA%" >nul
if not errorlevel 1 (
  echo Ce PC est deja enregistre.
) else (
  call firebase apps:android:sha:create %APPLI% %SHA% --project %PROJET%
  if errorlevel 1 goto echec
)

echo.
echo === 3/3 Mise a jour de la configuration ===
call dart pub global run flutterfire_cli:flutterfire configure --project=%PROJET% --platforms=android,ios --android-package-name=com.fitlife.fitlife --ios-bundle-id=com.fitlife.fitlife --yes
if errorlevel 1 goto echec
findstr /r /c:"\"client_type\": *3" android\app\google-services.json >nul
if errorlevel 1 (
  echo La configuration Google est incomplete. Attendez 5 minutes, puis relancez.
  goto echec
)

echo.
echo [OK] Connexion Google prete. Relancez l'application : flutter run
pause
exit /b 0

:echec
echo.
echo [ARRET] Copiez les messages ci-dessus pour chercher la cause.
pause
exit /b 1
