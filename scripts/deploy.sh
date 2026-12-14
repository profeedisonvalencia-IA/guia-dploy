#!/usr/bin/env bash
# ==============================================================================
# ARCHIVO: scripts/deploy.sh
# SISTEMA: Linux y macOS (Bash)
# PROPÓSITO: Script educativo y comentado para novatos que permite:
#            1) Levantar una vista previa local en tu navegador
#            2) Publicar tu proyecto GRATIS en GitHub Pages y obtener tu URL
#               pública lista para ver y compartir.
#
# CÓMO EJECUTARLO (desde la carpeta raíz del proyecto):
#   chmod +x scripts/deploy.sh   # (solo necesario la primera vez)
#   ./scripts/deploy.sh
#
# NOTA PARA NOVATOS SOBRE BASH:
# - "#!/usr/bin/env bash" (shebang) le dice al sistema que ejecute esto con Bash.
# - "set -euo pipefail" hace que el script se detenga si ocurre un error real,
#   evitando que siga ejecutando pasos rotos a ciegas.
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# 1. COLORES PARA LA TERMINAL (solo se activan si estás en una terminal real)
# ------------------------------------------------------------------------------
if [[ -t 1 ]]; then
  C_RESET='\033[0m'
  C_BOLD='\033[1m'
  C_CYAN='\033[0;36m'
  C_GREEN='\033[0;32m'
  C_YELLOW='\033[1;33m'
  C_RED='\033[0;31m'
else
  C_RESET='' C_BOLD='' C_CYAN='' C_GREEN='' C_YELLOW='' C_RED=''
fi

# ------------------------------------------------------------------------------
# 2. DETECTAR LA CARPETA RAÍZ DEL PROYECTO AUTOMÁTICAMENTE
# Así el script funciona aunque lo ejecutes desde fuera o dentro de "scripts/".
# ------------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

# Comprobamos que exista el archivo principal index.html
if [[ ! -f "index.html" ]]; then
  echo -e "${C_RED}[ERROR] No se encontró 'index.html' en: ${PROJECT_ROOT}${C_RESET}"
  echo "Asegúrate de mantener este script dentro de la carpeta 'scripts/'."
  exit 1
fi

# Ayuda rápida si el usuario pasa --help o -h
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Uso: ./scripts/deploy.sh

Asistente interactivo para novatos:
  Opción 1 -> Inicia una vista previa local de la página web.
  Opción 2 -> Sube el proyecto a GitHub y te entrega tu URL pública de GitHub Pages.
EOF
  exit 0
fi

# ------------------------------------------------------------------------------
# FUNCIONES AUXILIARES (pequeños bloques reutilizables)
# ------------------------------------------------------------------------------
print_banner() {
  echo ""
  echo -e "${C_CYAN}============================================================================${C_RESET}"
  echo -e "${C_CYAN}${C_BOLD}  $1${C_RESET}"
  echo -e "${C_CYAN}============================================================================${C_RESET}"
}

# Copia texto al portapapeles usando la herramienta disponible en tu Linux/macOS
copy_to_clipboard() {
  local text="$1"
  if command -v wl-copy >/dev/null 2>&1; then
    printf '%s' "$text" | wl-copy && return 0
  elif command -v xclip >/dev/null 2>&1; then
    printf '%s' "$text" | xclip -selection clipboard && return 0
  elif command -v xsel >/dev/null 2>&1; then
    printf '%s' "$text" | xsel --clipboard --input && return 0
  elif command -v pbcopy >/dev/null 2>&1; then
    printf '%s' "$text" | pbcopy && return 0
  fi
  return 1
}

# Abre una URL o archivo en el navegador predeterminado (Linux o macOS)
open_in_browser() {
  local target="$1"
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$target" >/dev/null 2>&1 &
  elif command -v open >/dev/null 2>&1; then
    open "$target" >/dev/null 2>&1 &
  else
    echo "Abre manualmente esta dirección en tu navegador: $target"
  fi
}

# ------------------------------------------------------------------------------
# 3. MENÚ PRINCIPAL
# ------------------------------------------------------------------------------
print_banner "DEPLOY GRATIS PARA NOVATOS — Asistente Linux / macOS (.sh)"
echo "Carpeta del proyecto: ${PROJECT_ROOT}"
echo ""
echo "  [1] Vista previa local (probar en tu navegador antes de publicar)"
echo "  [2] Publicar GRATIS en GitHub Pages y obtener mi URL pública"
echo "  [3] Salir"
echo ""
read -r -p "Elige una opción (1, 2 o 3): " OPCION

# ------------------------------------------------------------------------------
# OPCIÓN 1: VISTA PREVIA LOCAL
# ------------------------------------------------------------------------------
if [[ "${OPCION}" == "1" ]]; then
  print_banner "Iniciando vista previa local"
  PORT=8000

  if command -v python3 >/dev/null 2>&1; then
    echo -e "${C_GREEN}Python 3 detectado. Servidor activo en: http://localhost:${PORT}${C_RESET}"
    echo -e "${C_YELLOW}Presiona Ctrl + C cuando quieras detener el servidor.${C_RESET}"
    open_in_browser "http://localhost:${PORT}"
    python3 -m http.server "${PORT}"
  elif command -v python >/dev/null 2>&1; then
    echo -e "${C_GREEN}Python detectado. Servidor activo en: http://localhost:${PORT}${C_RESET}"
    echo -e "${C_YELLOW}Presiona Ctrl + C cuando quieras detener el servidor.${C_RESET}"
    open_in_browser "http://localhost:${PORT}"
    python -m http.server "${PORT}"
  else
    echo "No se encontró Python. Abriendo index.html directamente en el navegador..."
    open_in_browser "${PROJECT_ROOT}/index.html"
    echo -e "${C_YELLOW}Nota: file:/// solo se ve en tu equipo. Usa la opción [2] para obtener una URL pública.${C_RESET}"
  fi
  exit 0
fi

if [[ "${OPCION}" == "3" ]]; then
  echo "¡Hasta pronto! Revisa GUIA-DEPLOY.md si necesitas ayuda."
  exit 0
fi

if [[ "${OPCION}" != "2" ]]; then
  echo -e "${C_RED}Opción inválida. Ejecuta ./scripts/deploy.sh y elige 1, 2 o 3.${C_RESET}"
  exit 1
fi

# ------------------------------------------------------------------------------
# OPCIÓN 2: DEPLOY GRATIS EN GITHUB PAGES
# ------------------------------------------------------------------------------
print_banner "Publicando gratis en GitHub Pages"

# Paso 1: Verificar que Git esté instalado
if ! command -v git >/dev/null 2>&1; then
  echo -e "${C_RED}[ERROR] Git no está instalado en tu sistema.${C_RESET}"
  echo "Instálalo con uno de estos comandos según tu sistema:"
  echo "  Ubuntu / Debian:  sudo apt update && sudo apt install git"
  echo "  Fedora:           sudo dnf install git"
  echo "  Arch:             sudo pacman -S git"
  echo "  macOS:            xcode-select --install"
  exit 1
fi

# Paso 2: Inicializar repositorio Git local en la rama "main"
if [[ ! -d ".git" ]]; then
  echo -e "${C_CYAN}[1/5] Inicializando repositorio Git local en la rama 'main'...${C_RESET}"
  if ! git init -b main >/dev/null 2>&1; then
    git init
    git checkout -b main
  fi
else
  echo -e "${C_CYAN}[1/5] Repositorio Git ya existente. Asegurando rama 'main'...${C_RESET}"
  git branch -M main
fi

# Paso 3: Verificar que Git tenga nombre y correo configurados (necesarios para commits)
if [[ -z "$(git config user.name || true)" ]]; then
  echo ""
  echo -e "${C_YELLOW}Configuración inicial de Git (solo se pide una vez):${C_RESET}"
  read -r -p "Escribe tu nombre (ej. Ana Pérez): " NEW_NAME
  git config user.name "${NEW_NAME}"
fi
if [[ -z "$(git config user.email || true)" ]]; then
  read -r -p "Escribe el correo de tu cuenta de GitHub: " NEW_EMAIL
  git config user.email "${NEW_EMAIL}"
fi

# Paso 4: Verificar o pedir los datos del repositorio remoto ("origin") en GitHub
REMOTE_URL="$(git remote get-url origin 2>/dev/null || true)"
GH_USER=""
GH_REPO=""

if [[ -z "${REMOTE_URL}" ]]; then
  echo ""
  echo -e "${C_CYAN}[2/5] Conectando tu proyecto con GitHub...${C_RESET}"
  echo -e "${C_YELLOW}Antes de continuar, crea un repositorio PÚBLICO y VACÍO en: https://github.com/new${C_RESET}"
  echo "(No marques 'Add a README')."
  echo ""

  read -r -p "Escribe tu usuario de GitHub (ej. ana-dev): " GH_USER
  read -r -p "Escribe el nombre de tu repositorio (ej. mi-guia-deploy): " GH_REPO

  if [[ -z "${GH_USER}" || -z "${GH_REPO}" ]]; then
    echo -e "${C_RED}[ERROR] El usuario y el nombre del repositorio son obligatorios.${C_RESET}"
    exit 1
  fi

  # Si GitHub CLI (gh) está disponible, ofrecemos crear el repositorio automáticamente
  if command -v gh >/dev/null 2>&1; then
    read -r -p "Se detectó GitHub CLI (gh). ¿Crear el repo '${GH_USER}/${GH_REPO}' automáticamente? (s/N): " CREATE_GH
    if [[ "${CREATE_GH}" =~ ^[sS]$ ]]; then
      gh repo create "${GH_USER}/${GH_REPO}" --public || true
    fi
  fi

  REMOTE_URL="https://github.com/${GH_USER}/${GH_REPO}.git"
  git remote add origin "${REMOTE_URL}"
  echo -e "${C_GREEN}Remoto configurado: ${REMOTE_URL}${C_RESET}"
else
  echo -e "${C_CYAN}[2/5] Remoto ya configurado: ${REMOTE_URL}${C_RESET}"
  # Extraemos usuario y nombre del repositorio desde URL HTTPS o SSH
  CLEAN_PATH="${REMOTE_URL#https://github.com/}"
  CLEAN_PATH="${CLEAN_PATH#git@github.com:}"
  CLEAN_PATH="${CLEAN_PATH%.git}"
  GH_USER="${CLEAN_PATH%%/*}"
  GH_REPO="${CLEAN_PATH#*/}"
fi

# Paso 5: Preparar archivos (git add) y crear commit
echo ""
echo -e "${C_CYAN}[3/5] Empaquetando archivos (git add . + git commit)...${C_RESET}"
git add .

# Revisamos si hay cambios nuevos en el área de preparación para evitar errores
if git diff --cached --quiet; then
  echo "No hay cambios nuevos que guardar. Continuando con el envío..."
else
  read -r -p "Mensaje breve del cambio (Enter para usar uno automático): " COMMIT_MSG
  COMMIT_MSG="${COMMIT_MSG:-Publicar página pedagógica de deploy gratis}"
  git commit -m "${COMMIT_MSG}"
fi

# Paso 6: Subir el proyecto a GitHub (git push)
echo ""
echo -e "${C_CYAN}[4/5] Subiendo archivos a GitHub (git push -u origin main)...${C_RESET}"
if ! git push -u origin main; then
  echo ""
  echo -e "${C_RED}[ERROR] No se pudo subir el proyecto a GitHub.${C_RESET}"
  echo "Revisa que:"
  echo "  1. El repositorio '${GH_REPO}' exista en tu cuenta '${GH_USER}'."
  echo "  2. Tengas tus credenciales configuradas (Token HTTPS, llave SSH o 'gh auth login')."
  echo "  3. Tengas conexión a internet."
  exit 1
fi

# Paso 7: Construir la URL pública exacta de GitHub Pages (usuario siempre en minúsculas)
GH_USER_LOWER="$(printf '%s' "${GH_USER}" | tr '[:upper:]' '[:lower:]')"
GH_REPO_LOWER="$(printf '%s' "${GH_REPO}" | tr '[:upper:]' '[:lower:]')"

if [[ "${GH_REPO_LOWER}" == "${GH_USER_LOWER}.github.io" ]]; then
  PUBLIC_URL="https://${GH_USER_LOWER}.github.io/"
else
  PUBLIC_URL="https://${GH_USER_LOWER}.github.io/${GH_REPO}/"
fi
SETTINGS_PAGES_URL="https://github.com/${GH_USER}/${GH_REPO}/settings/pages"

# Si el usuario tiene GitHub CLI (gh), intentamos activar GitHub Pages automáticamente
if command -v gh >/dev/null 2>&1 && [[ -n "${GH_USER}" && -n "${GH_REPO}" ]]; then
  echo -e "${C_CYAN}[5/5] Intentando activar GitHub Pages automáticamente con 'gh'...${C_RESET}"
  gh api -X POST "repos/${GH_USER}/${GH_REPO}/pages" \
    -f "source[branch]=main" \
    -f "source[path]=/" >/dev/null 2>&1 || true
fi

# Guardamos la URL en un archivo local para consulta rápida
cat > "${PROJECT_ROOT}/MI-URL-PUBLICA.txt" <<EOF
Tu URL pública para ver y compartir tu proyecto:
${PUBLIC_URL}

Configuración de GitHub Pages:
${SETTINGS_PAGES_URL}
EOF

# Intentamos copiar al portapapeles del sistema
if copy_to_clipboard "${PUBLIC_URL}"; then
  CLIP_MSG="Sí (ya puedes pegarla con Ctrl + V / Cmd + V)"
else
  CLIP_MSG="Cópiala manualmente desde la línea verde de arriba"
fi

print_banner "¡LISTO! TU PROYECTO YA ESTÁ EN GITHUB"
echo ""
echo -e "  Tu dirección URL pública:"
echo -e "  ${C_GREEN}${C_BOLD}${PUBLIC_URL}${C_RESET}"
echo ""
echo "  - Copiada al portapapeles: ${CLIP_MSG}"
echo "  - Guardada también en:     MI-URL-PUBLICA.txt"
echo ""
echo -e "${C_YELLOW}  SI ES TU PRIMER DEPLOY, ACTIVA PAGES EN 3 CLICS:${C_RESET}"
echo "    1. Abre: ${SETTINGS_PAGES_URL}"
echo "    2. En 'Branch', elige 'main' y '/ (root)', luego pulsa 'Save'."
echo "    3. Espera 1-2 minutos y abre tu URL pública para verla y compartirla."
echo ""

read -r -p "¿Quieres abrir la configuración de GitHub Pages en tu navegador? (s/N): " OPEN_NAV
if [[ "${OPEN_NAV}" =~ ^[sS]$ ]]; then
  open_in_browser "${SETTINGS_PAGES_URL}"
fi
