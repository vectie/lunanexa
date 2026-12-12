(() => {
  "use strict";

  const scriptSource = document.currentScript?.src;
  const scriptUrl = scriptSource ? new URL(scriptSource) : null;
  const releaseAssets = scriptUrl && scriptUrl.origin === window.location.origin &&
    /\/releases\/[a-f0-9]{64}\/app\.js$/.test(scriptUrl.pathname)
    ? new URL("./", scriptUrl)
    : null;
  const assetUrl = (path) => releaseAssets ? new URL(path, releaseAssets).href : path;

  const expectedContract = "moonbook.repository-coursebook.v1";
  const expectedEvidenceContract = "moonbook.repository-coursebook-evidence.v1";
  const askEnabled = document.documentElement.dataset.coursebookAsk === "enabled";
  const state = {
    book: null,
    evidence: null,
    page: null,
    pageById: new Map(),
    groupById: new Map(),
    sourceById: new Map(),
    petPending: false,
    advancedVisible: false,
    locale: "zh-CN",
    localization: null,
  };

  const localeStorageKey = "lunanexa.locale";
  // The source book keeps its lesson order for the slide deck. Readers enter
  // through their task, with previous/next links confined to the same area.
  const areas = [
    { key: "guide_area", title: "User guide", start: "client-api", groups: ["quickstart", "tutorials", "overview", "roadmap"] },
    { key: "operator_area", title: "Operations", start: "operator-console", groups: ["operator-start", "operations", "deployment", "troubleshooting", "reference", "concepts", "advanced"] },
    { key: "course_area", title: "Courses", start: "ai-course-map", groups: [] },
  ];
  let lectureController;

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
  const clear = (node) => { while (node.firstChild) node.firstChild.remove(); };
  const text = (value) => String(value ?? "");
  const array = (value) => Array.isArray(value) ? value : [];
  const element = (tag, options = {}) => {
    const node = document.createElement(tag);
    if (options.className) node.className = options.className;
    if (options.text !== undefined) node.textContent = text(options.text);
    if (options.attrs) {
      for (const [name, value] of Object.entries(options.attrs)) {
        if (value !== undefined && value !== null) node.setAttribute(name, text(value));
      }
    }
    return node;
  };

  function slug(value) {
    const normalized = text(value).normalize("NFKC").toLowerCase()
      .replace(/[^\p{L}\p{N}]+/gu, "-").replace(/^-+|-+$/g, "");
    return normalized || "section";
  }

  function boundedId(value) {
    return /^[a-z0-9][a-z0-9-]{0,79}$/.test(text(value));
  }

  function safeImagePath(value) {
    return /^\.\/images\/[A-Za-z0-9][A-Za-z0-9._/-]*$/.test(text(value)) && !text(value).includes("..") && !text(value).includes("//");
  }

  function assertBook(book) {
    if (!book || book.contract_version !== expectedContract) throw new Error("Unsupported coursebook contract.");
    if (!book.project || !text(book.project.name).trim()) throw new Error("Project metadata is incomplete.");
    if (!array(book.navigation).length || !array(book.pages).length) throw new Error("The coursebook has no navigation or pages.");
    const pageIds = new Set();
    for (const page of book.pages) {
      if (!boundedId(page.id) || pageIds.has(page.id)) throw new Error("Page ids must be unique lowercase slugs.");
      if (!text(page.title).trim() || !array(page.blocks)) throw new Error(`Page ${page.id} is incomplete.`);
      if (page.visibility !== undefined && page.visibility !== "advanced") throw new Error(`Page ${page.id} has an unsupported visibility.`);
      for (const block of page.blocks) {
        if (block.visibility !== undefined && block.visibility !== "advanced") throw new Error(`Page ${page.id} has a block with unsupported visibility.`);
        if (block.kind === "image" && (!safeImagePath(block.src) || !text(block.alt).trim())) throw new Error(`Page ${page.id} has an unsafe image.`);
      }
      pageIds.add(page.id);
    }
    const navIds = [];
    const groupIds = new Set();
    for (const group of book.navigation) {
      if (!boundedId(group.id) || groupIds.has(group.id)) throw new Error("Navigation group ids must be unique lowercase slugs.");
      if (group.visibility !== undefined && group.visibility !== "advanced") throw new Error(`Navigation group ${group.id} has an unsupported visibility.`);
      groupIds.add(group.id);
      for (const id of array(group.page_ids)) {
        if (!pageIds.has(id)) throw new Error(`Navigation references missing page ${id}.`);
        navIds.push(id);
      }
    }
    if (navIds.length !== pageIds.size || new Set(navIds).size !== pageIds.size) {
      throw new Error("Every page must appear exactly once in navigation.");
    }
  }

  function assertLocalization(localization, book) {
    if (!localization) return;
    if (localization.contract_version !== "moonbook.repository-coursebook-locale.v1" || localization.locale !== "zh-CN") {
      throw new Error("Unsupported coursebook localization contract.");
    }
    const pageById = new Map(book.pages.map((page) => [page.id, page]));
    const localizedIds = Object.keys(localization.pages || {});
    if (localizedIds.length !== book.pages.length) throw new Error("Localization must cover every coursebook page.");
    for (const [id, overlay] of Object.entries(localization.pages || {})) {
      const page = pageById.get(id);
      if (!page) throw new Error(`Localization references missing page ${id}.`);
      if (overlay.blocks && overlay.blocks.length !== page.blocks.length) throw new Error(`Localization block count differs for page ${id}.`);
      for (let index = 0; index < (overlay.blocks || []).length; index += 1) {
        if (overlay.blocks[index]?.kind && overlay.blocks[index].kind !== page.blocks[index]?.kind) throw new Error(`Localization block kind differs for page ${id}.`);
        if (Object.prototype.hasOwnProperty.call(overlay.blocks[index] || {}, "code")) throw new Error(`Localization may not replace code on page ${id}.`);
      }
    }
  }

  function preferredLocale() {
    try { return localStorage.getItem(localeStorageKey) === "en" ? "en" : "zh-CN"; } catch { return "zh-CN"; }
  }

  function persistLocale(locale) {
    try { localStorage.setItem(localeStorageKey, locale); } catch { /* Browser storage is optional. */ }
  }

  function t(key, fallback) {
    return state.locale === "zh-CN" ? text(state.localization?.ui?.[key] ?? fallback) : fallback;
  }

  function mergeLocalized(base, overlay) {
    if (overlay === undefined || overlay === null) return base;
    if (Array.isArray(base) && Array.isArray(overlay)) return base.map((item, index) => mergeLocalized(item, overlay[index]));
    if (base && typeof base === "object" && !Array.isArray(base) && typeof overlay === "object" && !Array.isArray(overlay)) {
      const result = { ...base };
      for (const [key, value] of Object.entries(overlay)) result[key] = mergeLocalized(base[key], value);
      return result;
    }
    return overlay;
  }

  function pageData(pageOrId) {
    const page = typeof pageOrId === "string" ? state.pageById.get(pageOrId) : pageOrId;
    if (!page || state.locale !== "zh-CN") return page;
    return mergeLocalized(page, state.localization?.pages?.[page.id]);
  }

  function groupLabel(group) {
    if (state.locale !== "zh-CN") return group?.label || "Coursebook";
    return text(state.localization?.navigation?.[group?.id] || group?.label || "Coursebook");
  }

  async function loadJson(path, required) {
    const response = await fetch(assetUrl(path), {
      headers: { Accept: "application/json" },
      cache: releaseAssets ? "default" : "no-store",
    });
    if (!response.ok) {
      if (!required && response.status === 404) return null;
      throw new Error(`Unable to load ${path}.`);
    }
    return response.json();
  }

  async function loadCoursebook() {
    const [book, evidence, localization] = await Promise.all([
      loadJson("./coursebook.json", true),
      loadJson("./coursebook-evidence.json", false),
      loadJson("./coursebook.zh-CN.json", false),
    ]);
    assertBook(book);
    assertLocalization(localization, book);
    if (evidence && evidence.contract_version !== expectedEvidenceContract) {
      throw new Error("Unsupported coursebook evidence contract.");
    }
    state.book = book;
    state.evidence = evidence;
    state.localization = localization;
    state.locale = localization && preferredLocale() === "zh-CN" ? "zh-CN" : "en";
    state.pageById = new Map(book.pages.map((page) => [page.id, page]));
    state.groupById = new Map(book.navigation.map((group) => [group.id, group]));
    const lessons = areas.find(area => area.key === "course_area");
    lessons.groups = book.navigation.filter(group => group.id.startsWith("ai-")).map(group => group.id);
    state.sourceById = new Map(array(evidence?.sources).map((source) => [source.id, source]));
  }

  function pageHref(pageId, sectionId = "") {
    const url = new URL(window.location.href);
    url.searchParams.set("page", pageId);
    url.searchParams.delete("slide");
    if (state.advancedVisible) url.searchParams.set("view", "advanced");
    else url.searchParams.delete("view");
    url.hash = sectionId ? `#${encodeURIComponent(sectionId)}` : "";
    return `${url.pathname}${url.search}${url.hash}`;
  }

  function sectionIdFromHash(hash) {
    try { return decodeURIComponent(hash.slice(1)); }
    catch { return ""; }
  }

  function requestedPageId() {
    const url = new URL(window.location.href);
    const candidate = url.searchParams.get("page") ||
      (url.searchParams.get("view") === "lecture" ? "ai-start" : "client-api");
    const alias=state.book.page_aliases?.[candidate];
    const routed=alias?(state.book.concept_pages?.[sectionIdFromHash(url.hash)]||alias):candidate;
    const page = state.pageById.get(routed);
    if(alias&&page){url.searchParams.set("page",page.id);history.replaceState({},"",url);}
    state.advancedVisible = url.searchParams.get("view") === "advanced" || page?.visibility === "advanced";
    return page?.id || "client-api";
  }

  const isAdvanced = (value) => value?.visibility === "advanced";
  const pageIsVisible = (page) => Boolean(page) && (state.advancedVisible || !isAdvanced(page));
  const blockIsVisible = (block) => state.advancedVisible || !isAdvanced(block);
  function currentArea() {
    return areas.find(area => area.groups.includes(state.page.group_id));
  }

  function visibleGroups() {
    return currentArea().groups.map(id => state.groupById.get(id)).filter(group =>
      (state.advancedVisible || !isAdvanced(group)) && group.page_ids.some(id => pageIsVisible(state.pageById.get(id)))
    );
  }

  function currentGroup(page) {
    return state.groupById.get(page.group_id) || state.book.navigation.find((group) => array(group.page_ids).includes(page.id));
  }

  function makePageLink(pageId, label, { className = "", sectionId = "" } = {}) {
    const link = element("a", { className, text: label, attrs: { href: pageHref(pageId, sectionId) } });
    link.addEventListener("click", (event) => {
      if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      const clientSwitch = link.parentElement?.classList.contains("client-nav");
      navigate(pageId, { sectionId });
      if (clientSwitch) $(".client-nav [aria-current]")?.focus({ preventScroll: true });
    });
    return link;
  }

  function renderChrome() {
    const project = state.book.project;
    document.documentElement.lang = state.locale;
    document.title = `${project.name} · ${t("coursebook", "Coursebook")}`;
    $("[data-project-mark]").textContent = text(project.short_name || project.name.slice(0, 2)).slice(0, 3).toUpperCase();
    $("[data-project-name]").textContent = project.name;
    $("[data-skip-label]").textContent = t("skip_to_content", "Skip to content");
    $("[data-brand-home]").setAttribute("aria-label", t("coursebook_home", "Documentation home"));
    $("[data-product-nav]").setAttribute("aria-label", t("coursebook_sections", "Documentation sections"));
    $("[data-sidebar]").setAttribute("aria-label", t("coursebook_navigation", "Coursebook navigation"));
    $("[data-pet-name]").textContent = t("pet_name", `${project.name} guide`).replace("{project}", project.name);
    $("[data-locale-select]").value = state.locale;
    $("[data-language-label]").textContent = t("language", "Language");
    $("[data-locale-select]").setAttribute("aria-label", t("language", "Language"));
    $("[data-search-label]").textContent = t("search", "Search");
    $("[data-open-search]").setAttribute("aria-label", t("search", "Search"));
    $("[data-ask-label]").textContent = t("ask_guide", "Ask guide");
    $("[data-open-pet]").setAttribute("aria-label", t("ask_guide", "Ask guide"));
    $("[data-menu-label]").textContent = t("menu", "Menu");
    $("[data-toc-label]").textContent = t("on_this_page", "On this page");
    $("[data-search-title]").textContent = t("search", "Search");
    $("[data-close-search]").textContent = t("close", "Close");
    $("[data-close-search]").setAttribute("aria-label", t("close_search", "Close search"));
    $("[data-search-field-label]").textContent = t("search_coursebook", "Search the coursebook");
    $("[data-search-input]").placeholder = t("search_placeholder", "Try “node enrollment” or an error code");
    $("[data-source-summary]").textContent = t("sources_freshness", "Sources and freshness");
    $("[data-pet-subtitle]").textContent = t("pet_subtitle", "Read-only coursebook assistant");
    $("[data-close-pet-label]").textContent = t("close", "Close");
    $("[data-close-pet]").setAttribute("aria-label", t("close_assistant", "Close assistant"));
    $("[data-pet-boundary]").textContent = t("pet_boundary", "Answers from this published coursebook · No commands are executed");
    $("[data-pet-question-label]").textContent = t("pet_question_label", "Ask about features, architecture, usage, or debugging");
    $("[data-pet-input]").placeholder = t("pet_placeholder", "How does a request reach a model runtime?");
    $("[data-pet-submit-label]").textContent = t("ask", "Ask");
    $("[data-loading-label]").textContent = t("loading", "Loading the coursebook…");
    $("[data-error-title]").textContent = t("load_error", "The coursebook could not be loaded.");
    const advancedMeta = $("[data-advanced-meta]");
    advancedMeta.hidden = !state.advancedVisible;
    const freshness = $("[data-freshness]");
    freshness.textContent = text(project.freshness || "draft");
    freshness.dataset.tone = text(project.freshness || "draft");
    $("[data-revision]").textContent = project.revision
      ? `${t("revision", "Revision")} ${project.revision}`
      : t("revision_unavailable", "Revision unavailable");
    const advancedToggle = $("[data-toggle-advanced]");
    const hasAdvanced = state.book.pages.some(isAdvanced);
    advancedToggle.hidden = !hasAdvanced;
    advancedToggle.textContent = state.advancedVisible ? t("hide_technical_notes", "Hide technical notes") : t("show_technical_notes", "Show technical notes");
    advancedToggle.setAttribute("aria-pressed", state.advancedVisible ? "true" : "false");

    const productNav = $("[data-product-nav]");
    const sidebar = $("[data-sidebar-nav]");
    clear(productNav);
    clear(sidebar);
    for (const area of areas) {
      const link = makePageLink(area.start, t(area.key, area.title));
      if (area === currentArea()) link.setAttribute("aria-current", "true");
      productNav.append(link);
    }
    for (const group of visibleGroups()) {
      const pageIds = array(group.page_ids).filter((id) => pageIsVisible(state.pageById.get(id)));

      const section = element("details", { className: "sidebar-group" });
      section.open = pageIds.includes(state.page?.id);
      section.append(element("summary", { text: groupLabel(group) }));
      for (const pageId of pageIds) {
        const title = state.locale === "zh-CN" ? state.localization.pages[pageId].title : state.pageById.get(pageId).title;
        const link = makePageLink(pageId, title);
        link.dataset.pageId = pageId;
        section.append(link);
      }
      sidebar.append(section);
    }
    if (askEnabled) renderPetSuggestions();
  }

  function appendList(parent, items) {
    const list = element("ul");
    for (const item of array(items)) list.append(element("li", { text: item }));
    parent.append(list);
  }

  function lectureText(value) {
    return typeof value === "string" ? value : text(value?.[state.locale === "en" ? "en" : "zh"]);
  }

  function renderCourseIndex(block) {
    const sectionId = item => item.anchor || `concept-${item.id}`;
    if (lectureController) {
      const index = window.LunaLecture.courseIndex(block.groups, state.locale, {
        onRead: item => navigate(item.page_id, { sectionId: sectionId(item) }),
        onPresent: item => openPresentation(item.page_id, item.slide_id || item.id),
      });
      index.addEventListener("courseindexchange", () => renderToc($$("h2[id], h3[id]", index)));
      index.setAttribute("aria-label", block.label);
      return index;
    }
    const index = element("section", { attrs: { "aria-label": block.label } });
    for (const group of array(block.groups)) {
      const list = element("ul");
      for (const item of array(group.items)) {
        const row = element("li");
        row.append(makePageLink(item.page_id, lectureText(item.title), { sectionId: sectionId(item) }));
        list.append(row);
      }
      index.append(
        element("h2", { text: lectureText(group.title), attrs: { id: `course-${group.id}` } }),
        list,
      );
    }
    return index;
  }

  function renderBlock(block, usedHeadingIds) {
    const kind = text(block?.kind);
    if (kind === "course-index") return renderCourseIndex(block);
    if(kind === "references") {const details=element("details",{className:"course-references"});details.append(element("summary",{text:block.label}));const list=element("ul");for(const item of array(block.items)){if(!/^https:\/\//.test(item.url))continue;const li=element("li");li.append(element("a",{text:item.title,attrs:{href:item.url,target:"_blank",rel:"noopener noreferrer"}}));list.append(li);}details.append(list);return details;}
    if (kind === "diagram") {
      if (lectureController) {
        const figure = window.LunaLecture.figure(block.visual, state.locale);
        if (usedHeadingIds.has(figure.id)) figure.removeAttribute("id");
        return figure;
      }
      const caption = lectureText(block.visual?.caption || block.alt);
      return caption ? element("p", { text: caption }) : null;
    }
    if (kind === "heading") {
      const level = Number(block.level) === 3 ? 3 : 2;
      const node = element(`h${level}`, { text: block.text });
      let id = boundedId(block.id) ? block.id : slug(block.text);
      let suffix = 2;
      const base = id;
      while (usedHeadingIds.has(id)) id = `${base}-${suffix++}`;
      usedHeadingIds.add(id);
      node.id = id;
      return node;
    }
    if (kind === "paragraph") return element("p", { text: block.text });
    if (kind === "image") {
      if (!safeImagePath(block.src)) return null;
      const figure = element("figure", { className: "coursebook-image" });
      figure.append(element("img", { attrs: { src: assetUrl(block.src), alt: block.alt || "", loading: "lazy", decoding: "async" } }));
      if (block.caption) figure.append(element("figcaption", { text: block.caption }));
      return figure;
    }
    if (kind === "bullets") {
      const list = element("ul");
      for (const item of array(block.items)) list.append(element("li", { text: item }));
      return list;
    }
    if (kind === "steps") {
      const list = element("ol", { className: "step-list" });
      for (const [index, item] of array(block.items).entries()) {
        const body = element("div");
        if (typeof item === "string") {
          body.append(element("p", { text: item }));
        } else {
          body.append(element("strong", { text: item.title }), element("p", { text: item.text }));
        }
        const row = element("li");
        row.append(element("span", { className: "step-number", text: String(index + 1), attrs: { "aria-hidden": "true" } }), body);
        list.append(row);
      }
      return list;
    }
    if (kind === "callout") {
      const node = element("aside", { className: "callout", attrs: { "data-tone": block.tone || "info" } });
      node.append(element("strong", { text: block.title }), element("p", { text: block.text }));
      return node;
    }
    if (kind === "code") {
      const node = element("section", { className: block.language === "text" ? "code-block copy-field" : "code-block" });
      if (block.code.startsWith("https://")) node.classList.add("url-field");
      const header = element("header");
      const label = block.label || block.language || t("code", "Code");
      const action = t("copy", "Copy");
      header.append(element("span", { text: label }));
      const copy = element("button", { text: action, attrs: { type: "button", "aria-label": `${action} ${label}`, "aria-live": "polite" } });
      let resetCopy;
      copy.addEventListener("click", async () => {
        try {
          await navigator.clipboard.writeText(text(block.code));
          copy.textContent = t("copied", "Copied");
          copy.setAttribute("aria-label", `${copy.textContent} ${label}`);
          window.clearTimeout(resetCopy);
          resetCopy = window.setTimeout(() => {
            copy.textContent = action;
            copy.setAttribute("aria-label", `${action} ${label}`);
          }, 1400);
        } catch {
          const range = document.createRange();
          range.selectNodeContents(pre);
          const selection = window.getSelection();
          selection?.removeAllRanges();
          selection?.addRange(range);
          showToast(t("copy_unavailable", "Copy is unavailable in this browser"));
        }
      });
      header.append(copy);
      const pre = element("pre");
      pre.append(element("code", { text: block.code, attrs: { "data-language": block.language || "text" } }));
      node.append(header, pre);
      return node;
    }
    if (kind === "table") {
      const wrap = element("div", { className: "table-wrap", attrs: { tabindex: "0", role: "region", "aria-label": block.label || t("data_table", "Data table") } });
      const table = element("table");
      const head = element("thead");
      const headRow = element("tr");
      for (const column of array(block.columns)) headRow.append(element("th", { text: column, attrs: { scope: "col" } }));
      head.append(headRow);
      const body = element("tbody");
      for (const values of array(block.rows)) {
        const row = element("tr");
        for (const value of array(values)) row.append(element("td", { text: value }));
        body.append(row);
      }
      table.append(head, body);
      wrap.append(table);
      return wrap;
    }
    if (kind === "flow") {
      const node = element("section", { className: "flow-block" });
      if (block.title) node.append(element("strong", { text: block.title }));
      const track = element("div", { className: "flow-track" });
      for (const step of array(block.steps)) {
        const card = element("div", { className: "flow-step", attrs: { "data-tone": step.tone || "default" } });
        card.append(element("strong", { text: step.title }), element("p", { text: step.text }));
        track.append(card);
      }
      node.append(track);
      return node;
    }
    if (kind === "cards") {
      const grid = element("div", { className: "card-grid" });
      for (const item of array(block.items)) {
        let card;
        if (state.pageById.has(item.href)) {
          card = makePageLink(item.href, "", { className: "content-card" });
        } else if (/^https:\/\//.test(text(item.href))) {
          card = element("a", { className: "content-card", attrs: { href: item.href, target: "_blank", rel: "noreferrer" } });
        } else {
          card = element("article", { className: "content-card" });
        }
        card.append(element("strong", { text: item.title }));
        if (item.text) card.append(element("p", { text: item.text }));
        grid.append(card);
      }
      return grid;
    }
    if (kind === "troubleshooting") {
      const node = element("section", { className: "troubleshooting" });
      const header = element("header");
      header.append(element("small", { text: t("symptom", "Symptom") }), element("strong", { text: block.symptom }));
      const grid = element("div", { className: "troubleshooting-grid" });
      const sections = [
        [t("likely_causes", "Likely causes"), block.likely_causes],
        [t("safe_checks", "Safe checks"), block.checks],
        [t("resolution", "Resolution"), block.resolution],
        [t("escalate_when", "Escalate when"), block.escalate_when || [t("escalate_default", "The documented checks do not isolate the failure.")]],
      ];
      for (const [title, items] of sections) {
        const section = element("section");
        section.append(element("h3", { text: title }));
        appendList(section, items);
        grid.append(section);
      }
      node.append(header, grid);
      return node;
    }
    if (kind === "checkpoint") {
      const node = element("aside", { className: "checkpoint" });
      node.append(element("strong", { text: block.question }));
      const details = element("details");
      details.append(element("summary", { text: t("reveal_answer", "Reveal answer") }), element("p", { text: block.answer }));
      node.append(details);
      if (Number(block.revisit_after_days) > 0) node.append(element("small", { text: t("revisit_after", `Revisit after ${Number(block.revisit_after_days)} days.`).replace("{days}", String(Number(block.revisit_after_days))) }));
      return node;
    }
    return null;
  }

  function renderExamples(container, blocks) {
    // The only possible substitutions are IDs published in this book.
    // Both displayed and copied requests are built from the same code block.
    const models = blocks.filter(block => block.model_example);
    const label = element("label", { className: "example-model", text: t("example_model", "Example model") });
    const select = element("select");
    for (const model of models) {
      select.append(element("option", { text: model.code, attrs: { value: model.code } }));
    }
    label.append(select);
    const result = element("div");
    const update = () => {
      clear(result);
      const model = models[select.selectedIndex];
      result.append(renderBlock(model));
      for (const block of blocks) {
        if (block.model_example) continue;
        if (block.kind !== "code") result.append(renderBlock(block));
        else result.append(renderBlock({
          ...block, code: block.code.replace(JSON.stringify(models[0].code), JSON.stringify(model.code)),
        }));
      }
    };
    select.addEventListener("change", update);
    container.append(label, result);
    update();
  }

  function renderClientGuide(page, body) {
    const sections = [];
    for (const block of page.blocks.filter(blockIsVisible)) {
      if (block.kind === "heading") sections.push({ ...block, content: [] });
      else if (sections.length) sections.at(-1).content.push(block);
      else if (block.kind === "cards") {
        const link = renderBlock(block).querySelector("a");
        link.className = "models-link";
        $("[data-page-title]").after(link);
      }
    }
    const clients = sections.filter(section => section.client);
    const hash = sectionIdFromHash(window.location.hash);
    const target = hash === "clients" ? "workbuddy" : hash;
    const current = clients.find(section => section.id === target) || clients[0];
    const nav = element("nav", { className: "client-nav", attrs: { "aria-label": t("client", "Client") } });
    for (const client of clients) {
      const link = makePageLink(page.id, client.tab || client.text, { sectionId: client.id });
      if (client === current) link.setAttribute("aria-current", "location");
      nav.append(link);
    }
    body.append(nav);
    const panel = element("section", {
      className: "client-settings", attrs: { id: current.id, "aria-label": current.text },
    });
    for (const block of current.content) panel.append(renderBlock(block));
    body.append(panel);
    for (const section of sections.filter(section => !section.client)) {
      const details = element("details", { className: "guide-details", attrs: { id: section.id } });
      details.open = section.id === target;
      details.append(element("summary", { text: section.text }));
      if (section.id === "examples") renderExamples(details, section.content);
      else for (const block of section.content) details.append(renderBlock(block));
      body.append(details);
    }
  }

  function renderToc(headings) {
    const toc = $("[data-toc]");
    const hasToc = headings.length > 1;
    toc.closest("aside").hidden = !hasToc;
    $(".coursebook-layout").classList.toggle("without-toc", !hasToc);
    clear(toc);
    for (const heading of headings) {
      const link = element("a", { text: heading.textContent, attrs: { href: `#${encodeURIComponent(heading.id)}`, "data-level": heading.tagName === "H3" ? "3" : "2" } });
      link.addEventListener("click", (event) => {
        event.preventDefault();
        history.replaceState({ page: state.page.id }, "", pageHref(state.page.id, heading.id));
        heading.scrollIntoView({ behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
      });
      toc.append(link);
    }
  }

  function renderSources(page) {
    const container = $("[data-source-list]");
    clear(container);
    const list = element("ul", { className: "source-list" });
    for (const sourceId of array(page.source_ids)) {
      const source = state.sourceById.get(sourceId);
      const label = source ? `${source.id} · ${source.path || source.kind || "source"}` : `${sourceId} · evidence record unavailable`;
      list.append(element("li", { text: label }));
    }
    if (!list.childElementCount) list.append(element("li", { text: t("no_sources", "No source references were published for this page.") }));
    const repo = state.evidence?.repository;
    if (repo) list.append(element("li", { text: t("inspected_repository", `Inspected ${repo.revision || "unknown revision"} · working tree ${repo.working_tree || "unknown"} · ${repo.inspected_at || "time unavailable"}`).replace("{revision}", repo.revision || "unknown revision").replace("{working_tree}", repo.working_tree || "unknown").replace("{time}", repo.inspected_at || "time unavailable") }));
    container.append(list);
  }

  function flatPageOrder() {
    return visibleGroups().flatMap((group) => array(group.page_ids).filter((id) => pageIsVisible(state.pageById.get(id))));
  }

  function renderPagination(page) {
    const node = $("[data-pagination]");
    node.setAttribute("aria-label", t("previous_next", "Previous and next pages"));
    clear(node);
    const ids = flatPageOrder();
    const index = ids.indexOf(page.id);
    const links = [
      index > 0 ? [ids[index - 1], t("previous", "Previous")] : null,
      index < ids.length - 1 ? [ids[index + 1], t("next", "Next")] : null,
    ];
    for (const item of links) {
      if (!item) { node.append(element("span")); continue; }
      const target = pageData(item[0]);
      const link = makePageLink(target.id, "");
      link.append(element("small", { text: item[1] }), element("strong", { text: target.title }));
      node.append(link);
    }
  }

  function renderPage(pageId, focusMain = false) {
    const requested = state.pageById.get(pageId);
    if (isAdvanced(requested)) state.advancedVisible = true;
    const page = pageData(pageIsVisible(requested) ? requested : "client-api");
    state.page = page;
    const group = currentGroup(page);
    renderChrome();
    document.title = `${page.title} · ${state.book.project.name}`;
    const status = $("[data-page-status]");
    status.hidden = !state.advancedVisible;
    status.textContent = t(`status_${text(page.status || "documented")}`, text(page.status || "documented"));
    status.dataset.status = text(page.status || "documented");
    $("[data-page-effort]").textContent = Number(page.estimated_minutes) > 0 ? `${Number(page.estimated_minutes)} ${t("minutes", "min")}` : "";
    $("[data-page-effort]").hidden = !state.advancedVisible;
    $(".article-status-row").hidden = !state.advancedVisible;
    $("[data-page-title]").textContent = page.title;
    $("[data-page-summary]").textContent = page.summary;
    $("[data-page-audience]").textContent = page.audience ? t("for_audience", `For ${page.audience}`).replace("{audience}", page.audience) : "";
    $("[data-page-audience]").hidden = !state.advancedVisible || !page.audience;
    $("[data-open-lecture]").hidden = !state.book.lecture?.page_ids?.includes(page.id);
    $("[data-open-lecture]").textContent = state.locale === "en" ? "Start presentation" : "开始上课";
    let directory=$("[data-course-directory]");if(!directory){directory=element("a",{attrs:{"data-course-directory":"",href:"?page=ai-course-map"}});directory.addEventListener("click",event=>{if(event.button!==0||event.metaKey||event.ctrlKey||event.shiftKey||event.altKey)return;event.preventDefault();navigate("ai-course-map");});$("[data-open-lecture]").after(directory);}directory.textContent=state.locale==="en"?"Course directory":"课程目录";directory.hidden=!page.id.startsWith("ai-")||page.id==="ai-course-map";
    let manuscript = $("[data-course-manuscript]");
    if (!manuscript) {
      manuscript = element("a", { attrs: {
        "data-course-manuscript": "",
        href: assetUrl("./ai-speaker-script.html"),
        target: "_blank",
        rel: "noopener",
      } });
      directory.after(manuscript);
    }
    manuscript.textContent = state.locale === "en" ? "Chinese speaking script" : "逐页讲稿";
    manuscript.hidden = !page.id.startsWith("ai-");
    const breadcrumbs = $("[data-breadcrumbs]");
    breadcrumbs.setAttribute("aria-label", t("breadcrumb", "Breadcrumb"));
    clear(breadcrumbs);
    const area = currentArea();
    breadcrumbs.append(makePageLink(area.start, t(area.key, area.title)));
    breadcrumbs.append(element("span", { text: "›" }), element("span", { text: groupLabel(group) }));

    const body = $("[data-page-body]");
    $(".models-link")?.remove();
    $("[data-article]").classList.toggle("connection-guide", page.id === "client-api");
    $$(".teaching-figure", body).forEach(figure => figure.stop?.());
    clear(body);
    if (page.id === "client-api") {
      renderClientGuide(page, body);
    } else {
      const usedHeadingIds = new Set();
      for (const block of array(page.blocks).filter(blockIsVisible)) {
        const rendered = renderBlock(block, usedHeadingIds);
        if (rendered) body.append(rendered);
      }
    }
    const headings = $$(`h2[id], h3[id]`, body);
    renderToc(headings);
    $("[data-source-disclosure]").hidden = !state.advancedVisible;
    if (state.advancedVisible) renderSources(page);
    renderPagination(page);

    $$('[data-page-id]').forEach((link) => link.setAttribute("aria-current", link.dataset.pageId === page.id ? "page" : "false"));
    $("[data-loading]").hidden = true;
    $("[data-error]").hidden = true;
    $("[data-article]").hidden = false;
    closeMobileNav();
    if (focusMain) $("#coursebook-main").focus({ preventScroll: true });

    const section = sectionIdFromHash(window.location.hash);
    const isClient = page.id === "client-api" && (section === "clients" || section === body.querySelector(".client-settings")?.id);
    if (section && !isClient) window.requestAnimationFrame(() => document.getElementById(section)?.scrollIntoView());
    else window.scrollTo({ top: 0, behavior: "auto" });
  }

  function navigate(pageId, options = {}) {
    if (!state.pageById.has(pageId)) return;
    if (isAdvanced(state.pageById.get(pageId))) state.advancedVisible = true;
    if (options.replace) history.replaceState({ page: pageId }, "", pageHref(pageId, options.sectionId || ""));
    else history.pushState({ page: pageId }, "", pageHref(pageId, options.sectionId || ""));
    renderPage(pageId, true);
  }

  function pageSearchText(page) {
    const collect = (value) => {
      if (typeof value === "string") return value;
      if (Array.isArray(value)) return value.map(collect).join(" ");
      if (value && typeof value === "object") return Object.values(value).map(collect).join(" ");
      return "";
    };
    return collect([page.title, page.summary, page.tags, array(page.blocks).filter(blockIsVisible)]).toLocaleLowerCase();
  }

  let searchIndex;
  function searchEntries() {
    if (searchIndex?.locale === state.locale && searchIndex.advanced === state.advancedVisible) {
      return searchIndex.entries;
    }
    const entries = state.book.pages.filter(pageIsVisible).map((page) => {
      const localizedPage = pageData(page);
      return {
        page: localizedPage,
        title: localizedPage.title.toLocaleLowerCase(),
        haystack: pageSearchText(localizedPage),
      };
    });
    searchIndex = { locale: state.locale, advanced: state.advancedVisible, entries };
    return entries;
  }

  function renderSearch(query) {
    const results = $("[data-search-results]");
    clear(results);
    const words = text(query).trim().toLocaleLowerCase().split(/\s+/u).filter(Boolean);
    if (!words.length) return;
    const ranked = searchEntries().map(({ page, title, haystack }) => {
      const score = words.reduce((total, word) => total + (haystack.includes(word) ? 1 : 0), 0);
      const titleScore = words.reduce((total, word) => total + (title.includes(word) ? 1 : 0), 0);
      const sectionId = page.id === "client-api" ? page.blocks.find(block =>
        block.client && (words.includes(block.id) || block.id.split("-").every(word => words.includes(word)))
      )?.id : undefined;
      return { page, score, titleScore, sectionId };
    }).filter((item) => item.score > 0)
      .sort((a, b) => b.score - a.score ||
        Number(Boolean(b.sectionId)) - Number(Boolean(a.sectionId)) ||
        b.titleScore - a.titleScore).slice(0, 20);
    if (!ranked.length) {
      results.append(element("div", { className: "search-empty", text: t("search_empty", "No matching page. Try a component name, command, error code, or shorter phrase.") }));
      return;
    }
    for (const { page, sectionId } of ranked) {
      const link = element("a", { className: "search-result", attrs: { href: pageHref(page.id, sectionId) } });
      link.append(element("strong", { text: page.title }), element("small", { text: page.summary }));
      link.addEventListener("click", (event) => {
        if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
        event.preventDefault();
        $("[data-search-dialog]").close();
        navigate(page.id, { sectionId });
      });
      results.append(link);
    }
  }

  function openSearch() {
    const dialog = $("[data-search-dialog]");
    if (dialog.open) return;
    const input = $("[data-search-input]");
    input.value = "";
    renderSearch("");
    dialog.showModal();
    input.focus();
  }

  function openMobileNav() {
    document.body.classList.add("nav-open");
    $("[data-toggle-nav]").setAttribute("aria-expanded", "true");
    $("[data-scrim]").hidden = false;
    $("[data-sidebar-nav] summary")?.focus({ preventScroll: true });
  }

  function toggleAdvanced() {
    state.advancedVisible = !state.advancedVisible;
    const pageId = !state.advancedVisible && isAdvanced(state.page) ? "operator-console" : state.page.id;
    const url = new URL(window.location.href);
    if (state.advancedVisible) url.searchParams.set("view", "advanced");
    else url.searchParams.delete("view");
    url.searchParams.set("page", pageId);
    if (pageId !== state.page.id) url.hash = "";
    history.replaceState({ page: pageId }, "", url);
    renderPage(pageId, true);
  }

  function changeLocale(locale) {
    const next = locale === "zh-CN" && state.localization ? "zh-CN" : "en";
    if (next === state.locale) return;
    state.locale = next;
    persistLocale(next);
    clear($("[data-pet-thread]"));
    renderPage(state.page?.id || requestedPageId());
    if ($("[data-search-dialog]").open) renderSearch($("[data-search-input]").value);
    $("[data-locale-select]").focus();
  }

  function closeMobileNav() {
    if (document.body.classList.contains("nav-open") && $("[data-sidebar]").contains(document.activeElement)) {
      $("[data-toggle-nav]").focus({ preventScroll: true });
    }
    document.body.classList.remove("nav-open");
    $("[data-toggle-nav]").setAttribute("aria-expanded", "false");
    if ($("[data-pet-panel]").hidden) $("[data-scrim]").hidden = true;
  }

  function petSessionId() {
    const key = "moonbook.coursebook.pet.session.v1";
    try {
      const current = sessionStorage.getItem(key);
      if (/^[A-Za-z0-9_-]{1,80}$/.test(current || "")) return current;
      const generated = `browser-${crypto.randomUUID().replaceAll("-", "")}`.slice(0, 80);
      sessionStorage.setItem(key, generated);
      return generated;
    } catch {
      return "browser";
    }
  }

  function addPetMessage(role, value, citations = [], confidence = "") {
    const node = element("div", { className: "pet-message", text: value, attrs: { "data-role": role } });
    if (role === "assistant" && confidence) node.append(element("small", { text: `${t("evidence", "Evidence")}: ${t(`confidence_${confidence}`, confidence)}` }));
    if (role === "assistant" && citations.length) {
      const list = element("div", { className: "pet-citations" });
      for (const citation of citations) {
        const page = pageData(citation.page_id);
        if (!page) continue;
        const button = element("button", { text: page.title, attrs: { type: "button" } });
        button.addEventListener("click", () => {
          closePet();
          navigate(page.id, { sectionId: citation.section_id || "" });
        });
        list.append(button);
      }
      if (list.childElementCount) node.append(list);
    }
    const thread = $("[data-pet-thread]");
    thread.append(node);
    thread.scrollTop = thread.scrollHeight;
  }

  function renderPetSuggestions() {
    const node = $("[data-pet-suggestions]");
    clear(node);
    const questions = state.locale === "zh-CN" ? array(state.localization?.suggested_questions) : array(state.book.suggested_questions);
    for (const question of questions.slice(0, 6)) {
      const button = element("button", { text: question, attrs: { type: "button" } });
      button.addEventListener("click", () => askPet(question));
      node.append(button);
    }
  }

  function openPet() {
    const panel = $("[data-pet-panel]");
    panel.hidden = false;
    $("[data-open-pet]").setAttribute("aria-expanded", "true");
    $("[data-scrim]").hidden = false;
    if (!$("[data-pet-thread]").childElementCount) {
      addPetMessage("assistant", t("pet_welcome", `Ask me about ${state.book.project.name}. I answer only from this published coursebook and never run commands.`).replace("{project}", state.book.project.name));
    }
    $("[data-pet-input]").focus();
  }

  function closePet() {
    $("[data-pet-panel]").hidden = true;
    $("[data-open-pet]").setAttribute("aria-expanded", "false");
    if (!document.body.classList.contains("nav-open")) $("[data-scrim]").hidden = true;
  }

  async function askPet(question) {
    const value = text(question).trim();
    if (!value || state.petPending) return;
    state.petPending = true;
    $("[data-pet-input]").value = "";
    $("[data-pet-submit]").disabled = true;
    addPetMessage("user", value);
    const pending = element("div", { className: "pet-message", text: t("pet_reading", "Reading the published coursebook…"), attrs: { "data-role": "assistant", "data-pending": "true" } });
    $("[data-pet-thread]").append(pending);
    try {
      const response = await fetch("./api/coursebook/ask", {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({ question: value, page_id: state.page?.id || "", session_id: petSessionId() }),
      });
      const payload = await response.json().catch(() => ({}));
      pending.remove();
      if (!response.ok || payload.ok !== true) throw new Error(text(payload.error || "The guide is unavailable."));
      addPetMessage("assistant", payload.answer, array(payload.citations), payload.confidence);
      if (payload.next_step) addPetMessage("assistant", payload.next_step);
    } catch {
      pending.remove();
      addPetMessage("assistant", t("pet_offline", "The guide is offline right now. The coursebook remains fully available through search and navigation."), [], t("unavailable", "unavailable"));
    } finally {
      state.petPending = false;
      $("[data-pet-submit]").disabled = false;
    }
  }

  function showToast(message) {
    const toast = $("[data-toast]");
    toast.textContent = message;
    toast.hidden = false;
    window.clearTimeout(showToast.timer);
    showToast.timer = window.setTimeout(() => { toast.hidden = true; }, 1800);
  }

  async function openPresentation(pageId, slideId, fromLocation = false) {
    const originalUrl = window.location.href;
    try {
      if (!lectureController) throw new Error("Presentation script unavailable");
      await lectureController.open(pageId, slideId, !fromLocation);
    } catch {
      if (window.location.href !== originalUrl) return;
      if (fromLocation) {
        history.replaceState({ page: pageId }, "", pageHref(pageId, sectionIdFromHash(window.location.hash)));
      }
      if (lectureController?.active) lectureController.close({ updateUrl: false, pageId });
      const en = state.locale === "en";
      showToast(lectureController
        ? (en ? "Presentation could not load. Try again." : "投屏加载失败，请重试。")
        : (en ? "Presentation unavailable. Reload to retry." : "投屏暂不可用，请刷新后重试。"));
    }
  }

  function renderLocation(canonicalize = false) {
    const pageId = requestedPageId();
    const requested = new URL(window.location.href);
    if (requested.searchParams.get("view") === "lecture") {
      if (!lectureController?.active) renderPage(pageId);
      void openPresentation(pageId, requested.searchParams.get("slide"), true);
      return;
    }
    if (canonicalize) {
      history.replaceState({ page: pageId }, "", pageHref(pageId, sectionIdFromHash(requested.hash)));
    }
    if (lectureController?.active) lectureController.close({ updateUrl: false, pageId });
    else renderPage(pageId);
  }

  function wireEvents() {
    $("[data-open-lecture]").addEventListener("click", () => openPresentation(state.page.id));
    $("[data-open-search]").addEventListener("click", openSearch);
    const searchDialog = $("[data-search-dialog]");
    searchDialog.addEventListener("click", event => {
      if (event.target === searchDialog) searchDialog.close();
    });
    $("[data-close-search]").addEventListener("click", () => searchDialog.close());
    searchDialog.addEventListener("keydown", (event) => {
      if (event.key !== "Escape") return;
      event.preventDefault();
      event.stopPropagation();
      searchDialog.close();
    });
    $("[data-search-form]").addEventListener("submit", (event) => {
      event.preventDefault();
      $(".search-result", $("[data-search-results]"))?.click();
    });
    $("[data-locale-select]").addEventListener("change", (event) => changeLocale(event.target.value));
    $("[data-search-input]").addEventListener("input", (event) => renderSearch(event.target.value));
    $("[data-toggle-advanced]").addEventListener("click", toggleAdvanced);
    $("[data-toggle-nav]").addEventListener("click", () => document.body.classList.contains("nav-open") ? closeMobileNav() : openMobileNav());
    $("[data-scrim]").addEventListener("click", () => { closePet(); closeMobileNav(); });
    if (askEnabled) {
      $("[data-open-pet]").addEventListener("click", openPet);
      $("[data-close-pet]").addEventListener("click", closePet);
      $("[data-pet-form]").addEventListener("submit", (event) => {
        event.preventDefault();
        askPet($("[data-pet-input]").value);
      });
      $("[data-pet-input]").addEventListener("keydown", (event) => {
        if (event.key === "Enter" && !event.shiftKey) { event.preventDefault(); $("[data-pet-form]").requestSubmit(); }
      });
      $("[data-open-pet]").hidden = false;
    }
    window.addEventListener("popstate", () => renderLocation());
    window.addEventListener("keydown", (event) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") { event.preventDefault(); openSearch(); }
      else if (event.key === "/" && !["INPUT", "TEXTAREA"].includes(document.activeElement?.tagName)) { event.preventDefault(); openSearch(); }
      else if (event.key === "Escape") { closePet(); closeMobileNav(); }
    });
  }

  async function start() {
    try {
      await loadCoursebook();
      lectureController = window.LunaLecture?.createController?.({
        getLocale: () => state.locale,
        getPage: () => state.page?.id,
        getIndexGroups: () => state.book.pages.find(page=>page.id==="ai-course-map")?.blocks.find(block=>block.kind==="course-index")?.groups,
        renderPage: pageId => renderPage(pageId, true),
        changeLocale: locale => { const href = window.location.href; changeLocale(locale); history.replaceState({}, "", href); },
      });
      wireEvents();
      renderLocation(true);
    } catch (error) {
      $("[data-loading]").hidden = true;
      $("[data-error]").hidden = false;
      $("[data-error-message]").textContent = error instanceof Error ? error.message : "Unknown coursebook error.";
    }
  }

  start();
})();
