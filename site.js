// Page d'OUGO. Les liens de téléchargement marchent sans ce fichier.
(() => {
  const DEPOT = "janintibo-art/ougo-la-main-docre";
  const EN = document.documentElement.lang === "en", RACINE = new URL(".", document.currentScript.src).href;
  const $ = (s, d = document) => d.querySelector(s);
  const $$ = (s, d = document) => [...d.querySelectorAll(s)];
  const calme = matchMedia("(prefers-reduced-motion: reduce)").matches;

  // --- Le village effacé par le Blanc : on le repeint en passant la main dessus ---
  const toile = $("#blanc"), tableau = $(".tableau"), refaire = $("#refaire"), cx = toile.getContext("2d");
  const page = new Image();
  let L = 0, H = 0, avant = null, touche = false;
  const effacer = () => {   // même cadrage que l'image en couleurs (object-fit: cover)
    L = toile.width = tableau.clientWidth; H = toile.height = tableau.clientHeight;
    const e = Math.max(L / page.naturalWidth, H / page.naturalHeight), l = page.naturalWidth * e, h = page.naturalHeight * e;
    cx.globalCompositeOperation = "source-over";
    cx.drawImage(page, (L - l) / 2, (H - h) / 2, l, h);
    cx.globalCompositeOperation = "destination-out";
    avant = null;
  };
  const rayon = () => Math.max(34, Math.min(L, H) * 0.085);
  const tache = (x, y, r) => {   // une tache de peinture aux bords irréguliers
    cx.beginPath();
    for (let i = 0; i <= 22; i++) {
      const a = (i / 22) * Math.PI * 2, d = r * (0.86 + 0.14 * Math.sin(a * 5 + x) + 0.08 * Math.sin(a * 9 + y));
      cx.lineTo(x + Math.cos(a) * d, y + Math.sin(a) * d);
    }
    cx.fill();
  };
  const main = (x, y, s, t = 0) => {   // l'empreinte de la main d'Ougo
    cx.save(); cx.translate(x, y); cx.rotate(t); cx.lineCap = "round"; cx.lineWidth = s * 0.27;
    for (const [a, l] of [[-2.75, 0.7], [-2.15, 0.95], [-1.65, 1.05], [-1.15, 0.97], [-0.45, 0.74]]) {
      cx.beginPath(); cx.moveTo(0, 0); cx.lineTo(Math.cos(a) * s * l, Math.sin(a) * s * l); cx.stroke();
    }
    cx.beginPath(); cx.arc(0, s * 0.05, s * 0.46, 0, 7); cx.fill(); cx.restore();
  };
  const passer = (x, y) => {
    const r = rayon();
    if (avant) {
      const d = Math.hypot(x - avant.x, y - avant.y), n = Math.ceil(d / (r * 0.35));
      for (let i = 1; i <= n; i++) tache(avant.x + ((x - avant.x) * i) / n, avant.y + ((y - avant.y) * i) / n, r);
    } else tache(x, y, r);
    avant = { x, y };
  };
  const place = (e) => { const b = tableau.getBoundingClientRect(); return [e.clientX - b.left, e.clientY - b.top]; };
  tableau.addEventListener("pointermove", (e) => { touche = true; refaire.hidden = false; passer(...place(e)); });
  tableau.addEventListener("pointerdown", (e) => { touche = true; refaire.hidden = false; const [x, y] = place(e); main(x, y, rayon() * 2.2, (x / L - 0.5) * 0.7); avant = { x, y }; });
  ["pointerleave", "pointerup", "pointercancel"].forEach((n) => tableau.addEventListener(n, () => (avant = null)));
  refaire.addEventListener("click", effacer);
  const debut = () => {   // trois mains se posent seules, pour montrer que ça se peint
    const s = Math.min(L, H) * 0.2;
    [[0.24, 0.42, -0.3], [0.7, 0.36, 0.25], [0.47, 0.72, 0]].forEach(([x, y, t], i) => {
      const poser = () => { if (!touche) main(x * L, y * H, s, t); };
      calme ? poser() : setTimeout(poser, 700 + i * 650);
    });
  };
  page.onload = () => { effacer(); debut(); };
  const debout = matchMedia("(max-aspect-ratio: 1/1)");
  const choisir = () => (page.src = RACINE + (debout.matches ? "img/heros_haut_blanc.webp" : "img/heros_blanc.webp"));
  debout.addEventListener("change", () => { touche = false; choisir(); });
  choisir();
  addEventListener("resize", () => { if (page.naturalWidth && tableau.clientWidth !== L) { effacer(); touche = false; debut(); } });

  // --- Les petites vidéos ne tournent que lorsqu'on les voit ---
  const oeil = new IntersectionObserver((l) => l.forEach(({ target: v, isIntersecting: vu }) => {
    if (!vu) return v.pause();
    if (!v.src) { v.src = v.dataset.src; if (calme) v.controls = true; }
    if (!calme) v.play().catch(() => {});
  }), { threshold: 0.25 });
  $$("video[data-src]").forEach((v) => oeil.observe(v));

  // --- La dernière version, demandée à GitHub à chaque visite ---
  fetch(`https://api.github.com/repos/${DEPOT}/releases/latest`).then((r) => (r.ok ? r.json() : null)).then((v) => {
    if (!v) return;
    v.assets.forEach((f) => {
      const e = $(`[data-taille="${f.name}"]`);
      if (!e) return;
      const ext = f.name.split(".").pop(), mo = Math.round(f.size / 1e6);
      e.textContent = EN ? `.${ext} file, ${mo} MB` : `Fichier .${ext}, ${mo} Mo`;
    });
    const quand = new Date(v.published_at).toLocaleDateString(EN ? "en-US" : "fr-FR", { day: "numeric", month: "long", year: "numeric" });
    const num = v.tag_name.replace(/^v/, "");
    $("#etat").textContent = EN ? `Version ${num}, released on ${quand}.` : `Version ${num}, publiée le ${quand}.`;
  }).catch(() => {});
})();
