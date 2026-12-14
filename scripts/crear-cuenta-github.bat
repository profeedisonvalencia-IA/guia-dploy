@echo off
REM ============================================================================
REM ARCHIVO: scripts\crear-cuenta-github.bat
REM SISTEMA: Windows (Simbolo del Sistema / CMD o doble clic)
REM PROPOSITO: Asistente guiado para novatos que te ayuda a:
REM            1) Abrir el registro oficial GRATIS de GitHub en tu navegador
REM            2) Verificar si Git esta instalado y configurar tu nombre y correo
REM            3) Preparar tu autenticacion y abrir la creacion de tu primer
REM               repositorio publico y vacio para GitHub Pages.
REM
REM NOTA: Por seguridad, GitHub exige completar el registro y la verificacion
REM       humana directamente en su sitio web oficial. Este asistente te guia
REM       paso a paso y configura tu computadora automaticamente.
REM ============================================================================

setlocal EnableDelayedExpansion
chcp 65001 >nul

REM Nos ubicamos en la carpeta raiz del proyecto
cd /d "%~dp0.."

cls
echo ============================================================================
echo   ASISTENTE PARA CREAR TU CUENTA GRATIS EN GITHUB (Windows .bat)
echo ============================================================================
echo.
echo   Este asistente te guiara en 4 pasos rapidos para:
echo     [1] Crear tu cuenta GRATIS en GitHub (en tu navegador oficial)
echo     [2] Configurar Git en tu computadora con tu nueva cuenta
echo     [3] Preparar el inicio de sesion de GitHub
echo     [4] Crear tu primer repositorio publico para GitHub Pages
echo.
echo   Costo total: $0 (no requiere tarjeta de credito).
echo ============================================================================
echo.
pause

REM ============================================================================
REM PASO 1: ABRIR REGISTRO OFICIAL DE GITHUB
REM ============================================================================
echo.
echo ============================================================================
echo   [PASO 1/4] CREAR TU CUENTA GRATIS EN GITHUB
echo ============================================================================
echo.
echo   Consejos antes de registrarte:
echo     - Usa un correo real al que tengas acceso ahora (te enviaran un codigo).
echo     - Elige un nombre de usuario corto, sin espacios ni tildes (ej. ana-dev).
echo       Ese usuario aparecera en tu URL publica:
echo       https://tu-usuario.github.io/mi-guia-deploy/
echo     - Cuando pregunte por plan, elige siempre el plan FREE ($0).
echo.
set "ABRIR_REG=S"
set /p "ABRIR_REG=Abrir https://github.com/signup en tu navegador ahora? (S/n): "
if /i "!ABRIR_REG!"=="S" (
    echo Abriendo https://github.com/signup ...
    start "" "https://github.com/signup"
) else (
    echo Puedes abrir manualmente: https://github.com/signup
)

echo.
echo   Completa el registro y verifica tu correo en el navegador.
echo   Cuando ya tengas tu cuenta creada, vuelve a esta ventana.
pause

REM ============================================================================
REM PASO 2: VERIFICAR GIT Y CONFIGURAR TU IDENTIDAD
REM ============================================================================
echo.
echo ============================================================================
echo   [PASO 2/4] VERIFICAR Y CONFIGURAR GIT EN TU COMPUTADORA
echo ============================================================================
echo.

set "GH_USER="
set /p "GH_USER=Escribe el nombre de usuario de GitHub que elegiste (ej. ana-dev): "

where git >nul 2>nul
if not %ERRORLEVEL%==0 (
    echo.
    echo [AVISO] Git aun no esta instalado en tu Windows.
    echo Git es necesario para subir tu pagina desde esta computadora a GitHub.
    echo.
    set "ABRIR_GIT=S"
    set /p "ABRIR_GIT=Abrir https://git-scm.com/downloads para descargar Git gratis? (S/n): "
    if /i "!ABRIR_GIT!"=="S" (
        start "" "https://git-scm.com/downloads"
    )
    echo.
    echo Despues de instalar Git (dejando todo en "Siguiente"), cierra esta
    echo ventana y vuelve a ejecutar scripts\crear-cuenta-github.bat.
    pause
    goto PASO3
)

echo Git detectado correctamente:
git --version
echo.

set "CUR_NAME="
set "CUR_EMAIL="
for /f "delims=" %%i in ('git config --global user.name 2^>nul') do set "CUR_NAME=%%i"
for /f "delims=" %%i in ('git config --global user.email 2^>nul') do set "CUR_EMAIL=%%i"

if not "!CUR_NAME!"=="" echo   Nombre actual en Git: !CUR_NAME!
if not "!CUR_EMAIL!"=="" echo   Correo actual en Git: !CUR_EMAIL!
echo.

set "NEW_NAME="
set /p "NEW_NAME=Tu nombre completo para Git (Enter para conservar el actual): "
if not "!NEW_NAME!"=="" (
    git config --global user.name "!NEW_NAME!"
    set "CUR_NAME=!NEW_NAME!"
)

set "NEW_EMAIL="
set /p "NEW_EMAIL=Correo de tu cuenta de GitHub (Enter para conservar el actual): "
if not "!NEW_EMAIL!"=="" (
    git config --global user.email "!NEW_EMAIL!"
    set "CUR_EMAIL=!NEW_EMAIL!"
)

echo.
echo Configuracion global de Git guardada:
echo   user.name  = !CUR_NAME!
echo   user.email = !CUR_EMAIL!

REM ============================================================================
REM PASO 3: PREPARAR AUTENTICACION DE GITHUB
REM ============================================================================
:PASO3
echo.
echo ============================================================================
echo   [PASO 3/4] AUTENTICACION CON GITHUB
echo ============================================================================
echo.
echo   Nota importante: GitHub NO acepta tu contrasena normal en la terminal.
echo   En Windows, al subir tu proyecto por primera vez se abrira una ventana
echo   automatica ("Sign in with your browser") para iniciar sesion facilmente.
echo.

where gh >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Se detecto GitHub CLI ^(gh^) en tu equipo.
    set "RUN_GH=S"
    set /p "RUN_GH=Quieres iniciar sesion ahora con 'gh auth login'? (S/n): "
    if /i "!RUN_GH!"=="S" (
        gh auth login
    )
) else (
    echo Si alguna vez la terminal te pide un Personal Access Token ^(ghp_...^):
    echo   https://github.com/settings/tokens/new
    set "ABRIR_TOK=N"
    set /p "ABRIR_TOK=Quieres abrir la pagina de tokens ahora? (s/N): "
    if /i "!ABRIR_TOK!"=="S" (
        start "" "https://github.com/settings/tokens/new"
    )
)

REM ============================================================================
REM PASO 4: CREAR PRIMER REPOSITORIO PUBLICO Y VACIO
REM ============================================================================
echo.
echo ============================================================================
echo   [PASO 4/4] CREAR TU REPOSITORIO PUBLICO Y VACIO PARA GITHUB PAGES
echo ============================================================================
echo.
echo   En GitHub, crea un repositorio con estas 3 reglas:
echo     1. Nombre corto sin espacios (ej. mi-guia-deploy)
echo     2. Visibilidad: PUBLIC (obligatorio en cuentas gratuitas de Pages)
echo     3. NO marques "Add a README" (dejalo vacio)
echo.
set "ABRIR_NEW=S"
set /p "ABRIR_NEW=Abrir https://github.com/new en tu navegador ahora? (S/n): "
if /i "!ABRIR_NEW!"=="S" (
    start "" "https://github.com/new"
)

echo.
echo ============================================================================
echo   TODO LISTO PARA PUBLICAR GRATIS EN GITHUB PAGES!
echo ============================================================================
echo.
if not "!GH_USER!"=="" (
    echo   Ejemplo de tu futura URL publica:
    echo     https://!GH_USER!.github.io/mi-guia-deploy/
    echo.
)
echo   Siguiente paso:
echo     Ejecuta scripts\deploy.bat y elige la opcion [2]:
echo     "Publicar GRATIS en GitHub Pages y obtener mi URL publica"
echo ============================================================================
echo.

if exist "scripts\deploy.bat" (
    set "LANZAR_DEPLOY=N"
    set /p "LANZAR_DEPLOY=Ya creaste el repositorio vacio y quieres ejecutar deploy.bat ahora? (s/N): "
    if /i "!LANZAR_DEPLOY!"=="S" (
        call "scripts\deploy.bat"
        goto FIN
    )
)

pause

:FIN
endlocal
exit /b 0
