@echo off
REM ============================================================================
REM ARCHIVO: scripts\deploy.bat
REM SISTEMA: Windows (Simbolo del Sistema / CMD o doble clic)
REM PROPOSITO: Script paso a paso para novatos que permite:
REM            1) Ver la pagina web en tu propia computadora (vista previa local)
REM            2) Publicar tu proyecto GRATIS en GitHub Pages y obtener tu URL
REM               publica lista para ver y compartir.
REM
REM NOTA PARA NOVATOS SOBRE ARCHIVOS .BAT:
REM - "@echo off" oculta los comandos internos para que solo veas mensajes limpios.
REM - "REM" indica un comentario: Windows ignora estas lineas; son solo para ti.
REM - "setlocal" hace que las variables creadas aqui no afecten tu sistema.
REM ============================================================================

setlocal EnableDelayedExpansion

REM Cambiamos la consola a UTF-8 (codigo 65001) para mostrar tildes y simbolos bien
chcp 65001 >nul

REM Nos movemos automaticamente a la carpeta raiz del proyecto (un nivel arriba de /scripts)
REM "%~dp0" significa "la carpeta donde esta guardado este script".
cd /d "%~dp0.."

REM Verificamos que exista index.html (es el archivo principal obligatorio)
if not exist "index.html" (
    echo [ERROR] No se encontro el archivo "index.html" en: %CD%
    echo Asegurate de mantener este script dentro de la carpeta "scripts".
    pause
    exit /b 1
)

:MENU
cls
echo ============================================================================
echo   DEPLOY GRATIS PARA NOVATOS — Asistente para Windows (.bat)
echo ============================================================================
echo.
echo   Carpeta del proyecto: %CD%
echo.
echo   Que deseas hacer hoy?
echo.
echo   [1] Ver mi pagina en local (probar en tu navegador antes de publicar)
echo   [2] Publicar GRATIS en GitHub Pages y obtener mi URL publica
echo   [3] Salir
echo.
set /p "OPCION=Escribe 1, 2 o 3 y presiona Enter: "

if "%OPCION%"=="1" goto LOCAL_PREVIEW
if "%OPCION%"=="2" goto DEPLOY_GITHUB
if "%OPCION%"=="3" goto FIN

echo.
echo Opcion no valida. Intenta de nuevo.
timeout /t 2 >nul
goto MENU

REM ============================================================================
REM OPCION 1: VISTA PREVIA LOCAL
REM Intenta levantar un mini servidor local con Python (recomendado) o abre
REM directamente el archivo index.html en tu navegador predeterminado.
REM ============================================================================
:LOCAL_PREVIEW
echo.
echo --- Iniciando vista previa local ---
where python >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Se detecto Python. Abriendo servidor local en http://localhost:8000 ...
    echo (Presiona Ctrl + C en esta ventana cuando quieras detener el servidor)
    start "" "http://localhost:8000"
    python -m http.server 8000
    goto FIN
)

echo Python no esta instalado; abriendo index.html directamente en tu navegador...
start "" "%CD%\index.html"
echo.
echo Listo! Recuerda que "file:///" solo se ve en tu PC.
echo Cuando quieras compartirla con otros, vuelve y elige la opcion [2].
pause
goto MENU

REM ============================================================================
REM OPCION 2: DEPLOY GRATIS EN GITHUB PAGES
REM ============================================================================
:DEPLOY_GITHUB
echo.
echo ============================================================================
echo   PASO A PASO: PUBLICAR GRATIS EN GITHUB PAGES
echo ============================================================================
echo.

REM 1. Comprobamos si Git esta instalado en tu computadora
where git >nul 2>nul
if not %ERRORLEVEL%==0 (
    echo [ERROR] No se encontro "git" instalado en tu Windows.
    echo.
    echo Solucion facil:
    echo   1. Descarga Git gratis en: https://git-scm.com/downloads
    echo   2. Instalalo dejando todo en "Siguiente"
    echo   3. Cierra esta ventana y vuelve a ejecutar scripts\deploy.bat
    echo.
    pause
    exit /b 1
)

REM 2. Si la carpeta aun no es un repositorio Git, lo inicializamos en la rama "main"
if not exist ".git" (
    echo [1/5] Inicializando repositorio Git local...
    git init -b main >nul 2>nul
    if not %ERRORLEVEL%==0 (
        git init
        git checkout -b main
    )
) else (
    echo [1/5] Repositorio Git ya existente. Asegurando rama "main"...
    git branch -M main
)

REM 3. Verificamos si ya existe un usuario/correo configurado en Git (obligatorio para commits)
for /f "delims=" %%i in ('git config user.name 2^>nul') do set "GIT_NAME=%%i"
for /f "delims=" %%i in ('git config user.email 2^>nul') do set "GIT_EMAIL=%%i"

if "!GIT_NAME!"=="" (
    echo.
    echo Parece ser tu primera vez usando Git en esta PC.
    set /p "NEW_NAME=Escribe tu nombre (ej. Ana Perez): "
    git config user.name "!NEW_NAME!"
)
if "!GIT_EMAIL!"=="" (
    set /p "NEW_EMAIL=Escribe tu correo de GitHub: "
    git config user.email "!NEW_EMAIL!"
)

REM 4. Comprobamos si ya existe un destino remoto ("origin") en GitHub
set "REMOTE_URL="
for /f "delims=" %%i in ('git remote get-url origin 2^>nul') do set "REMOTE_URL=%%i"

if "!REMOTE_URL!"=="" (
    echo.
    echo [2/5] Conectando tu proyecto con GitHub...
    echo Antes de continuar, crea un repositorio PUBLICO y VACIO en https://github.com/new
    echo (No marques "Add a README").
    echo.
    set /p "GH_USER=Escribe tu usuario de GitHub (ej. ana-dev): "
    set /p "GH_REPO=Escribe el nombre de tu repositorio (ej. mi-guia-deploy): "

    if "!GH_USER!"=="" (
        echo [ERROR] El usuario de GitHub no puede estar vacio.
        pause
        exit /b 1
    )
    if "!GH_REPO!"=="" (
        echo [ERROR] El nombre del repositorio no puede estar vacio.
        pause
        exit /b 1
    )

    set "REMOTE_URL=https://github.com/!GH_USER!/!GH_REPO!.git"
    git remote add origin "!REMOTE_URL!"
    echo Repositorio remoto configurado: !REMOTE_URL!
) else (
    echo [2/5] Repositorio remoto ya configurado: !REMOTE_URL!
    REM Extraemos usuario y nombre de repositorio de la URL guardada para mostrar la URL final
    set "CLEAN_URL=!REMOTE_URL:https://github.com/=!"
    set "CLEAN_URL=!CLEAN_URL:git@github.com:=!"
    set "CLEAN_URL=!CLEAN_URL:.git=!"
    for /f "tokens=1,2 delims=/" %%a in ("!CLEAN_URL!") do (
        set "GH_USER=%%a"
        set "GH_REPO=%%b"
    )
)

REM 5. Agregamos todos los archivos y creamos un "commit" (punto de guardado)
echo.
echo [3/5] Preparando archivos y guardando cambios (git add + git commit)...
git add .

REM Revisamos si hay cambios nuevos antes de hacer commit para evitar errores si no cambiaste nada
git diff --cached --quiet
if %ERRORLEVEL%==0 (
    echo No hay cambios nuevos pendientes de guardar. Continuando con el envio...
) else (
    set /p "COMMIT_MSG=Mensaje breve para este cambio (Enter para usar uno automatico): "
    if "!COMMIT_MSG!"=="" set "COMMIT_MSG=Publicar sitio web pedagogico en GitHub Pages"
    git commit -m "!COMMIT_MSG!"
)

REM 6. Subimos el codigo a GitHub (git push)
echo.
echo [4/5] Subiendo tu proyecto a GitHub (git push -u origin main)...
echo (Si se abre una ventana del navegador para iniciar sesion en GitHub, aceptala)
git push -u origin main
if not %ERRORLEVEL%==0 (
    echo.
    echo [ERROR] No se pudo subir el codigo a GitHub.
    echo Verifica que:
    echo   - El repositorio "!GH_REPO!" ya exista en tu cuenta "!GH_USER!"
    echo   - Hayas iniciado sesion correctamente en GitHub
    echo   - Tengas conexion a internet
    pause
    exit /b 1
)

REM 7. Calculamos la URL publica final de GitHub Pages
REM Si el repo se llama igual que "<usuario>.github.io", la URL es la raiz; si no, lleva "/<repo>/"
if /i "!GH_REPO!"=="!GH_USER!.github.io" (
    set "PUBLIC_URL=https://!GH_USER!.github.io/"
) else (
    set "PUBLIC_URL=https://!GH_USER!.github.io/!GH_REPO!/"
)

REM Intentamos activar GitHub Pages automaticamente si el usuario tiene GitHub CLI (gh)
where gh >nul 2>nul
if %ERRORLEVEL%==0 (
    echo.
    echo [5/5] Se detecto GitHub CLI ^(gh^). Intentando activar GitHub Pages...
    gh api -X POST "repos/!GH_USER!/!GH_REPO!/pages" -f "source[branch]=main" -f "source[path]=/" >nul 2>nul
)

REM Guardamos la URL en un archivo local para que nunca la pierdas
(
    echo Tu URL publica de GitHub Pages:
    echo !PUBLIC_URL!
    echo.
    echo Repositorio en GitHub:
    echo https://github.com/!GH_USER!/!GH_REPO!
) > "MI-URL-PUBLICA.txt"

REM Copiamos automaticamente la URL al portapapeles de Windows usando "clip"
echo|set /p="!PUBLIC_URL!" | clip

echo.
echo ============================================================================
echo   LISTO! TU CODIGO YA ESTA EN GITHUB
echo ============================================================================
echo.
echo   Tu direccion URL publica sera:
echo     !PUBLIC_URL!
echo.
echo   - Ya la copiamos a tu portapapeles (puedes pegarla con Ctrl + V).
echo   - Tambien quedo guardada en el archivo: MI-URL-PUBLICA.txt
echo.
echo   SI ES TU PRIMERA VEZ, ACTIVA GITHUB PAGES EN 10 SEGUNDOS:
echo     1. Abre: https://github.com/!GH_USER!/!GH_REPO!/settings/pages
echo     2. En "Branch", elige "main" y "/ (root)", luego haz clic en "Save".
echo     3. Espera 1-2 minutos y abre tu URL publica para verla y compartirla!
echo ============================================================================
echo.
set /p "ABRIR=Quieres abrir la pagina de configuracion de Pages en tu navegador? (S/N): "
if /i "!ABRIR!"=="S" (
    start "" "https://github.com/!GH_USER!/!GH_REPO!/settings/pages"
)

pause

:FIN
echo.
echo Hasta pronto! Revisa GUIA-DEPLOY.md si necesitas ayuda adicional.
endlocal
exit /b 0
