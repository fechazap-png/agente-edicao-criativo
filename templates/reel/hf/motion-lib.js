/* motion-lib.js · GSAP 3 (timeline pausada, seek-safe). Todas as funções recebem a timeline `tl` e o tempo `t` em segundos.
   Origem: anúncio "Paradoxo do empreendedor moderno" (frames em referencias/anuncio-lucas-felix-paradoxo/). */
(function () {
  const ML = (window.ML = {});
  const $ = (s, r) => (typeof s === "string" ? (r || document).querySelector(s) : s);
  const NS = "http://www.w3.org/2000/svg";
  const mk = (tag, cls, parent, css) => { const e = document.createElement(tag); if (cls) e.className = cls; if (css) Object.assign(e.style, css); if (parent) parent.appendChild(e); return e; };

  /* filtro de borrão direcional (o "smear" vertical que vira faixas). Chame uma vez. */
  ML.install = function (root) {
    root.insertAdjacentHTML("beforeend",
      '<svg width="0" height="0" style="position:absolute"><filter id="ml-smearY" x="-5%" y="-40%" width="110%" height="180%"><feGaussianBlur id="ml-smearY-b" stdDeviation="0 0"/></filter>' +
      '<filter id="ml-smearX" x="-40%" y="-5%" width="180%" height="110%"><feGaussianBlur id="ml-smearX-b" stdDeviation="0 0"/></filter></svg>');
  };

  /* ---------- LEGENDA ---------- */
  /* texto com *destaque*: "Antes você tinha um *chefe*," → devolve os spans de palavra (destaque ganha .acc) */
  ML.cap = function (el, text) {
    el = $(el); el.innerHTML = "";
    const words = [];
    text.split(/(\*[^*]+\*)/).filter(Boolean).forEach((seg) => {
      const acc = seg[0] === "*";
      (acc ? seg.slice(1, -1) : seg).split(/\s+/).filter(Boolean).forEach((w) => {
        const s = mk("span", "w" + (acc ? " acc" : ""), el); s.textContent = w; words.push(s);
      });
    });
    return words;
  };
  /* entra palavra a palavra saindo do desfoque. times = array de segundos (ex.: de words.js) ou {t, step} */
  ML.wordsIn = function (tl, words, when, opt) {
    opt = opt || {};
    words.forEach((w, i) => {
      const at = Array.isArray(when) ? when[i] : when + i * (opt.step || 0.18);
      tl.fromTo(w, { opacity: 0, y: opt.y || 20, filter: "blur(12px)" }, { opacity: 1, y: 0, filter: "blur(0px)", duration: opt.dur || 0.3, ease: "power3.out" }, at);
    });
  };
  /* sai palavra a palavra subindo e apagando (nunca corta seco) */
  ML.wordsOut = function (tl, words, t, opt) {
    opt = opt || {};
    words.forEach((w, i) => tl.to(w, { opacity: 0, y: -(opt.y || 18), filter: "blur(8px)", duration: 0.2, ease: "power2.in" }, t + i * (opt.step || 0.03)));
  };

  /* ---------- TRANSIÇÃO ---------- */
  /* troca por borrão: a cena estica em faixas (scaleY + blur só no eixo Y), apaga, e fica ~0,1 s de branco antes da próxima.
     dir "y" (faixas verticais, o padrão do anúncio) ou "x" (riscos horizontais). */
  ML.smearOut = function (tl, scene, t, opt) {
    opt = opt || {}; scene = $(scene);
    const dur = opt.dur || 0.24, dir = opt.dir || "y", amt = opt.amt || 46;
    const bid = "#ml-smear" + dir.toUpperCase() + "-b";
    tl.set(scene, { filter: "url(#ml-smear" + dir.toUpperCase() + ")" }, t);
    tl.fromTo(bid, { attr: { stdDeviation: "0 0" } }, { attr: { stdDeviation: dir === "y" ? "0 " + amt : amt + " 0" }, duration: dur, ease: "power2.in" }, t);
    tl.to(scene, dir === "y" ? { scaleY: 1.28, opacity: 0, duration: dur, ease: "power2.in" } : { scaleX: 1.28, opacity: 0, duration: dur, ease: "power2.in" }, t);
    tl.set(scene, { visibility: "hidden", filter: "none", scaleX: 1, scaleY: 1, opacity: 1 }, t + dur + 0.001);
  };
  ML.show = function (tl, scene, t) { tl.set($(scene), { visibility: "visible" }, t); };

  /* câmera/mundo: cenas empilhadas em vertical dentro de `world`; o fundo sobe e a cena seguinte desce (o pedido do dono).
     tone: cor de fundo da nova cena (leve mudança de tom) */
  ML.camTo = function (tl, world, y, t, opt) {
    opt = opt || {}; const dur = opt.dur || 0.7;
    tl.to($(world), { y: -y, duration: dur, ease: "expo.inOut" }, t);
    if (opt.tone) tl.to(opt.root || $(world).parentNode, { backgroundColor: opt.tone, duration: dur, ease: "power2.inOut" }, t);
  };

  /* ---------- COMPONENTES ---------- */
  ML.pill = function (parent, text, kind, x, y) { const p = mk("span", "ml-pill " + (kind || "g"), $(parent), { left: x + "px", top: y + "px" }); p.textContent = text; return p; };
  ML.pillPop = function (tl, p, t) { tl.fromTo(p, { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.35, ease: "back.out(1.6)", transformOrigin: "50% 50%" }, t); };

  /* grade de checks (calendário): cols x rows, começa em (x,y), célula `s` px */
  ML.checkGrid = function (parent, x, y, o) {
    o = o || {}; const cols = o.cols || 7, rows = o.rows || 4, s = o.s || 104, gap = o.gap || 20, cells = [];
    for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
      const e = mk("div", "ml-chk", $(parent), { left: x + c * (s + gap) + "px", top: y + r * (s + gap) + "px", width: s + "px", height: s + "px" });
      e.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>';
      cells.push(e);
    } return cells;
  };
  ML.checkFill = function (tl, cells, t, o) {
    o = o || {};
    cells.forEach((e, i) => {
      const at = t + i * (o.each || 0.05);
      tl.to(e, { backgroundColor: getComputedStyle(e.closest(".ml-root")).getPropertyValue("--ml-fill").trim() || getComputedStyle(e.closest(".ml-root")).getPropertyValue("--ml-acc").trim() || "#2AB24B", opacity: 1, duration: 0.18, ease: "power2.out" }, at);
      tl.fromTo(e.firstChild, { opacity: 0, scale: 0.4 }, { opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2)", transformOrigin: "50% 50%" }, at + 0.04);
    });
  };

  /* hexágono numerado (fantasma tracejado → preenchido com pop) + rótulo */
  ML.hex = function (parent, n, label, x, y) {
    const w = mk("div", "ml-hexwrap", $(parent), { left: x + "px", top: y + "px" });
    const P = "95,8 175,52 175,138 95,182 15,138 15,52";
    w.innerHTML = '<svg viewBox="0 0 190 190"><g class="gh"><polygon points="' + P + '" fill="none" stroke="var(--ml-mute)" stroke-width="3" stroke-dasharray="9 9" stroke-linejoin="round"/>' +
      '<text x="95" y="112" text-anchor="middle" font-size="64" font-weight="700" fill="var(--ml-mute)" font-family="MLSans">' + n + '</text></g>' +
      '<g class="fl" opacity="0"><polygon points="' + P + '" fill="var(--ml-acc)" stroke="var(--ml-ink)" stroke-width="3" stroke-linejoin="round"/>' +
      '<circle cx="95" cy="95" r="34" fill="none" stroke="var(--ml-acc-ink)" stroke-width="4"/><path d="M80 96l11 11 20-22" fill="none" stroke="var(--ml-acc-ink)" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></g></svg>' +
      '<div class="ml-lab">' + label + '</div>';
    return w;
  };
  ML.hexFill = function (tl, w, t) {
    const gh = w.querySelector(".gh"), fl = w.querySelector(".fl");
    tl.to(gh, { opacity: 0, duration: 0.15 }, t);
    tl.fromTo(fl, { opacity: 0, scale: 0.55 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.8)", transformOrigin: "95px 95px" }, t);
  };

  /* contador */
  ML.counter = function (tl, el, from, to, t, dur) {
    el = $(el); const o = { v: from };
    tl.fromTo(o, { v: from }, { v: to, duration: dur || 0.8, ease: "power2.out", onUpdate: () => (el.textContent = Math.round(o.v)) }, t);
  };

  /* CTA: botão + anel que pulsa + cursor que desce e clica */
  ML.cta = function (parent, text, y) {
    const r = mk("div", "ml-ring", $(parent), { top: y - 35 + "px" });
    const b = mk("div", "ml-btn", $(parent), { top: y + "px" }); b.textContent = text;
    const c = mk("div", "ml-cur", $(parent), { left: "620px", top: y + 190 + "px", opacity: 0 });
    c.innerHTML = '<svg viewBox="0 0 24 24"><path d="M4 2l15 10-6.5 1.4L9 20z" fill="#101813" stroke="#fff" stroke-width="1.5" stroke-linejoin="round"/></svg>';
    return { btn: b, ring: r, cur: c, y };
  };
  ML.ctaClick = function (tl, k, t) {
    tl.fromTo(k.btn, { opacity: 0, scale: 0.85 }, { opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.5)" }, t);
    tl.fromTo(k.cur, { opacity: 0, x: 40, y: 80 }, { opacity: 1, x: -60, y: -75, duration: 0.55, ease: "power3.out" }, t + 0.3);   // chega e PARA antes de agir
    tl.to(k.btn, { scale: 0.94, duration: 0.09, ease: "power2.in" }, t + 1.0);                                                       // aperta 3 quadros
    tl.to(k.btn, { scale: 1, duration: 0.2, ease: "back.out(2)" }, t + 1.09);
    for (let i = 0; i < 2; i++) tl.fromTo(k.ring, { opacity: 0.9, scale: 0.92 }, { opacity: 0, scale: 1.18, duration: 0.7, ease: "power2.out", immediateRender: false }, t + 1.0 + i * 0.5);   // immediateRender:false: sem isso o anel aparece desde o início da timeline
  };

  /* fundo vivo: halos borrados + arcos finos que derivam devagar */
  ML.bg = function (parent, tl, dur) {
    parent = $(parent);
    [[-120, -80, 520], [660, 1500, 560]].forEach(([x, y, d], i) => {
      const h = mk("div", "ml-halo", parent, { left: x + "px", top: y + "px", width: d + "px", height: d + "px" });
      tl.fromTo(h, { x: 0, y: 0 }, { x: i ? -50 : 50, y: i ? -40 : 40, duration: dur, ease: "none" }, 0);
    });
    [[680, 1380, 460], [-250, 130, 360]].forEach(([x, y, d], i) => {
      const a = mk("div", "ml-arc", parent, { left: x + "px", top: y + "px", width: d + "px", height: d + "px" });
      tl.fromTo(a, { rotation: 0 }, { rotation: i ? -35 : 35, duration: dur, ease: "none" }, 0);
    });
  };
})();
