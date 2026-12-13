///|
pub type V = @js.Value

///|
pub let absent : V = @web.value((@js.Nullable::null() : @js.Nullable[V]))

///|
pub fn[T] v(item : T) -> V {
  @web.value(item)
}

///|
pub fn obj(fields : Array[(String, V)]) -> V {
  let result = @js.Object::new()
  for (key, value) in fields {
    result[key] = value
  }
  result.to_value()
}

///|
pub fn get(item : V, path : String) -> V {
  let mut node = item
  for key in path.split(".") {
    if !@web.exists(node) {
      return absent
    }
    node = @web.get(node, key.to_owned())
  }
  node
}

///|
pub fn truthy(item : V) -> Bool {
  @web.global("Boolean").apply([item])
}

///|
pub fn string(item : V) -> String {
  @web.global("String").apply([item])
}

///|
pub fn text(item : V, key : String, fallback~ : String = "") -> String {
  let value = get(item, key)
  if truthy(value) {
    string(value)
  } else {
    fallback
  }
}

///|
pub fn keys(item : V) -> Array[String] {
  let fields = @web.call(@web.global("Object"), "keys", [item])
  Array::makei(fields.get_with_string("length"), i => fields.get_with_index(i))
}

///|
pub fn is_array(item : V) -> Bool {
  @web.global("Array").apply_with_string("isArray", [item])
}

///|
pub fn rows(item : V, limit~ : Int32 = 2147483647) -> Array[V] {
  if !is_array(item) {
    return []
  }
  let n : Int32 = item.get_with_string("length")
  Array::makei(if n < limit { n } else { limit }, i => item.get_with_index(i))
}

///|
pub fn[T] array(items : Array[T]) -> V {
  v(FixedArray::makei(items.length(), i => items[i]))
}

///|
pub fn valid(item : String, pattern : String, flags~ : String = "") -> Bool {
  let re : V = @web.global("RegExp").new([pattern, flags])
  re.apply_with_string("test", [item])
}

///|
pub fn safe_number(item : V) -> Bool {
  @web.global("Number").apply_with_string("isSafeInteger", [item])
}

///|
pub fn number(item : V) -> Double {
  @web.global("Number").apply([item])
}

///|
pub fn count(item : V) -> Double {
  let n = number(item)
  if safe_number(v(n)) && n >= 0.0 {
    n
  } else {
    0.0
  }
}

///|
pub fn bytes(text : String) -> Int32 {
  @web.global("Buffer").apply_with_string("byteLength", [text, "utf8"])
}

///|
pub fn json(item : V) -> String {
  @web.global("JSON").apply_with_string("stringify", [
    if truthy(item) {
      item
    } else {
      absent
    },
  ])
}
