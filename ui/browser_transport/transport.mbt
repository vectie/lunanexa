///|
/// Only acknowledge a completed clipboard write. Never attach the copied
/// value to the DOM, a timeout or a shared application state field.
pub extern "js" fn copy_text(value : String) -> @js.Promise[@js.Value] =
  #| async value => {
  #|   const button = globalThis.document?.activeElement?.closest?.(".ln-copy");
  #|   if (!globalThis.navigator?.clipboard?.writeText) throw new Error("Clipboard unavailable");
  #|   await globalThis.navigator.clipboard.writeText(value);
  #|   if (button?.isConnected) {
  #|     button.classList.add("ln-copied");
  #|     setTimeout(() => button.classList.remove("ln-copied"), 1500);
  #|   }
  #| }

///|
/// Validate a browser API origin. Public HTTP requires an exact deployment
/// opt-in matching both the page and API origin; it never permits cross-origin
/// plaintext credentials. This UI policy is not a replacement for gateway auth.
pub extern "js" fn allows(
  endpoint : String,
  page_origin : String,
  public_http_origin : String,
) -> Bool =
  #| (endpoint, pageOrigin, publicHttpOrigin) => {
  #|   try {
  #|     const url = new URL(endpoint);
  #|     if (url.username || url.password || url.search || url.hash) return false;
  #|     const sameOriginSite = url.protocol === 'https:' && url.origin === pageOrigin && ['/mana', '/user'].includes(url.pathname);
  #|     if (url.pathname !== '/' && !sameOriginSite) return false;
  #|     if (url.protocol === 'https:') return true;
  #|     if (url.protocol !== 'http:') return false;
  #|     if (['localhost', '127.0.0.1', '[::1]'].includes(url.hostname)) return true;
  #|     return url.origin === pageOrigin && publicHttpOrigin.split(',').includes(pageOrigin);
  #|   } catch (_) { return false; }
  #| }

///|
extern "js" fn page_origin() -> String =
  #| () => globalThis.location?.origin || ''

///|
extern "js" fn configured_http_origin() -> String =
  #| () => globalThis.document?.querySelector('meta[name="lunanexa-public-http-origin"]')?.getAttribute('content') || ''

///|
/// A password manager can fill the input without firing input events.
/// Read the current value only on form submission. Never persist credentials.
pub extern "js" fn submitted_field(id : String, fallback : String) -> String =
  #| (id, fallback) => globalThis.document?.getElementById(id)?.value ?? fallback

///|
/// Read deployment metadata, never query parameters or browser storage.
pub fn endpoint_allowed(endpoint : String) -> Bool {
  allows(endpoint, page_origin(), configured_http_origin())
}

///|
/// Read a small same-origin authentication reply, including its HTTP status.
/// The deadline includes body delivery and applies equally to failed replies.
pub extern "js" fn gateway_request(
  site : String,
  path : String,
  body : String,
  timeout_ms : Int32,
) -> @js.Promise[@js.Value] =
  #| async (site, path, body, timeoutMs) => {
  #|   const prefix = globalThis.location?.pathname?.startsWith(`${site}/`) ? site : "";
  #|   const controller = new AbortController();
  #|   const timer = setTimeout(() => controller.abort(), timeoutMs);
  #|   try {
  #|     const headers = { "Accept": "application/json" };
  #|     if (body) headers["Content-Type"] = "application/json";
  #|     const response = await fetch(`${prefix}${path}`, {
  #|       method: body ? "POST" : "GET",
  #|       headers,
  #|       credentials: "same-origin",
  #|       cache: "no-store",
  #|       redirect: "error",
  #|       signal: controller.signal,
  #|       body: body || undefined,
  #|     });
  #|     const text = await response.text();
  #|     if (text.length > 4096) throw new Error("gateway reply exceeds its bound");
  #|     return JSON.stringify({ status: response.status, body: text });
  #|   } catch (error) {
  #|     if (controller.signal.aborted) return JSON.stringify({ status: 0, body: "" });
  #|     throw error;
  #|   } finally {
  #|     clearTimeout(timer);
  #|   }
  #| }
