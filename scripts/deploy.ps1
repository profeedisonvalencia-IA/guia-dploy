<#
================================================================================
ARCHIVO: scripts\deploy.ps1
SISTEMA: Windows PowerShell (5.1 y PowerShell 7+)
PROPÓSITO: Script interactivo y comentado para novatos que permite:
           1) Probar la página web en tu PC (vista previa local)
           2) Publicar gratis en GitHub Pages, guardar tu URL en un archivo,
              copiarla al portapapeles y abrir el navegador para compartirla.

CÓMO EJECUTARLO SI WINDOWS BLOQUEA SCRIPTS LOCALES:
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1
================================================================================
#>

# Hacemos que los errores graves detengan el script de forma segura y clara
$ErrorActionPreference = "Stop"

# Configuramos la salida en UTF-8 para ver correctamente tildes y emojis
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# ------------------------------------------------------------------------------
# 1. UBICARNOS EN LA CARPETA RAÍZ DEL PROYECTO
# $PSScriptRoot contiene la ruta de la carpeta "scripts". Con Split-Path -Parent
# subimos un nivel hasta donde vive "index.html".
# ------------------------------------------------------------------------------
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location -Path $ProjectRoot

if (-not (Test-Path -Path (Join-Path $ProjectRoot "index.html"))) {
    Write-Host "[ERROR] No se encontró 'index.html' en: $ProjectRoot" -ForegroundColor Red
    Write-Host "Asegúrate de mantener este script dentro de la carpeta 'scripts'." -ForegroundColor Yellow
    exit 1
}

# Función auxiliar para escribir encabezados llamativos y fáciles de leer
function Write-Banner {
    param([string]$Title)
    Write-Host ""
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "============================================================================" -ForegroundColor Cyan
}

# Función auxiliar para comprobar si un comando (como git, python, gh) existe
function Test-CommandExists {
    param([string]$CommandName)
    return [bool](Get-Command $CommandName -ErrorAction SilentlyContinue)
}

# ------------------------------------------------------------------------------
# 2. MENÚ PRINCIPAL PARA EL ESTUDIANTE
# ------------------------------------------------------------------------------
Write-Banner "DEPLOY GRATIS PARA NOVATOS — Asistente PowerShell (.ps1)"
Write-Host "Carpeta del proyecto: $ProjectRoot" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  [1] Vista previa local (ver tu página en el navegador antes de subirla)"
Write-Host "  [2] Publicar GRATIS en GitHub Pages y obtener tu URL pública"
Write-Host "  [3] Salir"
Write-Host ""

$choice = Read-Host "Elige una opción (1, 2 o 3)"

# ------------------------------------------------------------------------------
# OPCIÓN 1: VISTA PREVIA LOCAL
# ------------------------------------------------------------------------------
if ($choice -eq "1") {
    Write-Banner "Iniciando vista previa local"

    if (Test-CommandExists "python") {
        $localUrl = "http://localhost:8000"
        Write-Host "Python detectado. Levantando servidor en $localUrl ..." -ForegroundColor Green
        Write-Host "Presiona Ctrl + C cuando quieras detener el servidor." -ForegroundColor Yellow
        Start-Process $localUrl
        python -m http.server 8000
    }
    elseif (Test-CommandExists "py") {
        $localUrl = "http://localhost:8000"
        Write-Host "Python (py) detectado. Levantando servidor en $localUrl ..." -ForegroundColor Green
        Write-Host "Presiona Ctrl + C cuando quieras detener el servidor." -ForegroundColor Yellow
        Start-Process $localUrl
        py -m http.server 8000
    }
    else {
        $indexPath = Join-Path $ProjectRoot "index.html"
        Write-Host "Abriendo index.html directamente en tu navegador predeterminado..." -ForegroundColor Green
        Start-Process $indexPath
        Write-Host ""
        Write-Host "Recuerda: la ruta file:/// solo funciona en tu computadora." -ForegroundColor Yellow
        Write-Host "Cuando quieras compartir tu proyecto con otros, vuelve y elige la opción [2]."
    }
    exit 0
}

if ($choice -eq "3") {
    Write-Host "¡Hasta pronto! Revisa GUIA-DEPLOY.md cuando quieras publicar." -ForegroundColor Cyan
    exit 0
}

if ($choice -ne "2") {
    Write-Host "Opción no reconocida. Vuelve a ejecutar el script y elige 1, 2 o 3." -ForegroundColor Red
    exit 1
}

# ------------------------------------------------------------------------------
# OPCIÓN 2: DEPLOY GRATIS EN GITHUB PAGES
# ------------------------------------------------------------------------------
Write-Banner "Publicando gratis en GitHub Pages"

# Paso 1: Verificar que Git esté instalado
if (-not (Test-CommandExists "git")) {
    Write-Host "[ERROR] Git no está instalado en tu Windows." -ForegroundColor Red
    Write-Host "Descárgalo gratis desde: https://git-scm.com/downloads" -ForegroundColor Yellow
    Write-Host "Después de instalarlo, cierra y vuelve a abrir PowerShell."
    exit 1
}

# Paso 2: Inicializar repositorio Git local en la rama "main" si aún no existe
if (-not (Test-Path -Path (Join-Path $ProjectRoot ".git"))) {
    Write-Host "[1/5] Inicializando repositorio Git local en la rama 'main'..." -ForegroundColor Cyan
    git init -b main 2>$null
    if ($LASTEXITCODE -ne 0) {
        git init
        git checkout -b main
    }
}
else {
    Write-Host "[1/5] Repositorio Git ya existente. Asegurando rama 'main'..." -ForegroundColor Cyan
    git branch -M main
}

# Paso 3: Verificar identidad de Git (nombre y correo son requeridos para hacer commits)
$gitName = (git config user.name 2>$null)
$gitEmail = (git config user.email 2>$null)

if ([string]::IsNullOrWhiteSpace($gitName)) {
    Write-Host ""
    Write-Host "Configuración inicial de Git (solo se pide una vez):" -ForegroundColor Yellow
    $newName = Read-Host "Escribe tu nombre (ej. Ana Pérez)"
    git config user.name $newName
}
if ([string]::IsNullOrWhiteSpace($gitEmail)) {
    $newEmail = Read-Host "Escribe el correo de tu cuenta de GitHub"
    git config user.email $newEmail
}

# Paso 4: Verificar o configurar el repositorio remoto ("origin") en GitHub
$remoteUrl = (git remote get-url origin 2>$null)
$ghUser = ""
$ghRepo = ""

if ([string]::IsNullOrWhiteSpace($remoteUrl)) {
    Write-Host ""
    Write-Host "[2/5] Conectando tu proyecto con GitHub..." -ForegroundColor Cyan
    Write-Host "Antes de continuar, crea un repositorio PÚBLICO y VACÍO en: https://github.com/new" -ForegroundColor Yellow
    Write-Host "(No marques 'Add a README')."
    Write-Host ""

    $ghUser = (Read-Host "Escribe tu usuario de GitHub (ej. ana-dev)").Trim()
    $ghRepo = (Read-Host "Escribe el nombre de tu repositorio (ej. mi-guia-deploy)").Trim()

    if ([string]::IsNullOrWhiteSpace($ghUser) -or [string]::IsNullOrWhiteSpace($ghRepo)) {
        Write-Host "[ERROR] Tanto el usuario como el repositorio son obligatorios." -ForegroundColor Red
        exit 1
    }

    # Si GitHub CLI (gh) está instalado y autenticado, ofrecemos crear el repo automáticamente
    if (Test-CommandExists "gh") {
        $createNow = Read-Host "Se detectó GitHub CLI (gh). ¿Quieres intentar crear el repo '$ghUser/$ghRepo' automáticamente? (S/N)"
        if ($createNow -match "^[sS]") {
            gh repo create "$ghUser/$ghRepo" --public 2>$null
        }
    }

    $remoteUrl = "https://github.com/$ghUser/$ghRepo.git"
    git remote add origin $remoteUrl
    Write-Host "Remoto conectado: $remoteUrl" -ForegroundColor Green
}
else {
    Write-Host "[2/5] Remoto ya configurado: $remoteUrl" -ForegroundColor Cyan
    # Extraemos usuario y repositorio de la URL (funciona tanto con HTTPS como con SSH)
    if ($remoteUrl -match "github\.com[:/]([^/]+)/([^/.]+)") {
        $ghUser = $Matches[1]
        $ghRepo = $Matches[2]
    }
}

# Paso 5: Preparar archivos (git add) y guardar versión (git commit)
Write-Host ""
Write-Host "[3/5] Empaquetando archivos (git add . + git commit)..." -ForegroundColor Cyan
git add .

# Comprobamos si existen cambios en staging antes de hacer commit
git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
    Write-Host "No había cambios nuevos que guardar. Continuando con el envío..." -ForegroundColor DarkGray
}
else {
    $commitMsg = Read-Host "Mensaje del cambio (presiona Enter para usar uno por defecto)"
    if ([string]::IsNullOrWhiteSpace($commitMsg)) {
        $commitMsg = "Publicar página pedagógica de deploy gratis"
    }
    git commit -m $commitMsg
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Falló git commit. Revisa los mensajes anteriores." -ForegroundColor Red
        exit 1
    }
}

# Paso 6: Subir a GitHub (git push)
Write-Host ""
Write-Host "[4/5] Subiendo archivos a GitHub (git push -u origin main)..." -ForegroundColor Cyan
Write-Host "(Si Windows abre una ventana para iniciar sesión en GitHub, complétala)" -ForegroundColor DarkGray
git push -u origin main
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "[ERROR] No se pudo subir el proyecto a GitHub." -ForegroundColor Red
    Write-Host "Revisa que:" -ForegroundColor Yellow
    Write-Host "  1. El repositorio '$ghRepo' exista en tu cuenta '$ghUser'."
    Write-Host "  2. Hayas iniciado sesión correctamente en GitHub."
    Write-Host "  3. Tengas acceso a internet."
    exit 1
}

# Paso 7: Calcular tu URL pública exacta de GitHub Pages
if ($ghUser -and $ghRepo) {
    if ($ghRepo -ieq "$ghUser.github.io") {
        $publicUrl = "https://$($ghUser.ToLower()).github.io/"
    }
    else {
        $publicUrl = "https://$($ghUser.ToLower()).github.io/$ghRepo/"
    }
    $settingsPagesUrl = "https://github.com/$ghUser/$ghRepo/settings/pages"
}
else {
    $publicUrl = "Revisa la pestaña Settings -> Pages de tu repositorio en GitHub"
    $settingsPagesUrl = "https://github.com"
}

# Si tienes GitHub CLI (gh), intentamos activar GitHub Pages automáticamente
if ((Test-CommandExists "gh") -and $ghUser -and $ghRepo) {
    Write-Host "[5/5] Activando GitHub Pages automáticamente con 'gh'..." -ForegroundColor Cyan
    gh api -X POST "repos/$ghUser/$ghRepo/pages" -f "source[branch]=main" -f "source[path]=/" 2>$null | Out-Null
}

# Guardamos la URL en un archivo de texto local para que siempre la tengas a mano
$urlFilePath = Join-Path $ProjectRoot "MI-URL-PUBLICA.txt"
@"
Tu URL pública para ver y compartir tu proyecto:
$publicUrl

Configuración de GitHub Pages:
$settingsPagesUrl
"@ | Set-Content -Path $urlFilePath -Encoding UTF8

# Copiamos la URL directamente al portapapeles de Windows
try {
    Set-Clipboard -Value $publicUrl
    $copiedNote = "Sí (puedes pegarla ya mismo con Ctrl + V)"
}
catch {
    $copiedNote = "No se pudo copiar automáticamente; cópiala de arriba"
}

Write-Banner "¡LISTO! TU PROYECTO YA ESTÁ SUBIDO A GITHUB"
Write-Host ""
Write-Host "  Tu dirección URL pública:" -ForegroundColor White
Write-Host "  $publicUrl" -ForegroundColor Green
Write-Host ""
Write-Host "  - Copiada al portapapeles: $copiedNote" -ForegroundColor DarkGray
Write-Host "  - Guardada también en:     MI-URL-PUBLICA.txt" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  SI ES TU PRIMER DEPLOY, ACTIVA PAGES EN 3 CLICS:" -ForegroundColor Yellow
Write-Host "    1. Abre: $settingsPagesUrl"
Write-Host "    2. En 'Branch' selecciona 'main' y '/ (root)' y pulsa 'Save'."
Write-Host "    3. Espera ~1-2 minutos y entra a tu URL pública para verla y compartirla."
Write-Host ""

$openBrowser = Read-Host "¿Deseas abrir la página de Settings -> Pages en tu navegador? (S/N)"
if ($openBrowser -match "^[sS]") {
    Start-Process $settingsPagesUrl
}
