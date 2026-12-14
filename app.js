/* =============================================================================
   ARCHIVO: app.js
   PROPÓSITO: Da vida e interactividad a nuestra página pedagógica de Deploy.

   GUÍA PARA NOVATOS SOBRE JAVASCRIPT:
   - "DOM" significa Document Object Model: es la representación del HTML en memoria
     que JavaScript puede leer y modificar (cambiar textos, clases, eventos).
   - "document.querySelector()" busca un elemento del HTML por su id (#) o clase (.).
   - "addEventListener()" escucha acciones del usuario (clics, escritura, etc.).
   - Usamos "textContent" en lugar de "innerHTML" al mostrar texto escrito por el
     usuario para mantener el sitio seguro contra inyecciones de código (XSS).
   ============================================================================= */

"use strict"; // Activa el modo estricto: ayuda a detectar errores comunes más rápido.

/* -----------------------------------------------------------------------------
   UTILIDAD: Copiar texto al portapapeles de forma segura (con respaldo)
   ----------------------------------------------------------------------------- */
async function copyTextToClipboard(text) {
  // Forma moderna (funciona en HTTPS y localhost)
  if (navigator.clipboard && window.isSecureContext) {
    try {
      await navigator.clipboard.writeText(text);
      return true;
    } catch (_err) {
      // Si el navegador bloquea el permiso, continuamos con el método de respaldo
    }
  }

  // Método de respaldo (útil si el novato abre el archivo con file:// en su PC)
  const tempInput = document.createElement("textarea");
  tempInput.value = text;
  tempInput.setAttribute("readonly", "");
  tempInput.style.position = "fixed";
  tempInput.style.opacity = "0";
  document.body.appendChild(tempInput);
  tempInput.select();

  let copied = false;
  try {
    copied = document.execCommand("copy");
  } catch (_err) {
    copied = false;
  }
  document.body.removeChild(tempInput);
  return copied;
}

/* -----------------------------------------------------------------------------
   MÓDULO 1: DETECTOR AUTOMÁTICO DE URL EN VIVO
   Si el estudiante ya publicó esta página en internet (http:// o https://),
   mostramos un banner verde arriba con su dirección real lista para compartir.
   ----------------------------------------------------------------------------- */
function initLiveUrlDetector() {
  const banner = document.querySelector("#live-url-banner");
  const urlDisplay = document.querySelector("#live-current-url");
  const copyBtn = document.querySelector("#copy-live-url-btn");
  const heroAddress = document.querySelector("#hero-address-preview");

  // window.location contiene la dirección actual del navegador
  const protocol = window.location.protocol;
  const hostname = window.location.hostname;
  const fullUrl = window.location.href.split("#")[0]; // Quitamos anclas como #quiz

  // Consideramos que está "en vivo en internet" si usa http/https y NO es localhost
  const isLocalHost =
    hostname === "localhost" ||
    hostname === "127.0.0.1" ||
    hostname === "";

  if ((protocol === "https:" || protocol === "http:") && !isLocalHost) {
    banner.hidden = false;
    urlDisplay.textContent = fullUrl;
    if (heroAddress) {
      heroAddress.textContent = fullUrl;
    }

    copyBtn.addEventListener("click", async () => {
      const ok = await copyTextToClipboard(fullUrl);
      copyBtn.textContent = ok ? "¡URL copiada!" : "Copia manual";
      setTimeout(() => {
        copyBtn.textContent = "Copiar URL";
      }, 2200);
    });
  }
}

/* -----------------------------------------------------------------------------
   MÓDULO 2: MODO CLARO / MODO OSCURO CON MEMORIA (localStorage)
   ----------------------------------------------------------------------------- */
function initThemeToggle() {
  const root = document.documentElement;
  const toggleBtn = document.querySelector("#theme-toggle");
  const themeIcon = document.querySelector("#theme-icon");
  const STORAGE_KEY = "deploy_edu_theme";

  // Detectamos preferencia guardada o la preferencia del sistema operativo
  const savedTheme = localStorage.getItem(STORAGE_KEY);
  const prefersDark =
    window.matchMedia &&
    window.matchMedia("(prefers-color-scheme: dark)").matches;

  function applyTheme(theme) {
    root.setAttribute("data-theme", theme);
    themeIcon.textContent = theme === "dark" ? "☀️" : "🌙";
    toggleBtn.setAttribute(
      "aria-label",
      theme === "dark" ? "Cambiar a modo claro" : "Cambiar a modo oscuro"
    );
  }

  applyTheme(savedTheme || (prefersDark ? "dark" : "light"));

  toggleBtn.addEventListener("click", () => {
    const current = root.getAttribute("data-theme") === "dark" ? "dark" : "light";
    const next = current === "dark" ? "light" : "dark";
    applyTheme(next);
    localStorage.setItem(STORAGE_KEY, next);
  });
}

/* -----------------------------------------------------------------------------
   MÓDULO 3: SIMULADOR INTERACTIVO DEL VIAJE DEL CÓDIGO (PIPELINE)
   Explica cada etapa de un deploy real con texto educativo y salida de consola.
   ----------------------------------------------------------------------------- */
function initDeploySimulator() {
  // Datos pedagógicos de las 5 etapas del despliegue
  const STEPS = [
    {
      title: "Paso 1: Creas tus archivos en tu computadora",
      desc: "Tienes tu carpeta local con index.html, styles.css y app.js. Aquí puedes editar, experimentar y probar cambios sin miedo.",
      tip: "Siempre mantén el archivo principal llamado exactamente index.html en minúsculas y en la raíz.",
      terminal:
        "$ ls\n" +
        "index.html   styles.css   app.js   GUIA-DEPLOY.md   scripts/\n\n" +
        "# Archivos verificados en tu disco local.\n" +
        "# Estado: Solo visible en tu PC."
    },
    {
      title: "Paso 2: Guardas una fotografía de tu proyecto (Git Commit)",
      desc: "Git registra qué archivos cambiaron y guarda una versión etiquetada llamada 'commit'. Así siempre puedes volver atrás si algo falla.",
      tip: "Un commit es como guardar partida en un videojuego: escribe un mensaje breve que explique qué hiciste.",
      terminal:
        "$ git init\n" +
        "$ git add .\n" +
        '$ git commit -m "Mi primer deploy gratis"\n\n' +
        "[main (root-commit) a1b2c3d] Mi primer deploy gratis\n" +
        " 7 files changed, 850 insertions(+)"
    },
    {
      title: "Paso 3: Subes tu código a la nube (Git Push)",
      desc: "Con 'git push', tus archivos viajan de tu computadora hacia tu repositorio gratuito en GitHub.",
      tip: "A partir de este momento tu código ya tiene respaldo en la nube y puede conectarse a servidores gratuitos.",
      terminal:
        "$ git push -u origin main\n" +
        "Enumerating objects: 10, done.\n" +
        "Writing objects: 100% (10/10), 18.4 KiB | 6.1 MiB/s, done.\n" +
        "To https://github.com/tu-usuario/mi-guia-deploy.git\n" +
        " * [new branch] main -> main"
    },
    {
      title: "Paso 4: Infraestructura gratuita publica tu sitio (Build & CDN)",
      desc: "GitHub Pages (o Netlify/Vercel) detecta tus archivos nuevos, les asigna un certificado HTTPS gratuito y los distribuye en servidores rápidos.",
      tip: "Este proceso suele tardar entre 30 y 90 segundos. Cada vez que hagas 'git push', se actualiza solo.",
      terminal:
        "[GitHub Pages] Detectado push en rama 'main'...\n" +
        "[GitHub Pages] Verificando index.html en la raíz... OK\n" +
        "[GitHub Pages] Emitiendo certificado SSL (HTTPS)... OK\n" +
        "[CDN] Replicando archivos estáticos en servidores globales... OK"
    },
    {
      title: "Paso 5: ¡Tu URL pública está lista para ver y compartir!",
      desc: "Ya tienes una dirección real en internet. Puedes abrirla desde tu celular, enviarla por WhatsApp o agregarla a tu currículum.",
      tip: "Prueba tu enlace en una ventana de incógnito para confirmar que cualquier persona puede verlo igual que tú.",
      terminal:
        "===================================================\n" +
        "  ¡DEPLOY COMPLETADO CON ÉXITO!\n" +
        "  URL pública:\n" +
        "  https://tu-usuario.github.io/mi-guia-deploy/\n" +
        "==================================================="
    }
  ];

  const stepItems = Array.from(document.querySelectorAll(".pipeline-step"));
  const titleEl = document.querySelector("#sim-title");
  const descEl = document.querySelector("#sim-desc");
  const tipEl = document.querySelector("#sim-tip-text");
  const terminalEl = document.querySelector("#sim-terminal");
  const statusEl = document.querySelector("#sim-status");
  const playBtn = document.querySelector("#sim-play-btn");
  const resetBtn = document.querySelector("#sim-reset-btn");

  let currentIndex = 0;
  let timerId = null;

  function renderStep(index) {
    currentIndex = index;
    const data = STEPS[index];

    stepItems.forEach((item, idx) => {
      const btn = item.querySelector(".pipeline-btn");
      item.classList.toggle("is-active", idx === index);
      item.classList.toggle("is-done", idx < index);
      if (idx === index) {
        btn.setAttribute("aria-current", "step");
      } else {
        btn.removeAttribute("aria-current");
      }
    });

    titleEl.textContent = data.title;
    descEl.textContent = data.desc;
    tipEl.textContent = data.tip;
    terminalEl.textContent = data.terminal;
    statusEl.textContent = `Etapa ${index + 1} de ${STEPS.length}`;
  }

  function stopAutoPlay() {
    if (timerId !== null) {
      clearInterval(timerId);
      timerId = null;
      playBtn.disabled = false;
      playBtn.textContent = "▶ Simular Deploy completo";
    }
  }

  // Permite hacer clic manualmente en cualquier etapa del diagrama
  stepItems.forEach((item, idx) => {
    item.querySelector(".pipeline-btn").addEventListener("click", () => {
      stopAutoPlay();
      renderStep(idx);
    });
  });

  // Botón de simulación automática paso a paso
  playBtn.addEventListener("click", () => {
    stopAutoPlay();
    playBtn.disabled = true;
    playBtn.textContent = "⏳ Simulando...";
    renderStep(0);

    timerId = setInterval(() => {
      if (currentIndex < STEPS.length - 1) {
        renderStep(currentIndex + 1);
      } else {
        stopAutoPlay();
        statusEl.textContent = "¡Simulación completada! 🎉";
      }
    }, 1800);
  });

  resetBtn.addEventListener("click", () => {
    stopAutoPlay();
    renderStep(0);
    statusEl.textContent = "Listo para comenzar";
  });

  renderStep(0);
}

/* -----------------------------------------------------------------------------
   MÓDULO 4: FILTRO INTERACTIVO DE PLATAFORMAS GRATUITAS
   ----------------------------------------------------------------------------- */
function initPlatformFilter() {
  const filterButtons = Array.from(document.querySelectorAll(".filter-chip"));
  const rows = Array.from(document.querySelectorAll("#platforms-tbody tr"));

  filterButtons.forEach((btn) => {
    btn.addEventListener("click", () => {
      const filter = btn.dataset.filter;

      filterButtons.forEach((b) => b.classList.toggle("is-selected", b === btn));

      rows.forEach((row) => {
        const tags = (row.dataset.tags || "").split(" ");
        const visible = filter === "all" || tags.includes(filter);
        row.hidden = !visible;
      });
    });
  });
}

/* -----------------------------------------------------------------------------
   MÓDULO 5: LABORATORIO DE URL (GENERADOR EN VIVO Y COPIADO)
   Limpia caracteres inválidos y construye la URL exacta de GitHub Pages.
   ----------------------------------------------------------------------------- */
function initUrlLab() {
  const userInput = document.querySelector("#input-username");
  const repoInput = document.querySelector("#input-repo");
  const anatomyUser = document.querySelector("#anatomy-user");
  const anatomyRepo = document.querySelector("#anatomy-repo");
  const gitCmdEl = document.querySelector("#generated-git-cmd");
  const copyUrlBtn = document.querySelector("#copy-generated-url");
  const copyShareBtn = document.querySelector("#copy-share-msg");
  const copyGitBtn = document.querySelector("#copy-git-remote");
  const feedbackEl = document.querySelector("#copy-feedback");

  // Convierte cualquier entrada en un formato válido para URL (slug)
  function sanitizeSlug(value, fallback) {
    const clean = value
      .trim()
      .toLowerCase()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "") // Quita tildes
      .replace(/[^a-z0-9-_]/g, "-")    // Reemplaza espacios/símbolos por guiones
      .replace(/-+/g, "-")             // Evita guiones repetidos
      .replace(/^-|-$/g, "");          // Quita guiones al inicio o final
    return clean || fallback;
  }

  function getCurrentUrls() {
    const user = sanitizeSlug(userInput.value, "tu-usuario");
    const repo = sanitizeSlug(repoInput.value, "mi-guia-deploy");
    const pagesUrl = `https://${user}.github.io/${repo}/`;
    const gitRemote = `git remote add origin https://github.com/${user}/${repo}.git`;
    return { user, repo, pagesUrl, gitRemote };
  }

  function updatePreview() {
    const { user, repo, gitRemote } = getCurrentUrls();
    anatomyUser.textContent = user;
    anatomyRepo.textContent = repo;
    gitCmdEl.textContent = gitRemote;
  }

  function showFeedback(message) {
    feedbackEl.textContent = message;
    clearTimeout(showFeedback._t);
    showFeedback._t = setTimeout(() => {
      feedbackEl.textContent = "";
    }, 2600);
  }

  userInput.addEventListener("input", updatePreview);
  repoInput.addEventListener("input", updatePreview);

  copyUrlBtn.addEventListener("click", async () => {
    const { pagesUrl } = getCurrentUrls();
    const ok = await copyTextToClipboard(pagesUrl);
    showFeedback(ok ? `✅ Copiada: ${pagesUrl}` : "No se pudo copiar automáticamente.");
  });

  copyShareBtn.addEventListener("click", async () => {
    const { pagesUrl } = getCurrentUrls();
    const shareText = `🚀 ¡Acabo de publicar mi página web gratis! Puedes ver mi proyecto aquí: ${pagesUrl}`;
    const ok = await copyTextToClipboard(shareText);
    showFeedback(ok ? "✅ Mensaje listo para pegar en WhatsApp o redes." : "No se pudo copiar.");
  });

  copyGitBtn.addEventListener("click", async () => {
    const { gitRemote } = getCurrentUrls();
    const ok = await copyTextToClipboard(gitRemote);
    copyGitBtn.textContent = ok ? "¡Copiado!" : "Error";
    setTimeout(() => {
      copyGitBtn.textContent = "Copiar comando";
    }, 1800);
  });

  updatePreview();
}

/* -----------------------------------------------------------------------------
   MÓDULO 6: PESTAÑAS DE SCRIPTS (WINDOWS BAT / POWERSHELL / LINUX SH)
   ----------------------------------------------------------------------------- */
function initScriptTabs() {
  const tabButtons = Array.from(document.querySelectorAll(".tab-btn"));
  const tabPanels = Array.from(document.querySelectorAll(".tab-panel"));
  const copyButtons = Array.from(document.querySelectorAll(".copy-code-btn"));

  tabButtons.forEach((btn) => {
    btn.addEventListener("click", () => {
      const targetId = btn.getAttribute("aria-controls");

      tabButtons.forEach((b) => {
        const active = b === btn;
        b.classList.toggle("is-active", active);
        b.setAttribute("aria-selected", String(active));
      });

      tabPanels.forEach((panel) => {
        const isMatch = panel.id === targetId;
        panel.hidden = !isMatch;
        panel.classList.toggle("is-active", isMatch);
      });
    });
  });

  // Botones de copiar comando dentro de cada pestaña
  copyButtons.forEach((btn) => {
    btn.addEventListener("click", async () => {
      const codeEl = document.getElementById(btn.dataset.target);
      if (!codeEl) return;
      const ok = await copyTextToClipboard(codeEl.textContent.trim());
      btn.textContent = ok ? "¡Copiado!" : "Manual";
      setTimeout(() => {
        btn.textContent = "Copiar";
      }, 1800);
    });
  });
}

/* -----------------------------------------------------------------------------
   MÓDULO 7: CHECKLIST INTERACTIVO CON PERSISTENCIA EN localStorage
   ----------------------------------------------------------------------------- */
function initChecklist() {
  const STORAGE_KEY = "deploy_edu_checklist_v1";
  const checkboxes = Array.from(
    document.querySelectorAll('#checklist-items input[type="checkbox"]')
  );
  const progressLabel = document.querySelector("#progress-label");
  const progressBar = document.querySelector("#progress-bar");
  const progressFill = document.querySelector("#progress-fill");
  const resetBtn = document.querySelector("#reset-checklist-btn");

  // Cargamos estado guardado anteriormente (si existe)
  let savedState = {};
  try {
    savedState = JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}");
  } catch (_err) {
    savedState = {};
  }

  function updateProgress() {
    const total = checkboxes.length;
    let completed = 0;

    checkboxes.forEach((cb) => {
      const label = cb.closest("label");
      if (cb.checked) {
        completed += 1;
        label.classList.add("is-checked");
      } else {
        label.classList.remove("is-checked");
      }
      savedState[cb.dataset.checkId] = cb.checked;
    });

    const percent = Math.round((completed / total) * 100);
    progressFill.style.width = `${percent}%`;
    progressBar.setAttribute("aria-valuenow", String(percent));

    if (completed === total) {
      progressLabel.textContent = `🎉 ¡Felicidades! Completaste los ${total} pasos (100%)`;
    } else {
      progressLabel.textContent = `Progreso: ${completed} de ${total} pasos completados (${percent}%)`;
    }

    localStorage.setItem(STORAGE_KEY, JSON.stringify(savedState));
  }

  // Restauramos checkboxes guardados
  checkboxes.forEach((cb) => {
    cb.checked = Boolean(savedState[cb.dataset.checkId]);
    cb.addEventListener("change", updateProgress);
  });

  resetBtn.addEventListener("click", () => {
    checkboxes.forEach((cb) => {
      cb.checked = false;
    });
    updateProgress();
  });

  updateProgress();
}

/* -----------------------------------------------------------------------------
   MÓDULO 8: MINI QUIZ INTERACTIVO CON RETROALIMENTACIÓN PEDAGÓGICA
   ----------------------------------------------------------------------------- */
function initQuiz() {
  const EXPLANATIONS = [
    "Correcto: los servidores web buscan por defecto el archivo 'index.html' en la carpeta raíz.",
    "Correcto: las rutas 'file:///' solo apuntan a tu computadora. Para compartir necesitas subirlo a un servidor con URL https://.",
    "Correcto: obtienes alojamiento gratuito 24/7, dirección web compartible y certificado HTTPS automático."
  ];

  const cards = Array.from(document.querySelectorAll(".quiz-card"));

  cards.forEach((card, cardIdx) => {
    const correctChoice = card.dataset.correct;
    const options = Array.from(card.querySelectorAll(".quiz-opt"));
    const feedback = card.querySelector(".quiz-feedback");

    options.forEach((opt) => {
      opt.addEventListener("click", () => {
        const chosen = opt.dataset.choice;
        options.forEach((o) => o.classList.remove("is-correct", "is-wrong"));

        if (chosen === correctChoice) {
          opt.classList.add("is-correct");
          feedback.textContent = `✅ ${EXPLANATIONS[cardIdx]}`;
        } else {
          opt.classList.add("is-wrong");
          feedback.textContent = "❌ Casi. Intenta otra opción pensando en cómo funcionan los servidores web.";
        }
      });
    });
  });
}

/* -----------------------------------------------------------------------------
   PUNTO DE ENTRADA: Ejecutamos todos los módulos cuando el DOM está listo
   ----------------------------------------------------------------------------- */
document.addEventListener("DOMContentLoaded", () => {
  initLiveUrlDetector();
  initThemeToggle();
  initDeploySimulator();
  initPlatformFilter();
  initUrlLab();
  initScriptTabs();
  initChecklist();
  initQuiz();
});
