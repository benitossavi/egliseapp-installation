@echo off
rem =====================================================================================
rem  Publier_Linux.bat — prépare egliseapp-linux-x64.tar.gz (mode 2 : serveur Linux)
rem  À placer dans le dossier Setup, à côté de Publier_EgliseApp.bat.
rem
rem  Avant de le lancer : Deploiement, choix 1 (Exporter), comme pour le setup Windows.
rem  Résultat : Setup\Sortie\Linux\egliseapp-linux-x64.tar.gz, à déposer dans une Release
rem  du dépôt egliseapp-installation, avec linux\installer-egliseapp.sh.
rem
rem  Jamais dans l'archive : deploiement.json, appsettings.Production.json,
rem  appsettings.Development.json, clé privée, clé secrète FedaPay.
rem =====================================================================================
setlocal EnableExtensions
chcp 65001 >nul

rem ---------- À ADAPTER si vos dossiers ont d'autres noms ----------
set "SOLUTION=%~dp0.."
set "PROJET_API=%SOLUTION%\EgliseApp.API\EgliseApp.API.csproj"
set "PROJET_BLAZOR=%SOLUTION%\EgliseApp.Blazor\EgliseApp.Blazor.csproj"
set "PROJET_DEPLOIEMENT=%SOLUTION%\Deploiement\Deploiement.csproj"
rem Dossier Base produit par Deploiement, choix 1 (schema.sql + donnees_protegees.json)
set "BASE=%SOLUTION%\Deploiement\Base"
rem -----------------------------------------------------------------

set "SORTIE=%~dp0Sortie\Linux"
set "PAQUET=%SORTIE%\egliseapp"
set "ARCHIVE=%SORTIE%\egliseapp-linux-x64.tar.gz"

where dotnet >nul 2>&1 || (echo dotnet introuvable. & goto erreur)
for %%P in ("%PROJET_API%" "%PROJET_BLAZOR%" "%PROJET_DEPLOIEMENT%") do (
    if not exist %%P (echo Projet introuvable : %%~P & echo Corrigez les chemins en haut de ce fichier. & goto erreur)
)

echo.
echo === 1/4 Nettoyage
if exist "%SORTIE%" rmdir /s /q "%SORTIE%"
mkdir "%PAQUET%" || goto erreur

echo.
echo === 2/4 Publication Linux (autonome : .NET n'a pas besoin d'etre installe sur le serveur)
dotnet publish "%PROJET_API%" -c Release -r linux-x64 --self-contained true -o "%PAQUET%\API" || goto erreur
dotnet publish "%PROJET_BLAZOR%" -c Release -r linux-x64 --self-contained true -o "%PAQUET%\Blazor" || goto erreur
dotnet publish "%PROJET_DEPLOIEMENT%" -c Release -r linux-x64 --self-contained true -o "%PAQUET%\Deploiement" || goto erreur

echo.
echo === 3/4 Controles de securite et structure de la base
for %%D in (API Blazor Deploiement) do (
    del /q "%PAQUET%\%%D\appsettings.Development.json" 2>nul
    del /q "%PAQUET%\%%D\appsettings.Production.json" 2>nul
    del /q "%PAQUET%\%%D\*.pdb" 2>nul
)
del /q "%PAQUET%\Deploiement\deploiement.json" 2>nul

if not exist "%PAQUET%\Deploiement\Base\schema.sql" (
    if exist "%BASE%\schema.sql" (
        xcopy /e /i /y "%BASE%" "%PAQUET%\Deploiement\Base" >nul
    )
)
if not exist "%PAQUET%\Deploiement\Base\schema.sql" goto pas_base
if not exist "%PAQUET%\Deploiement\Base\donnees_protegees.json" goto pas_base

findstr /s /m /c:"sk_live" /c:"sk_sandbox" /c:"PRIVATE KEY" /c:"CLE_PRIVEE" /c:"tskey-" "%PAQUET%\*.json" "%PAQUET%\*.pem" "%PAQUET%\*.txt" >nul 2>&1
if not errorlevel 1 (
    echo.
    echo ARRET : un fichier de l'archive contient une cle secrete ^(sk_..., cle privee ou cle Tailscale^) :
    findstr /s /m /c:"sk_live" /c:"sk_sandbox" /c:"PRIVATE KEY" /c:"CLE_PRIVEE" /c:"tskey-" "%PAQUET%\*.json" "%PAQUET%\*.pem" "%PAQUET%\*.txt"
    goto erreur
)

echo.
echo === 4/4 Archive
tar -czf "%ARCHIVE%" -C "%SORTIE%" egliseapp || goto erreur
rmdir /s /q "%PAQUET%"

echo.
echo Termine : %ARCHIVE%
echo A deposer dans une Release de egliseapp-installation, avec linux\installer-egliseapp.sh.
echo.
pause
exit /b 0

:pas_base
echo.
echo Deploiement\Base\schema.sql ou donnees_protegees.json absent.
echo Lancez Deploiement, choix 1 (Exporter), puis relancez ce fichier.
goto erreur

:erreur
echo.
echo *** ECHEC de la publication Linux ***
pause
exit /b 1
