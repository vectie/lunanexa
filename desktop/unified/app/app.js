(() => {
  const DEFAULT_ORIGIN = "https://suanli.kechuangfuwu.com:8443";
  const STORAGE_ORIGIN = "lunanexa.cluster.origin";
  const STORAGE_TAB = "lunanexa.active.tab";

  const ROUTES = {
    user: "/user/",
    mana: "/mana/",
    docs: "/docs/",
  };

  let origin = (localStorage.getItem(STORAGE_ORIGIN) || DEFAULT_ORIGIN).replace(/\/+$/, "");
  let activeTab = localStorage.getItem(STORAGE_TAB);
  if (!ROUTES[activeTab]) activeTab = "user";

  const loaded = { user: false, mana: false, docs: false };
  const tabs = Array.from(document.querySelectorAll(".nx-tab"));
  const frames = {
    user: document.getElementById("frame-user"),
    mana: document.getElementById("frame-mana"),
    docs: document.getElementById("frame-docs"),
  };

  const dotEl = document.getElementById("nx-dot");
  const originLabelEl = document.getElementById("nx-origin-label");
  const reloadBtn = document.getElementById("nx-reload");
  const externalBtn = document.getElementById("nx-external");
  const settingsBtn = document.getElementById("nx-settings-btn");
  const settingsEl = document.getElementById("nx-settings");
  const originInput = document.getElementById("nx-origin-input");
  const saveOriginBtn = document.getElementById("nx-save-origin");
  const resetOriginBtn = document.getElementById("nx-reset-origin");

  function tabUrl(tab) {
    return origin + ROUTES[tab];
  }

  function updateOriginLabel() {
    try {
      const u = new URL(origin);
      originLabelEl.textContent = u.host;
    } catch (_) {
      originLabelEl.textContent = origin;
    }
    originInput.value = origin;
  }

  async function probeCluster() {
    dotEl.classList.remove("ok", "err");
    try {
      await fetch(origin + "/docs/", { method: "HEAD", mode: "no-cors", cache: "no-store" });
      dotEl.classList.add("ok");
    } catch (_) {
      dotEl.classList.add("err");
    }
  }

  function selectTab(tab, forceReload = false) {
    if (!ROUTES[tab]) return;
    activeTab = tab;
    localStorage.setItem(STORAGE_TAB, tab);
    for (const btn of tabs) {
      const isCurrent = btn.dataset.tab === tab;
      btn.classList.toggle("active", isCurrent);
      btn.setAttribute("aria-selected", isCurrent ? "true" : "false");
    }
    for (const key of Object.keys(frames)) {
      frames[key].classList.toggle("active", key === tab);
    }
    if (!loaded[tab] || forceReload) {
      loaded[tab] = true;
      frames[tab].src = tabUrl(tab);
    }
  }

  for (const btn of tabs) {
    btn.addEventListener("click", () => selectTab(btn.dataset.tab));
  }

  reloadBtn.addEventListener("click", () => {
    selectTab(activeTab, true);
    probeCluster();
  });

  externalBtn.addEventListener("click", () => {
    const url = tabUrl(activeTab);
    if (window.lepusa && typeof window.lepusa.invoke === "function") {
      window.lepusa.invoke("opener.openUrl", { url }).catch(() => window.open(url, "_blank"));
    } else {
      window.open(url, "_blank");
    }
  });

  settingsBtn.addEventListener("click", () => {
    settingsEl.hidden = !settingsEl.hidden;
    if (!settingsEl.hidden) originInput.focus();
  });

  function applyOrigin(next) {
    const clean = (next || DEFAULT_ORIGIN).trim().replace(/\/+$/, "");
    if (!clean.startsWith("http://") && !clean.startsWith("https://")) return;
    origin = clean;
    localStorage.setItem(STORAGE_ORIGIN, origin);
    loaded.user = false;
    loaded.mana = false;
    loaded.docs = false;
    updateOriginLabel();
    settingsEl.hidden = true;
    selectTab(activeTab, true);
    probeCluster();
  }

  saveOriginBtn.addEventListener("click", () => applyOrigin(originInput.value));
  resetOriginBtn.addEventListener("click", () => applyOrigin(DEFAULT_ORIGIN));
  originInput.addEventListener("keydown", (e) => {
    if (e.key === "Enter") applyOrigin(originInput.value);
    if (e.key === "Escape") settingsEl.hidden = true;
  });

  window.addEventListener("keydown", (e) => {
    if (!(e.metaKey || e.ctrlKey)) return;
    if (e.key === "1") { e.preventDefault(); selectTab("user"); }
    else if (e.key === "2") { e.preventDefault(); selectTab("mana"); }
    else if (e.key === "3") { e.preventDefault(); selectTab("docs"); }
    else if (e.key === "r" || e.key === "R") { e.preventDefault(); selectTab(activeTab, true); }
  });

  updateOriginLabel();
  selectTab(activeTab);
  probeCluster();
})();
