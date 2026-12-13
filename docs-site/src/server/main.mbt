///|
using @values {
  type V,
  absent,
  v,
  obj,
  get,
  truthy,
  string,
  text,
  keys,
  is_array,
  rows,
  array,
  valid,
  safe_number,
  number,
  count,
  bytes,
  json,
}

///|
#module("node:util")
extern "js" fn call_sites(n : Int32) -> V = "getCallSites"

///|
#module("node:url")
extern "js" fn filename(url : String) -> String = "fileURLToPath"

///|
#module("node:path")
extern "js" fn dirname(path : String) -> String = "dirname"

///|
#module("node:path")
extern "js" fn resolve(path : String) -> String = "resolve"

///|
#module("node:path")
extern "js" fn join(parent : String, path : String) -> String = "resolve"

///|
#module("node:path")
extern "js" fn extension(path : String) -> String = "extname"

///|
#module("node:crypto")
extern "js" fn random_id() -> String = "randomUUID"

///|
#module("node:crypto")
extern "js" fn digest(algorithm : String) -> V = "createHash"

///|
#module("node:fs/promises")
extern "js" fn read_file(path : String, encoding : String) -> V = "readFile"

///|
#module("node:fs/promises")
extern "js" fn read_dir(path : String) -> V = "readdir"

///|
#module("node:fs/promises")
extern "js" fn stat(path : String) -> V = "stat"

///|
#module("node:fs/promises")
extern "js" fn append_file(path : String, content : String, options : V) -> V = "appendFile"

///|
#module("node:fs")
extern "js" fn stream_file(path : String) -> V = "createReadStream"

///|
#module("node:http")
extern "js" fn create_server(handler : (V, V) -> Unit) -> V = "createServer"

///|
let process : V = @web.global("process")

///|
let script : String = filename(text(call_sites(1), "0.scriptName"))

///|
fn env(key : String, fallback~ : String = "") -> String {
  text(get(process, "env"), key, fallback~)
}

///|
let site_root : String = resolve(
  env("COURSEBOOK_SITE_ROOT", fallback=dirname(script)),
)

///|
let knowledge_root : String = resolve(
  env("COURSEBOOK_KNOWLEDGE_ROOT", fallback=site_root),
)

///|
fn enabled() -> Bool {
  env("COURSEBOOK_ENABLE_PET") == "1"
}

///|
fn requested() -> Bool {
  env("COURSEBOOK_ENABLE_ADMIN_DIAGNOSTICS") == "1"
}

///|
fn audit_path() -> String {
  let path = env("COURSEBOOK_ADMIN_AUDIT_PATH")
  if !path.is_empty() &&
    path.length() <= 1024 &&
    resolve(path) == path &&
    !path.contains("\u0000") {
    path
  } else {
    ""
  }
}

///|
fn configured() -> Bool {
  requested() &&
  @diagnostics.safe_controller_url(
    v(env("LUNANEXA_CONTROLLER_URL")),
    v(env("COURSEBOOK_ALLOW_HTTPS_CONTROLLER") == "1"),
  ) &&
  bytes(env("COURSEBOOK_ADMIN_AUTH_KEY")) >= 32 &&
  bytes(env("LUNANEXA_GUIDE_DIAGNOSTICS_TOKEN")) >= 32 &&
  audit_path() != ""
}

///|
fn under(parent : String, child : String) -> Bool {
  child == parent ||
  child.has_prefix(parent + (if parent.contains("\\") { "\\" } else { "/" }))
}

///|
fn now() -> Double {
  @web.global("Date").apply_with_string("now", ([] : FixedArray[V]))
}

///|
fn time_limit(ms : Double) -> V {
  @web.call(@web.global("AbortSignal"), "timeout", [v(ms)])
}

///|
async fn wait(promise : V) -> V {
  (promise.cast() : @js.Promise[V]).wait()
}

///|
fn parse(s : String) -> V raise {
  @js.Error_::wrap(() => @web.call(@web.global("JSON"), "parse", [v(s)]))
}

///|
fn index_by_id(pages : V) -> V {
  let result : V = @web.global("Map").new(([] : FixedArray[V]))
  for page in rows(pages) {
    @web.invoke(result, "set", [v(text(page, "id")), page])
  }
  result
}

///|
#export_name("publicKnowledgeEntriesSafe")
pub fn public_entries(entries : V) -> Bool {
  let names = rows(entries).map(string)
  names.length() == 2 &&
  names.contains("coursebook-evidence.json") &&
  names.contains("coursebook.json")
}

///|
priv struct Runtime {
  mut book : V?
  mut manifest : V?
  mut active : Int32
  counters : Map[String, Int32]
  metrics : V
}

///|
let runtime : Runtime = {
  book: None,
  manifest: None,
  active: 0,
  counters: {
    "public_answered": 0,
    "public_refused": 0,
    "public_failed": 0,
    "admin_success": 0,
    "admin_denied": 0,
    "admin_failed": 0,
  },
  metrics: obj([
    ("requests_total", v(0)),
    ("failures_total", v(0)),
    ("last_success_unix_ms", v(0)),
  ]),
}

///|
fn record_outcome(key : String) -> Unit {
  runtime.counters[key] = runtime.counters[key] + 1
}

///|
async fn read_book() -> V {
  let book_file = read_file(join(knowledge_root, "coursebook.json"), "utf8")
  let evidence_file = @web.call(
    read_file(join(knowledge_root, "coursebook-evidence.json"), "utf8"),
    "catch",
    [v((_ : V) => "null")],
  )
  let entries = if enabled() {
    read_dir(knowledge_root)
  } else {
    v(([] : FixedArray[String]))
  }
  let files : FixedArray[V] = [entries, book_file, evidence_file]
  let values = wait(@web.call(@web.global("Promise"), "all", [v(files)]))
  if enabled() && !public_entries(get(values, "0")) {
    fail(
      "The enabled coursebook pet knowledge directory contains non-public files.",
    )
  }
  let source = string(get(values, "1"))
  let ledger = string(get(values, "2"))
  let book = parse(source)
  let pages = get(book, "pages")
  guard text(book, "contract_version") == "moonbook.repository-coursebook.v1" &&
    is_array(pages) else {
    fail("The published coursebook contract is invalid.")
  }
  let by_id = index_by_id(pages)
  guard number(get(by_id, "size")) == number(get(pages, "length")) else {
    fail("The published coursebook has duplicate page ids.")
  }
  let hash = digest("sha256")
  @web.invoke(hash, "update", [v(source)])
  @web.invoke(hash, "update", [v(ledger)])
  obj([
    ("book", book),
    ("evidence", parse(ledger)),
    ("pageById", by_id),
    ("version", @web.call(hash, "digest", [v("hex")])),
  ])
}

///|
async fn load_book() -> V {
  if runtime.book is Some(promise) {
    return wait(promise)
  }
  let promise = v(@js.Promise::from_async(read_book))
  runtime.book = Some(promise)
  wait(promise)
}

///|
async fn load_manifest(book : V) -> V {
  if runtime.manifest is Some(promise) {
    return wait(promise)
  }
  let promise = v(
    @js.Promise::from_async(() => {
      let data = parse(
        string(wait(read_file(join(site_root, "guide-skills.json"), "utf8"))),
      )
      (@js.Error_::wrap(() => @diagnostics.validate_manifest(data, book)) : V)
    }),
  )
  runtime.manifest = Some(promise)
  wait(promise)
}

///|
#export_name("safeGatewayUrl")
pub fn gateway_safe(url : V) -> Bool {
  @diagnostics.safe_controller_url(
    url,
    v(env("COURSEBOOK_ALLOW_HTTPS_GATEWAY") == "1"),
  )
}
