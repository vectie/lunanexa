///|
using @values {type V, v, obj, get, number, array}

///|
fn mark_fits(doc : V) -> Bool {
  let mark = @web.query("[data-project-mark]")
  if !@web.exists(mark) {
    return false
  }
  let box = @web.call(mark, "getBoundingClientRect", [])
  let range = @web.call(doc, "createRange", [])
  @web.invoke(range, "selectNodeContents", [mark])
  let lines = @web.call(range, "getClientRects", [])
  if number(get(lines, "length")) != 1.0 {
    return false
  }
  let first : V = lines.get_with_index(0)
  number(get(first, "left")) >= number(get(box, "left")) &&
  number(get(first, "right")) <= number(get(box, "right")) &&
  number(get(first, "top")) >= number(get(box, "top")) &&
  number(get(first, "bottom")) <= number(get(box, "bottom"))
}

///|
/// Playwright evaluates the entire compiled module in the inspected page.
#export_name("install")
pub fn install() -> V {
  let doc = @web.global("document")
  let window = @web.global("window")
  let manuscript = @web.query(".lecture-shell .speaker-verbatim")
  let links = @web.list("[data-sidebar-nav] [data-page-id]")
  obj([
    ("markFits", v(mark_fits(doc))),
    (
      "focus",
      v(@web.same(get(doc, "activeElement"), @web.query("#coursebook-main"))),
    ),
    ("ids", array(links.map(link => get(link, "dataset.pageId")))),
    (
      "widthFits",
      v(
        number(get(doc, "documentElement.scrollWidth")) <=
        number(get(window, "innerWidth")),
      ),
    ),
    ("copied", get(window, "copiedField")),
    ("printed", get(window, "__printCalled")),
    (
      "manuscript",
      obj([
        ("width", get(manuscript, "clientWidth")),
        ("scroll", get(manuscript, "scrollWidth")),
      ]),
    ),
  ])
}
