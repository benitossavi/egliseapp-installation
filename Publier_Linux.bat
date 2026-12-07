@echo off
rem =====================================================================================
rem  Publier_Linux.bat - prepare egliseapp-linux-x64.tar.gz (hebergement sur VPS Linux)
rem
rem  Equivalent Linux de Publier_EgliseApp.bat : a placer A COTE de lui (dossier de la
rem  solution). Il reprend les memes dossiers et la meme version (lue dans EgliseApp.iss).
rem
rem  AVANT de le lancer :
rem    1. Deploiement, choix 1 (Exporter)
rem    2. Publier_EgliseApp.bat complet   (prepare C:\EgliseApp\Publication)
rem  Il reprend dans C:\EgliseApp\Publication les fichiers que le setup Windows utilise :
rem    API\appsettings.Production.json, Blazor\appsettings.Production.json,
rem    Deploiement\Base et Deploiement\Scripts.
rem
rem  Resultat : Setup\Sortie\Linux\egliseapp-linux-x64.tar.gz (+ installer-egliseapp.sh)
rem  a joindre a une Release du depot egliseapp-installation.
rem
rem  Jamais dans l'archive (comme dans EgliseApp.iss) : deploiement.json, *.pem,
rem  licences_emises.csv, appsettings.Development.json, Journal, Sauvegardes.
rem =====================================================================================
setlocal EnableExtensions

rem ---------- Memes chemins que Publier_EgliseApp.bat ----------
set "SOURCE=C:\Users\Benoit TOSSAVI\Documents\EgliseApp"
set "PUBLICATION=C:\EgliseApp\Publication"
set "SETUP=%SOURCE%\Setup"
rem -------------------------------------------------------------

set "SORTIE=%SETUP%\Sortie\Linux"
set "PAQUET=%SORTIE%\egliseapp"
set "ARCHIVE=%SORTIE%\egliseapp-linux-x64.tar.gz"

rem ---------- Controles ----------
where dotnet >nul 2>&1 || (echo dotnet introuvable. & goto erreur)
where tar >nul 2>&1 || (echo tar introuvable ^(Windows 10 version 1803 ou plus recent requis^). & goto erreur)
rem Projets cherches automatiquement dans SOURCE (le nom du dossier peut varier)
set "PROJET_API="
set "PROJET_BLAZOR="
set "PROJET_DEPLOIEMENT="
for /f "delims=" %%F in ('dir /s /b "%SOURCE%\*.API.csproj" 2^>nul ^| findstr /v /i "\\bin\\ \\obj\\"') do if not defined PROJET_API set "PROJET_API=%%F"
for /f "delims=" %%F in ('dir /s /b "%SOURCE%\*.Blazor.csproj" 2^>nul ^| findstr /v /i "\\bin\\ \\obj\\"') do if not defined PROJET_BLAZOR set "PROJET_BLAZOR=%%F"
for /f "delims=" %%F in ('dir /s /b "%SOURCE%\*Deploiement*.csproj" 2^>nul ^| findstr /v /i "\\bin\\ \\obj\\"') do if not defined PROJET_DEPLOIEMENT set "PROJET_DEPLOIEMENT=%%F"
rem Sinon : n'importe quel projet du dossier Deploiement (quel que soit son nom)
if not defined PROJET_DEPLOIEMENT for /f "delims=" %%F in ('dir /s /b "%SOURCE%\Deploiement\*.csproj" 2^>nul ^| findstr /v /i "\\bin\\ \\obj\\"') do if not defined PROJET_DEPLOIEMENT set "PROJET_DEPLOIEMENT=%%F"
if not defined PROJET_API (echo Projet de l'API introuvable sous %SOURCE% & goto erreur)
if not defined PROJET_BLAZOR (echo Projet Blazor introuvable sous %SOURCE% & goto erreur)
if not defined PROJET_DEPLOIEMENT (echo Projet Deploiement introuvable sous %SOURCE% & echo Indiquez-le a la main : set "PROJET_DEPLOIEMENT=C:\...\Deploiement.csproj" & goto erreur)
echo Projets utilises :
echo   API         : %PROJET_API%
echo   Blazor      : %PROJET_BLAZOR%
echo   Deploiement : %PROJET_DEPLOIEMENT%
if not exist "%SETUP%\EgliseApp.iss" (echo EgliseApp.iss introuvable dans %SETUP% & goto erreur)

set "VERSION="
for /f "tokens=3" %%V in ('findstr /b /c:"#define VersionAppli" "%SETUP%\EgliseApp.iss"') do set "VERSION=%%~V"
if not defined VERSION (echo VersionAppli introuvable dans EgliseApp.iss & goto erreur)

for %%F in ("API\appsettings.Production.json" "Blazor\appsettings.Production.json" "Deploiement\Base\schema.sql" "Deploiement\Base\donnees_protegees.json") do (
    if not exist "%PUBLICATION%\%%~F" goto pas_publication
)
if not exist "%PUBLICATION%\Deploiement\Scripts\" goto pas_publication

echo.
echo ================================================================
echo   Archive Linux d'EgliseApp - version %VERSION%
echo   (meme version que le setup Windows : EgliseApp.iss)
echo ================================================================
echo Appuyez sur une touche pour continuer, ou fermez la fenetre.
pause >nul

echo.
echo === 1/5 Nettoyage
if exist "%SORTIE%" rmdir /s /q "%SORTIE%"
mkdir "%PAQUET%" || goto erreur

echo.
echo === 2/5 Publication Linux autonome (.NET inclus : rien a installer sur le serveur)
dotnet publish "%PROJET_API%" -c Release -r linux-x64 --self-contained true -o "%PAQUET%\API" || goto erreur
dotnet publish "%PROJET_BLAZOR%" -c Release -r linux-x64 --self-contained true -o "%PAQUET%\Blazor" || goto erreur
dotnet publish "%PROJET_DEPLOIEMENT%" -c Release -r linux-x64 --self-contained true -o "%PAQUET%\Deploiement" || goto erreur

echo.
echo === 3/5 Configuration, base et scripts (repris de %PUBLICATION%)
for %%D in (API Blazor Deploiement) do (
    del /q "%PAQUET%\%%D\appsettings.Development.json" 2>nul
    del /q "%PAQUET%\%%D\appsettings.Production.json" 2>nul
    del /q "%PAQUET%\%%D\*.pdb" 2>nul
    del /q "%PAQUET%\%%D\app_offline.htm" 2>nul
)
copy /y "%PUBLICATION%\API\appsettings.Production.json" "%PAQUET%\API\" >nul || goto erreur
copy /y "%PUBLICATION%\Blazor\appsettings.Production.json" "%PAQUET%\Blazor\" >nul || goto erreur

for %%X in (deploiement.json licences_emises.csv) do del /q "%PAQUET%\Deploiement\%%X" 2>nul
del /s /q "%PAQUET%\*.pem" 2>nul
for %%R in (Base Scripts Journal Sauvegardes) do if exist "%PAQUET%\Deploiement\%%R" rmdir /s /q "%PAQUET%\Deploiement\%%R"
xcopy /e /i /y /q "%PUBLICATION%\Deploiement\Base" "%PAQUET%\Deploiement\Base" >nul || goto erreur
xcopy /e /i /y /q "%PUBLICATION%\Deploiement\Scripts" "%PAQUET%\Deploiement\Scripts" >nul || goto erreur

> "%PAQUET%\version.txt" echo %VERSION%

echo.
echo === 4/5 Controle de securite
findstr /s /m /c:"sk_live" /c:"sk_sandbox" /c:"PRIVATE KEY" /c:"CLE_PRIVEE" /c:"tskey-" "%PAQUET%\*.json" "%PAQUET%\*.txt" "%PAQUET%\*.csv" >nul 2>&1
if not errorlevel 1 (
    echo ARRET : un fichier de l'archive contient une cle secrete ^(sk_..., cle privee ou cle Tailscale^) :
    findstr /s /m /c:"sk_live" /c:"sk_sandbox" /c:"PRIVATE KEY" /c:"CLE_PRIVEE" /c:"tskey-" "%PAQUET%\*.json" "%PAQUET%\*.txt" "%PAQUET%\*.csv"
    goto erreur
)
echo Aucune cle secrete trouvee.

echo.
echo === 5/5 Archive
tar -czf "%ARCHIVE%" -C "%SORTIE%" egliseapp || goto erreur
rmdir /s /q "%PAQUET%"
if exist "%SETUP%\installer-egliseapp.sh" copy /y "%SETUP%\installer-egliseapp.sh" "%SORTIE%\" >nul

echo.
echo ================================================================
echo   Termine : version %VERSION%
echo   %ARCHIVE%
echo ================================================================
echo A joindre a la Release v%VERSION% du depot egliseapp-installation,
echo avec installer-egliseapp.sh et Setup_EgliseApp_%VERSION%.exe.
start "" "%SORTIE%"
pause
exit /b 0

:pas_publication
echo.
echo Fichiers absents de %PUBLICATION% (appsettings.Production.json, Base ou Scripts).
echo Lancez d'abord : Deploiement, choix 1 (Exporter), puis Publier_EgliseApp.bat complet.
goto erreur

:erreur
echo.
echo ***** ECHEC de la publication Linux *****
pause
exit /b 1
