#!/usr/bin/env bash
# ==============================================================================
# ARCHIVO: scripts/crear-cuenta-github.sh
# SISTEMA: Linux y macOS (Bash)
# PROPÓSITO: Asistente interactivo para novatos que te guía paso a paso para:
#            1) Abrir el registro oficial GRATIS de GitHub en tu navegador
#            2) Verificar si Git está instalado y configurar tu nombre y correo
#            3) Preparar tu autenticación con GitHub (gh CLI o Personal Access Token)
#            4) Abrir la creación de tu primer repositorio público y vacío para
#               publicar gratis en GitHub Pages.
#
# CÓMO EJECUTARLO (desde la carpeta raíz del proyecto):
#   chmod +x scripts/crear-cuenta-github.sh   # (solo la primera vez)
#   ./scripts/crear-cuenta-github.sh
#
# NOTA: Por seguridad, GitHub exige completar el registro y la verificación
#       humana directamente en su sitio web oficial. Este asistente te acompaña
#       paso a paso y deja tu equipo configurado y listo para publicar.
# ==============================================================================

set -euo pipefail

# Colores para la terminal (solo si la salida es interactiva)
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

# Ubicarnos automáticamente en la carpeta raíz del proyecto
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

# Ayuda rápida con --help o -h
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Uso: ./scripts/crear-cuenta-github.sh

Asistente interactivo para novatos:
  1. Abre el registro gratuito oficial de GitHub (https://github.com/signup).
  2. Comprueba Git y configura tu nombre y correo global.
  3. Te ayuda a autenticarte (gh auth login o Personal Access Token).
  4. Abre la creación de tu repositorio público vacío (https://github.com/new)
     y te deja listo para ejecutar ./scripts/deploy.sh (opción 2).
EOF
  exit 0
fi

print_banner() {
  echo ""
  echo -e "${C_CYAN}============================================================================${C_RESET}"
  echo -e "${C_CYAN}${C_BOLD}  $1${C_RESET}"
  echo -e "${C_CYAN}============================================================================${C_RESET}"
}

open_in_browser() {
  local target="$1"
  if command -v wslview >/dev/null 2>&1; then
    wslview "$target" >/dev/null 2>&1 &
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$target" >/dev/null 2>&1 &
  elif command -v open >/dev/null 2>&1; then
    open "$target" >/dev/null 2>&1 &
  else
    echo -e "${C_YELLOW}Abre manualmente esta dirección en tu navegador:${C_RESET} $target"
  fi
}

ask_yes_no() {
  local prompt="$1"
  local default_yes="${2:-true}"
  local suffix reply

  if [[ "${default_yes}" == "true" ]]; then
    suffix="(S/n)"
  else
    suffix="(s/N)"
  fi

  read -r -p "${prompt} ${suffix}: " reply
  if [[ -z "${reply}" ]]; then
    [[ "${default_yes}" == "true" ]]
    return
  fi
  [[ "${reply}" =~ ^[sSyY] ]]
}

# ------------------------------------------------------------------------------
# BIENVENIDA
# ------------------------------------------------------------------------------
print_banner "ASISTENTE PARA CREAR TU CUENTA GRATIS EN GITHUB (Linux / macOS)"
echo ""
echo "  Este asistente te guiará en 4 pasos rápidos:"
echo "    [1] Crear tu cuenta GRATIS en GitHub (en tu navegador oficial)"
echo "    [2] Configurar Git en tu computadora con tu nueva cuenta"
echo "    [3] Preparar tu autenticación con GitHub"
echo "    [4] Crear tu primer repositorio público y vacío para GitHub Pages"
echo ""
echo -e "  ${C_GREEN}Costo total: \$0 (no pide tarjeta de crédito).${C_RESET}"
echo ""
read -r -p "Presiona Enter para comenzar..." _

# ------------------------------------------------------------------------------
# PASO 1: ABRIR EL REGISTRO OFICIAL DE GITHUB
# ------------------------------------------------------------------------------
print_banner "[PASO 1/4] Crear tu cuenta GRATIS en GitHub"
echo ""
echo -e "${C_YELLOW}  Consejos antes de registrarte:${C_RESET}"
echo "    - Usa un correo real al que tengas acceso ahora (recibirás un código de 8 dígitos)."
echo "    - Elige un nombre de usuario corto, sin espacios ni tildes (ej. ana-dev)."
echo "      Ese usuario aparecerá en tu URL pública: https://tu-usuario.github.io/mi-repo/"
echo "    - Cuando pregunte por el plan, elige siempre FREE (\$0)."
echo ""

if ask_yes_no "¿Abrir https://github.com/signup en tu navegador ahora?" true; then
  echo -e "${C_GREEN}Abriendo https://github.com/signup ...${C_RESET}"
  open_in_browser "https://github.com/signup"
else
  echo "Puedes abrirlo manualmente en: https://github.com/signup"
fi

echo ""
echo -e "${C_YELLOW}Completa el formulario y verifica tu correo en el navegador.${C_RESET}"
read -r -p "Cuando ya tengas tu cuenta creada, presiona Enter para continuar..." _

read -r -p "Escribe el nombre de usuario de GitHub que elegiste (ej. ana-dev): " GH_USER

# ------------------------------------------------------------------------------
# PASO 2: VERIFICAR GIT Y CONFIGURAR IDENTIDAD
# ------------------------------------------------------------------------------
print_banner "[PASO 2/4] Verificar y configurar Git en tu computadora"
echo ""

if ! command -v git >/dev/null 2>&1; then
  echo -e "${C_RED}[AVISO] Git aún no está instalado en tu sistema.${C_RESET}"
  echo "Instálalo con el comando de tu sistema operativo:"
  echo "  Ubuntu / Debian:  sudo apt update && sudo apt install git"
  echo "  Fedora:           sudo dnf install git"
  echo "  Arch:             sudo pacman -S git"
  echo "  macOS:            xcode-select --install"
  echo ""
  echo "Después de instalar Git, vuelve a ejecutar ./scripts/crear-cuenta-github.sh"
else
  echo -e "${C_GREEN}Git detectado: $(git --version)${C_RESET}"
  echo ""

  CUR_NAME="$(git config --global user.name 2>/dev/null || true)"
  CUR_EMAIL="$(git config --global user.email 2>/dev/null || true)"

  [[ -n "${CUR_NAME}" ]] && echo "  Nombre actual en Git: ${CUR_NAME}"
  [[ -n "${CUR_EMAIL}" ]] && echo "  Correo actual en Git: ${CUR_EMAIL}"
  echo ""

  read -r -p "Tu nombre completo para Git (Enter para conservar el actual): " NEW_NAME
  if [[ -n "${NEW_NAME}" ]]; then
    git config --global user.name "${NEW_NAME}"
    CUR_NAME="${NEW_NAME}"
  fi

  read -r -p "Correo de tu cuenta de GitHub (Enter para conservar el actual): " NEW_EMAIL
  if [[ -n "${NEW_EMAIL}" ]]; then
    git config --global user.email "${NEW_EMAIL}"
    CUR_EMAIL="${NEW_EMAIL}"
  fi

  echo ""
  echo -e "${C_GREEN}Configuración global de Git guardada:${C_RESET}"
  echo "  user.name  = ${CUR_NAME}"
  echo "  user.email = ${CUR_EMAIL}"
fi

# ------------------------------------------------------------------------------
# PASO 3: PREPARAR AUTENTICACIÓN CON GITHUB
# ------------------------------------------------------------------------------
print_banner "[PASO 3/4] Autenticación con GitHub"
echo ""
echo -e "${C_YELLOW}  Importante:${C_RESET} GitHub NO acepta tu contraseña web normal al hacer 'git push'."
echo "  Usa GitHub CLI (gh auth login) o un Personal Access Token (ghp_...)."
echo ""

if command -v gh >/dev/null 2>&1; then
  echo -e "${C_GREEN}Se detectó GitHub CLI (gh) instalado en tu equipo.${C_RESET}"
  if ask_yes_no "¿Quieres iniciar sesión ahora con 'gh auth login'?" true; then
    gh auth login
  fi
else
  echo "  Opción recomendada: instala GitHub CLI desde https://cli.github.com/ y ejecuta 'gh auth login'."
  echo "  Opción rápida (Personal Access Token con permiso 'repo'):"
  echo "    https://github.com/settings/tokens/new"
  echo ""
  if ask_yes_no "¿Quieres abrir la página para crear un Personal Access Token ahora?" false; then
    open_in_browser "https://github.com/settings/tokens/new"
  fi
fi

# ------------------------------------------------------------------------------
# PASO 4: CREAR PRIMER REPOSITORIO PÚBLICO Y VACÍO
# ------------------------------------------------------------------------------
print_banner "[PASO 4/4] Crear tu repositorio público y vacío"
echo ""
echo -e "${C_YELLOW}  Reglas importantes al crear tu repositorio en GitHub:${C_RESET}"
echo "    1. Nombre corto sin espacios (ej. mi-guia-deploy)"
echo "    2. Visibilidad: Public (obligatorio para GitHub Pages gratis)"
echo "    3. NO marques 'Add a README' (déjalo completamente vacío)"
echo ""

if ask_yes_no "¿Abrir https://github.com/new en tu navegador ahora?" true; then
  open_in_browser "https://github.com/new"
fi

# ------------------------------------------------------------------------------
# RESUMEN FINAL Y SIGUIENTE PASO
# ------------------------------------------------------------------------------
print_banner "¡TODO LISTO PARA PUBLICAR GRATIS EN GITHUB PAGES!"
echo ""
if [[ -n "${GH_USER}" ]]; then
  GH_USER_LOWER="$(printf '%s' "${GH_USER}" | tr '[:upper:]' '[:lower:]')"
  echo "  Ejemplo de tu futura URL pública:"
  echo -e "  ${C_GREEN}${C_BOLD}https://${GH_USER_LOWER}.github.io/mi-guia-deploy/${C_RESET}"
  echo ""
fi
echo -e "${C_YELLOW}  Siguiente paso:${C_RESET}"
echo "    Ejecuta: ./scripts/deploy.sh"
echo "    Y elige la opción [2]: Publicar GRATIS en GitHub Pages y obtener mi URL pública."
echo ""

if [[ -f "${SCRIPT_DIR}/deploy.sh" ]]; then
  if ask_yes_no "¿Ya creaste tu repositorio vacío y deseas ejecutar ./scripts/deploy.sh ahora?" false; then
    chmod +x "${SCRIPT_DIR}/deploy.sh"
    exec "${SCRIPT_DIR}/deploy.sh"
  fi
fi
