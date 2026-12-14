# 🚀 DeployGratis.edu — Página Pedagógica de Deploy en Infraestructura Gratuita

Proyecto educativo creado con **HTML, CSS y JavaScript puro** (sin frameworks ni dependencias externas) para enseñar a principiantes qué es hacer **deploy**, cómo funciona la infraestructura gratuita en la nube y cómo obtener una **URL pública** para ver y compartir su proyecto.

## ✨ ¿Qué incluye este proyecto?

- **[index.html](./index.html)**, **[styles.css](./styles.css)** y **[app.js](./app.js)**: Página web interactiva y comentada para novatos con:
  - Simulador paso a paso del viaje del código (`Local → Git Commit → Git Push → Build/CDN → URL Pública`).
  - Comparativa filtrable de servicios gratuitos (GitHub Pages, Netlify, Vercel, Cloudflare Pages).
  - Generador en vivo de tu futura URL con anatomía por colores y mensaje listo para compartir.
  - Detector automático: cuando la página ya está publicada en internet, muestra un banner con su URL real lista para copiar.
  - Checklist con progreso guardado en `localStorage`, pestañas de scripts por sistema operativo, FAQ y mini quiz.
- **[GUIA-DEPLOY.md](./GUIA-DEPLOY.md)**: Guía completa y amigable en Markdown para publicar gratis paso a paso y resolver errores comunes.
- **Scripts de despliegue comentados para novatos (`scripts/`)**:
  - `scripts/deploy.bat` — Windows (Símbolo del Sistema / doble clic)
  - `scripts/deploy.ps1` — Windows PowerShell
  - `scripts/deploy.sh` — Linux y macOS (Bash)

## ⚡ Inicio rápido

1. **Ver la página en tu computadora:** haz doble clic en `index.html` o ejecuta el script de tu sistema y elige la opción **`1` (Vista previa local)**.
2. **Publicar gratis y obtener tu URL pública:** sigue [GUIA-DEPLOY.md](./GUIA-DEPLOY.md) o ejecuta:
   - **Windows (CMD):** `scripts\deploy.bat`
   - **Windows (PowerShell):** `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1`
   - **Linux / macOS:** `chmod +x scripts/deploy.sh && ./scripts/deploy.sh`
