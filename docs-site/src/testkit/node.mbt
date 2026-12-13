///|
pub type V = @js.Value

///|
#module("node:fs")
extern "js" fn read_file(path : String, encoding : String) -> String = "readFileSync"

///|
#module("node:path")
extern "js" fn dirname(path : String) -> String = "dirname"

///|
#module("node:vm")
pub extern "js" fn context(values : V) -> V = "createContext"

///|
#module("node:vm")
pub extern "js" fn execute(source : String, sandbox : V) -> V = "runInContext"

///|
#module("node:test")
pub extern "js" fn scenario(name : String, run : () -> Unit) -> Unit = "test"

///|
#module("node:test")
pub extern "js" fn scenario_async(
  name : String,
  run : () -> @js.Promise[Unit],
) -> Unit = "test"

///|
#module("node:assert/strict")
extern "js" fn equal(actual : V, expected : V) -> Unit = "deepStrictEqual"

///|
#module("node:assert/strict")
pub extern "js" fn throws(action : () -> V) -> Unit = "throws"

///|
#module("node:module")
extern "js" fn create_require(path : String) -> V = "createRequire"

///|
pub fn require_module(path : String) -> V {
  let load = create_require(
    get(@web.global("process"), "argv").get_with_index(1),
  )
  load.apply([path])
}

///|
pub fn diagnostics(options : V) -> V {
  let api = require_module("./guide-diagnostics.mjs")
  @web.call(api, "buildGuideDiagnostics", [options])
}

///|
pub fn read(file : String) -> String {
  let root = dirname(get(@web.global("process"), "argv").get_with_index(1))
  read_file(root + "/" + file, "utf8")
}

///|
pub fn parse(s : String) -> V {
  @web.call(@web.global("JSON"), "parse", [v(s)])
}

///|
pub fn stringify(item : V) -> String {
  @web.global("JSON").apply_with_string("stringify", [item])
}

///|
pub fn[T] v(item : T) -> V {
  @web.value(item)
}

///|
pub fn get(item : V, path : String) -> V {
  let mut node = item
  for key in path.split(".") {
    node = @web.get(node, key.to_owned())
  }
  node
}

///|
pub fn obj(entries : Array[(String, V)]) -> V {
  let result = @js.Object::new()
  for (key, value) in entries {
    result[key] = value
  }
  result.to_value()
}

///|
pub fn[A, B] expect(actual : A, expected : B) -> Unit {
  equal(v(actual), v(expected))
}

///|
pub fn includes(actual : String, part : String) -> Unit {
  expect(actual.contains(part), true)
}

///|
pub let book : V = parse(read("coursebook.json"))

///|
pub let evidence : V = parse(read("coursebook-evidence.json"))

///|
pub let manifest : V = parse(read("guide-skills.json"))

///|
pub let observed : Double = (
    @web.global("Date").apply_with_string("parse", [
      get(evidence, "repository.inspected_at"),
    ]) : Double) +
  1000.0

///|
pub fn file_meta() -> V {
  let path : String = get(@web.global("process"), "argv").get_with_index(1)
  let url = @web.call(require_module("node:url"), "pathToFileURL", [v(path)])
  obj([("url", get(url, "href")), ("dirname", v(dirname(path)))])
}
