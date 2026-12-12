import assert from "node:assert/strict";
import { readFile, mkdir, writeFile } from "node:fs/promises";
import { createRequire } from "node:module";
import test from "node:test";

test("model guide keeps client settings, copies and historical links in the right section", {
  skip: process.env.LUNANEXA_BROWSER_TEST !== "1", timeout: 30_000,
}, async () => {
  const require = createRequire(import.meta.url);
  const { chromium } = require(process.env.LUNANEXA_PLAYWRIGHT || "playwright");
  const browser = await chromium.launch({ headless: true, executablePath: process.env.LUNANEXA_CHROME || undefined });
  const origin = (process.env.COURSEBOOK_PREVIEW_ORIGIN || "http://127.0.0.1:4396").replace(/\/$/, "");
  const base = "https://suanli.kechuangfuwu.com:8443/user/v1";
  try {
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
    const errors = [];
    const requests = [];
    page.on("pageerror", error => errors.push(error.message));
    page.on("request", request => requests.push(request.url()));
    // Exercise the real copy event without touching the operator's clipboard.
    await page.addInitScript(() => {
      Object.defineProperty(navigator, "clipboard", {
        value: { writeText: async value => { window.copiedField = value; } },
      });
    });
    const areaLinks = page.locator("[data-product-nav] a");
    const currentArea = page.locator("[data-product-nav] [aria-current]");
    const fields = page.locator(".client-settings .copy-field");
    const checkCopy = async (field, value) => {
      assert.equal(await field.locator("code").textContent(), value);
      await field.getByRole("button").click();
      assert.equal(await page.evaluate(() => window.copiedField), value);
    };
    const capture = async name => {
      const prefix = process.env.COURSEBOOK_UX_SCREENSHOTS;
      if (prefix) await page.screenshot({ path: prefix + "-" + name + ".png" });
    };
    await page.goto(origin + "/");
    await page.locator("#connection").waitFor();
    assert.equal(new URL(page.url()).searchParams.get("page"), "client-api");
    assert.equal(await page.locator(".models-link").getAttribute("href"), base.replace("v1", "?view=models"));
    assert.deepEqual(await areaLinks.allTextContents(), ["使用指南", "运维手册", "课程"]);
    assert.equal(await currentArea.textContent(), "使用指南");
    assert.equal(await fields.count(), 1);
    assert.equal(await page.locator(".guide-details[open]").count(), 0);
    await capture("desktop");
    const startupCount = requests.length;
    await checkCopy(fields.first(), base);

    await page.locator('.client-nav a[href$="#workbuddy"]').press("Enter");
    assert.equal(await page.locator(".client-nav a:focus").textContent(), "WorkBuddy");
    assert.equal(new URL(page.url()).hash, "#workbuddy");
    assert.equal(await page.locator("#connection").count(), 0);
    for (const [index, value] of [base + "/chat/completions", "507904", "16384"].entries()) {
      await checkCopy(fields.nth(index), value);
    }
    assert.equal(requests.length, startupCount, "Switching clients and copying must stay local");
    for (const width of [1024, 900, 390, 320]) {
      await page.setViewportSize({ width, height: 844 });
      assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), "Overflow at " + width);
      if (width === 390) await capture("mobile");
    }
    await page.locator("[data-toggle-nav]").click();
    assert.ok(await page.locator("[data-sidebar]").isVisible());
    await page.keyboard.press("Escape");
    assert.ok(await page.locator("[data-toggle-nav]:focus").isVisible());
    await page.locator("[data-toggle-nav]").click();
    await page.mouse.click(312, 336);
    assert.ok(await page.locator("[data-sidebar]").isHidden());
    await page.locator("[data-locale-select]").selectOption("en");
    assert.deepEqual(await areaLinks.allTextContents(), ["User guide", "Operations", "Courses"]);
    assert.equal(await page.locator(".client-nav [aria-current]").textContent(), "WorkBuddy");
    await capture("mobile-en");
    await page.goto(origin + "/?page=client-api#trae");
    await page.locator("#trae").waitFor();
    await checkCopy(fields.first(), base + "/chat/completions");
    await page.goBack();
    await page.locator("#workbuddy").waitFor();
    await page.goto(origin + "/?page=client-api#clients");
    await page.locator("#workbuddy").waitFor();
    await page.goto(origin + "/?page=client-api#examples");
    await page.locator("#examples[open] select").selectOption("qwen4-35b-a3b");
    const snippets = page.locator("#examples .code-block");
    await checkCopy(snippets.first(), "qwen4-35b-a3b");
    for (const snippet of [snippets.nth(2), snippets.nth(3)]) {
      const request = await snippet.locator("code").textContent();
      assert.match(request, /"model":"qwen4-35b-a3b"/);
      assert.doesNotMatch(request, /glm-5\.3\.flash/);
      await checkCopy(snippet, request);
    }
    await page.goto(origin + "/?page=client-api#troubleshooting");
    await page.locator("#troubleshooting[open]").waitFor();
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.locator("[data-toggle-advanced]").click();
    const ids = [];
    for (const [index, id] of ["client-api", "operator-console", "ai-course-map"].entries()) {
      await areaLinks.nth(index).click();
      assert.equal(new URL(page.url()).searchParams.get("page"), id);
      assert.equal(await currentArea.textContent(), await areaLinks.nth(index).textContent());
      ids.push(...await page.locator("[data-sidebar-nav] [data-page-id]").evaluateAll(links => links.map(link => link.dataset.pageId)));
    }
    const book = JSON.parse(await readFile(new URL("coursebook.json", import.meta.url), "utf8"));
    assert.deepEqual(ids.sort(), book.pages.map(page => page.id).sort());
    await page.locator("[data-open-search]").click();
    const search = page.getByRole("dialog").getByRole("searchbox");
    await search.fill("DeepSeek Harness");
    await search.press("Enter");
    assert.equal(new URL(page.url()).hash, "#deepseek-harness");
    assert.equal(await currentArea.textContent(), "User guide");
    assert.deepEqual(errors, []);
  } finally {
    await browser.close();
  }
});

test("guide search opens the first result with Enter and tolerates malformed legacy anchors", {
  skip: process.env.LUNANEXA_BROWSER_TEST !== "1", timeout: 30_000,
}, async () => {
  const require = createRequire(import.meta.url);
  const { chromium } = require(process.env.LUNANEXA_PLAYWRIGHT || "playwright");
  const browser = await chromium.launch({ headless: true, executablePath: process.env.LUNANEXA_CHROME || undefined });
  const origin = (process.env.COURSEBOOK_PREVIEW_ORIGIN || "http://127.0.0.1:4396").replace(/\/$/, "");
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 }, locale: "zh-CN" });
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));
    await page.goto(`${origin}/?page=ai-board-models#%zz`);
    await page.locator("[data-article]").waitFor();
    for (const width of [390, 1440]) {
      await page.setViewportSize({ width, height: 844 });
      const fits = await page.locator("[data-project-mark]").evaluate(mark => {
        const box = mark.getBoundingClientRect();
        const text = document.createRange();
        text.selectNodeContents(mark);
        const lines = text.getClientRects();
        return lines.length === 1 && lines[0].left >= box.left &&
          lines[0].right <= box.right && lines[0].top >= box.top &&
          lines[0].bottom <= box.bottom;
      });
      assert.ok(fits, `Brand mark overflows at ${width}px`);
    }
    await page.setViewportSize({ width: 390, height: 844 });
    assert.equal(new URL(page.url()).searchParams.get("page"), "ai-start");
    assert.equal(new URL(page.url()).hash, "");
    assert.equal(await page.locator("[data-error]").isVisible(), false);

    const openSearch = page.locator("[data-open-search]");
    const search = page.getByRole("searchbox");
    const dialog = page.getByRole("dialog");
    await openSearch.click();
    await search.fill("ComfyUI");
    const result = dialog.getByRole("link", { name: /ComfyUI/ }).first();
    const expected = await result.getAttribute("href");
    assert.equal(new URL(expected, page.url()).searchParams.get("page"), "comfyui-quickstart");
    await search.press("Enter");
    assert.equal(page.url(), new URL(expected, page.url()).href);
    assert.equal(await dialog.isVisible(), false);
    assert.equal(await page.locator("#coursebook-main").evaluate(node => document.activeElement === node), true);

    await openSearch.click();
    await search.fill("unmatched-0210661-search-fixture");
    await search.press("Enter");
    assert.equal(await dialog.isVisible(), true);
    await search.press("Escape");
    assert.equal(await dialog.isVisible(), false);
    assert.deepEqual(errors, []);
  } finally {
    await browser.close();
  }
});

test("bilingual first-day and WebIDE guides render clickable portal handoffs", {
  skip: process.env.LUNANEXA_BROWSER_TEST !== "1", timeout: 30_000,
}, async () => {
  const require = createRequire(import.meta.url);
  const { chromium } = require(process.env.LUNANEXA_PLAYWRIGHT || "playwright");
  const browser = await chromium.launch({ headless: true, executablePath: process.env.LUNANEXA_CHROME || undefined });
  const origin = (process.env.COURSEBOOK_PREVIEW_ORIGIN || "http://127.0.0.1:4396").replace(/\/$/, "");
  const portal = "https://suanli.kechuangfuwu.com:8443/user/";
  const locales = [
    {
      locale: "zh-CN",
      titles: ["企业门户第一天", "使用管理控制台", "公开错误与状态参考"],
      handoffs: ["打开用户端", "查找错误码", "使用租用机器", "使用托管 ComfyUI"],
      conditions: ["审核并开通访问", "启用 WebIDE", "应用权限已就绪", "查看开通条件", "刷新应用访问状态"],
    },
    {
      locale: "en",
      titles: ["Your first day in the enterprise portal", "Use the management console", "Public error and state reference"],
      handoffs: ["Open the customer portal", "Find an error code", "Use a leased machine", "Use hosted ComfyUI"],
      conditions: ["Approve and open access", "Enable WebIDE", "Ready for applications", "View access requirements", "Refresh application access"],
    },
  ];
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    const article = page.locator("[data-article]");
    const title = article.locator("[data-page-title]");
    const card = (label) => article.locator("a.content-card").filter({
      has: page.getByText(label, { exact: true }),
    });
    for (const { locale, titles, handoffs, conditions } of locales) {
      await page.goto(`${origin}/?page=enterprise-portal-day-one`);
      await article.waitFor();
      await page.locator("[data-locale-select]").selectOption(locale);
      assert.equal(await title.innerText(), titles[0]);
      assert.equal(await card(handoffs[0]).getAttribute("href"), portal);
      for (const [index, id] of ["error-reference", "exclusive-machine-basics", "comfyui-quickstart"].entries()) {
        const href = await card(handoffs[index + 1]).getAttribute("href");
        assert.equal(new URL(href, page.url()).href, `${origin}/?page=${id}`);
      }
      await card(handoffs[1]).click();
      await page.waitForURL(`${origin}/?page=error-reference`);
      assert.equal(await title.innerText(), titles[2]);

      await page.goto(`${origin}/?page=operator-console`);
      await article.waitFor();
      assert.equal(await title.innerText(), titles[1]);
      assert.equal(await card(handoffs[0]).getAttribute("href"), portal);
      for (const width of [390, 1440]) {
        await page.setViewportSize({ width, height: 844 });
        for (const condition of conditions) {
          assert.ok(await article.locator("[data-page-body]").getByText(condition, { exact: false }).first().isVisible(), `${locale} ${width}px: ${condition}`);
        }
      }
      await page.setViewportSize({ width: 390, height: 844 });
    }
  } finally {
    await browser.close();
  }
});

test("docs keep startup and classroom assets on the release that served the tab", {
  skip: process.env.LUNANEXA_BROWSER_TEST !== "1", timeout: 30_000,
}, async () => {
  const require = createRequire(import.meta.url);
  const { chromium } = require(process.env.LUNANEXA_PLAYWRIGHT || "playwright");
  const origin = "https://guide.example.test";
  const docs = "/docs/";
  const releases = ["a".repeat(64), "b".repeat(64)];
  const prefix = (release) => `${docs}releases/${release}/`;
  const boot = ["coursebook.json", "coursebook-evidence.json", "coursebook.zh-CN.json"];
  const scripts = ["app.js", "lecture.js", "lecture-studio.js", "whiteboard-studio.js", "speaker-script.js"];
  const styles = ["styles.css", "lecture.css", "lecture-studio.css", "speaker-script.css"];
  const screenshot = "images/console-overview.zh-CN.jpg";
  const files = new Map(await Promise.all([
    ...scripts.map(name => [name, "application/javascript"]),
    ...styles.map(name => [name, "text/css"]),
    ...[...boot, "ai-lecture.json"].map(name => [name, "application/json"]),
    ["ai-speaker-script.html", "text/html"],
    ["ai-speaker-script.md", "text/markdown"],
    [screenshot, "image/jpeg"],
  ].map(async ([name, contentType]) => [
    name,
    { contentType, body: await readFile(new URL(`./${name}`, import.meta.url)) },
  ])));
  const index = await readFile(new URL("./index.html", import.meta.url), "utf8");
  let active = releases[0];
  const browser = await chromium.launch({ headless: true, executablePath: process.env.LUNANEXA_CHROME || undefined });
  try {
    const context = await browser.newContext();
    await context.route("**/*", route => {
      const { pathname } = new URL(route.request().url());
      if (pathname === docs) {
        const body = index.replace('data-coursebook-ask="disabled"', 'data-coursebook-ask="enabled"')
          .replace(/"\.\/([^"?]+)\?v=[^"]+"/g, (attribute, name) =>
            files.has(name) ? `"${prefix(active)}${name}"` : attribute
          );
        return route.fulfill({ contentType: "text/html", body });
      }
      if (pathname === `${docs}api/coursebook/ask`) {
        return route.fulfill({ json: { ok: true, answer: "Use coursebook search.", confidence: "supported", citations: [] } });
      }
      const release = releases.find(id => pathname.startsWith(prefix(id)));
      const name = release && pathname.slice(prefix(release).length);
      if (!files.has(name)) return route.fulfill({ status: 404 });
      const asset = files.get(name);
      if (name === "ai-speaker-script.html") {
        const body = asset.body.toString("utf8").replaceAll('href="./?', 'href="../../?');
        return route.fulfill({ ...asset, body });
      }
      return route.fulfill(asset);
    });
    const openGuide = async (query, release) => {
      const page = await context.newPage();
      const paths = [];
      page.on("request", request => { paths.push(new URL(request.url()).pathname); });
      await page.goto(`${origin}${docs}${query}`);
      await page.locator("[data-article]").waitFor();
      const bootRequests = paths.filter(path => boot.includes(path.split("/").at(-1)));
      assert.deepEqual(bootRequests.sort(), boot.map(name => prefix(release) + name).sort());
      assert.ok(!paths.some(path => path.endsWith("/ai-lecture.json")));
      return { page, paths };
    };

    const old = await openGuide("?page=ai-start", releases[0]);
    assert.equal(new URL(await old.page.locator("[data-course-manuscript]").getAttribute("href"), old.page.url()).pathname,
      prefix(releases[0]) + "ai-speaker-script.html");
    active = releases[1];
    const current = await openGuide("?page=operator-console&view=advanced", releases[1]);
    assert.equal(new URL(await current.page.locator(".coursebook-image img").getAttribute("src"), current.page.url()).pathname,
      prefix(releases[1]) + screenshot);
    assert.ok(!current.paths.includes(docs + "api/coursebook/ask"));
    await current.page.locator("[data-open-pet]").click();
    await current.page.locator("[data-pet-input]").fill("How do I open a guide?");
    const ask = current.page.waitForRequest(request => request.method() === "POST");
    await current.page.locator("[data-pet-submit]").click();
    assert.equal(new URL((await ask).url()).pathname, docs + "api/coursebook/ask");
    await current.page.locator('[data-pet-thread] [data-role="assistant"]')
      .filter({ hasText: "Use coursebook search." }).waitFor();

    await old.page.locator("[data-open-lecture]").click();
    const presentation = old.page.locator(".lecture-shell[data-slide-id]");
    await presentation.waitFor();
    assert.equal(new URL(old.page.url()).pathname, docs);
    assert.deepEqual(old.paths.filter(path => path.endsWith("/ai-lecture.json")), [prefix(releases[0]) + "ai-lecture.json"]);
    const manuscriptHref = await presentation.locator(".speaker-script-links a").getAttribute("href");
    const manuscript = new URL(manuscriptHref, old.page.url());
    assert.equal(manuscript.pathname, prefix(releases[0]) + "ai-speaker-script.html");
    assert.equal(manuscript.hash, "#" + await presentation.getAttribute("data-slide-id"));

    const manuscriptPage = await context.newPage();
    await manuscriptPage.goto(manuscript.href);
    const download = manuscriptPage.waitForEvent("download");
    await manuscriptPage.getByRole("link", { name: "下载 Markdown", exact: true }).click();
    assert.equal(new URL((await download).url()).pathname, prefix(releases[0]) + "ai-speaker-script.md");
    const back = manuscriptPage.locator('a[href*="?page=ai-course-map"]');
    await back.click();
    await manuscriptPage.waitForURL(`${origin}${docs}?page=ai-course-map`);
    await manuscriptPage.locator("[data-article]").waitFor();
  } finally {
    await browser.close();
  }
});

test("static docs hide service controls and keep search and the diagnostics return link usable", {
  skip: process.env.LUNANEXA_BROWSER_TEST !== "1", timeout: 30_000,
}, async () => {
  const require = createRequire(import.meta.url);
  const { chromium } = require(process.env.LUNANEXA_PLAYWRIGHT || "playwright");
  const browser = await chromium.launch({ headless: true, executablePath: process.env.LUNANEXA_CHROME || undefined });
  const origin = (process.env.COURSEBOOK_PREVIEW_ORIGIN || "http://127.0.0.1:4396").replace(/\/$/, "");
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    const apiPaths = [];
    page.on("request", request => {
      const { pathname } = new URL(request.url());
      if (pathname.includes("/api/coursebook/")) apiPaths.push(pathname);
    });
    await page.goto(`${origin}/?page=enterprise-portal-day-one`);
    await page.locator("[data-article]").waitFor();
    assert.equal(await page.locator("[data-open-pet]").isVisible(), false);
    await page.locator("[data-open-search]").click();
    await page.getByRole("searchbox").waitFor();
    await page.getByRole("searchbox").press("Escape");

    await page.goto(`${origin}/admin.html`);
    await page.getByText("此入口未启用指南诊断。", { exact: true }).waitFor();
    await page.locator("[data-locale]").selectOption("en");
    await page.getByText("Diagnostics are unavailable on this site.", { exact: true }).waitFor();
    for (const name of ["refresh", "loading", "error", "dashboard"]) {
      assert.equal(await page.locator(`[data-${name}]`).isVisible(), false, name);
    }
    await page.getByRole("link", { name: "Back to guide", exact: true }).click();
    await page.locator("[data-article]").waitFor();
    assert.equal(new URL(page.url()).pathname, new URL(`${origin}/`).pathname);
    assert.deepEqual(apiPaths, []);
  } finally {
    await browser.close();
  }
});

test("ordinary guide and course directory recover from optional classroom asset failures", {
  skip: process.env.LUNANEXA_BROWSER_TEST !== "1", timeout: 30_000,
}, async () => {
  const require = createRequire(import.meta.url);
  const { chromium } = require(process.env.LUNANEXA_PLAYWRIGHT || "playwright");
  const browser = await chromium.launch({ headless: true, executablePath: process.env.LUNANEXA_CHROME || undefined });
  const origin = (process.env.COURSEBOOK_PREVIEW_ORIGIN || "http://127.0.0.1:4396").replace(/\/$/, "");
  try {
    const missingScript = await browser.newPage({ viewport: { width: 390, height: 844 } });
    const errors = [];
    missingScript.on("pageerror", error => errors.push(error.message));
    await missingScript.route(url => url.pathname.endsWith("/lecture.js"), route => route.abort());
    await missingScript.goto(`${origin}/?page=ai-course-map`);
    const concept = missingScript.locator("[data-page-body]").getByRole("link", { name: "输入文字，生成文字" });
    await concept.waitFor();
    await concept.click();
    assert.equal(new URL(missingScript.url()).searchParams.get("page"), "ai-start");
    assert.equal(new URL(missingScript.url()).hash, "#concept-text-in-text-out");
    assert.ok(await missingScript.locator("#concept-text-in-text-out").isVisible());
    await missingScript.locator("[data-open-lecture]").click();
    assert.match(await missingScript.locator("[data-toast]").innerText(), /刷新后重试/);
    assert.equal(await missingScript.locator("[data-error]").isVisible(), false);
    await missingScript.goBack();
    await concept.waitFor();
    await missingScript.locator("[data-open-search]").click();
    const search = missingScript.getByRole("searchbox");
    await search.fill("ComfyUI");
    await search.press("Enter");
    assert.equal(new URL(missingScript.url()).searchParams.get("page"), "comfyui-quickstart");

    const missingDeck = await browser.newPage();
    missingDeck.on("pageerror", error => errors.push(error.message));
    let requests = 0;
    await missingDeck.route(url => url.pathname.endsWith("/ai-lecture.json"), route => {
      requests += 1;
      if (requests === 1) return route.fulfill({ status: 503 });
      if (requests === 2) return route.fulfill({
        json: { contract_version: "lunanexa.ai-lecture.v1", lessons: [] },
      });
      return route.continue();
    });
    await missingDeck.goto(`${origin}/?page=ai-start&view=lecture&slide=text-in-text-out`);
    const toast = missingDeck.locator("[data-toast]");
    await toast.waitFor();
    assert.match(await toast.innerText(), /投屏加载失败/);
    assert.equal(new URL(missingDeck.url()).searchParams.has("view"), false);
    assert.equal(new URL(missingDeck.url()).searchParams.has("slide"), false);
    assert.ok(await missingDeck.locator("[data-article]").isVisible());
    assert.equal(await missingDeck.locator("[data-error]").isVisible(), false);

    const openLecture = missingDeck.locator("[data-open-lecture]");
    await toast.waitFor({ state: "hidden" });
    await openLecture.click();
    await toast.waitFor();
    assert.match(await toast.innerText(), /投屏加载失败/);
    assert.equal(await missingDeck.locator(".lecture-shell").count(), 0);
    await openLecture.click();
    const classroom = missingDeck.locator(".lecture-shell");
    await classroom.waitFor();
    assert.equal(await classroom.getAttribute("data-slide-id"), "text-in-text-out");
    assert.equal(requests, 3);
    await missingDeck.goBack();
    await classroom.waitFor({ state: "detached" });
    assert.ok(await missingDeck.locator("[data-article]").isVisible());
    await missingDeck.goForward();
    await classroom.waitFor();
    assert.equal(requests, 3);
    assert.deepEqual(errors, []);
  } finally {
    await browser.close();
  }
});

// Opt-in browser integration checks against the actual docs server. No account
// or shared browser profile is used. Start server.mjs before enabling the test.
test("speaker manuscripts follow the complete class and drive its real diagrams",{
  skip:process.env.LUNANEXA_BROWSER_TEST!=="1",timeout:180000
},async()=>{
  const require=createRequire(import.meta.url);
  const {chromium}=require(process.env.LUNANEXA_PLAYWRIGHT||"playwright");
  const browser=await chromium.launch({headless:true,executablePath:process.env.LUNANEXA_CHROME||undefined});
  const origin=process.env.COURSEBOOK_PREVIEW_ORIGIN||"http://127.0.0.1:4396";
  const output=new URL("../output/ai-course-speaker-20261116/",import.meta.url);
  await mkdir(output,{recursive:true});
  const data=JSON.parse(await readFile(new URL("./ai-lecture.json",import.meta.url),"utf8"));
  const scripts=Object.values(data.speaking_pages).sort((a,b)=>a.number-b.number);
  const errors=[],walk=[];
  try{
    const context=await browser.newContext({viewport:{width:1440,height:1000},locale:"zh-CN"});
    const page=await context.newPage();page.on("pageerror",error=>errors.push(error.message));
    await page.setViewportSize({width:390,height:844});
    await page.goto(`${origin}/?page=ai-course-map`);
    await page.locator('[data-course-manuscript]').waitFor();
    assert.ok(await page.getByRole("link",{name:"逐页讲稿",exact:true}).isVisible());
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    await page.screenshot({path:new URL("preview-book-entry-mobile.png",output).pathname});
    await page.setViewportSize({width:1440,height:1000});
    await page.goto(`${origin}/?view=lecture&slide=${scripts[0].id}&page=${scripts[0].page_id}`);
    await page.locator(".lecture-shell").waitFor();
    await page.getByRole("button",{name:"讲稿",exact:true}).click();
    for(const script of scripts){
      const shell=page.locator(".lecture-shell");
      assert.equal(await shell.getAttribute("data-slide-id"),script.id);
      const manuscript=shell.locator(".speaker-verbatim");
      assert.ok((await manuscript.innerText()).includes(script.opening),script.id);
      assert.ok((await manuscript.innerText()).includes(script.closing),script.id);
      assert.equal(await manuscript.locator(".speaker-demo").count(),script.steps.length);
      assert.equal(await shell.locator(".speaker-preparation").getAttribute("open"),null);
      const bounds=await manuscript.evaluate(el=>({width:el.clientWidth,scroll:el.scrollWidth}));
      assert.ok(bounds.scroll<=bounds.width+1,`${script.id} text overflow`);
      for(const item of script.steps){
        await manuscript.locator(".speaker-demo").nth(item.step-1).evaluate(el=>el.click());
        assert.equal(await shell.locator(".teaching-figure").getAttribute("data-step"),String(item.step),script.id);
        assert.equal(await manuscript.locator(".note-current").getAttribute("data-note-step"),String(item.step));
      }
      if(script.id==="expert-routing"){
        const select=shell.locator('.board-control select');
        await select.selectOption("B");
        await manuscript.locator(".speaker-demo").nth(1).click();
        assert.equal(await select.inputValue(),"A");
      }
      if(script.id==="attention-context")await page.screenshot({path:new URL("preview-speaker-panel.png",output).pathname});
      walk.push({id:script.id,page:script.number,steps:script.steps.length,opening:true,closing:true});
      if(script.number<48)await shell.getByRole("button",{name:"下一页 →",exact:true}).click();
    }
    await page.getByRole("button",{name:"English",exact:true}).click();
    assert.equal(await page.locator(".speaker-verbatim").count(),0);
    assert.ok(await page.getByRole("link",{name:"Complete Chinese script",exact:true}).isVisible());
    assert.notEqual(await page.locator(".speaker-preparation").getAttribute("open"),null);
    await page.goto(`${origin}/ai-speaker-script.html`);
    assert.equal(await page.locator("nav li").count(),48);
    assert.equal(await page.locator(".script-page").count(),48);
    await page.locator('nav a[href="#target-and-loss"]').click();
    assert.equal(new URL(page.url()).hash,"#target-and-loss");
    await page.screenshot({path:new URL("preview-print-manuscript.png",output).pathname});
    await page.evaluate(()=>{window.print=()=>{window.__printCalled=true;};});
    await page.getByRole("button",{name:"打印讲稿",exact:true}).click();
    assert.equal(await page.evaluate(()=>window.__printCalled),true);
    const download=await Promise.all([page.waitForEvent("download"),page.getByRole("link",{name:"下载 Markdown",exact:true}).click()]);
    assert.equal(download[0].suggestedFilename(),"ai-speaker-script.md");
    const source=await readFile(new URL("./ai-speaker-script.md",import.meta.url),"utf8");
    assert.equal(await readFile(await download[0].path(),"utf8"),source);
    await page.setViewportSize({width:390,height:844});
    await page.goto(`${origin}/ai-speaker-script.html#target-and-loss`);
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    await page.screenshot({path:new URL("preview-manuscript-mobile.png",output).pathname});
    await page.emulateMedia({media:"print"});
    assert.equal(await page.locator("nav").isVisible(),false);
    assert.equal(await page.locator(".script-toolbar").isVisible(),false);
    assert.ok(await page.locator("#target-and-loss").isVisible());
    assert.deepEqual(errors,[]);
    await writeFile(new URL("browser-walk.json",output),JSON.stringify({origin,pages:walk,steps:walk.reduce((n,p)=>n+p.steps,0),errors,printControls:true,downloadBytesMatch:true,mobileOverflow:false},null,2)+"\n");
  }finally{await browser.close();}
});
