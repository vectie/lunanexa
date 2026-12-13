///|
using @values {type V, v, truthy, number, string}

///|
pub fn same(left : V, right : V) -> Bool {
  if left.is_number() && right.is_number() {
    return number(left) == number(right)
  }
  @web.global("Object").apply_with_string("is", [left, right])
}

///|
pub fn combine(left : V, right : V) -> V {
  if left.is_string() || right.is_string() {
    v(string(left) + string(right))
  } else {
    v(number(left) + number(right))
  }
}

///|
pub fn entries(value : V) -> Array[V] {
  @values.rows(@web.call(@web.global("Array"), "from", [value]))
}

///|
pub fn sequence(items : FixedArray[V]) -> V {
  v(items)
}

///|
pub fn spread(items : FixedArray[V]) -> V {
  @web.call(sequence(items), "flat", [])
}

///|
pub fn merge(items : FixedArray[V]) -> V {
  @web.call(@web.global("Object"), "assign", items)
}

///|
pub fn lookup(source : V, key : V) -> V {
  if @web.exists(source) {
    source.get_with_string(string(key))
  } else {
    @web.undef()
  }
}

///|
pub fn put(target : V, key : String, value : V) -> V {
  target.set_with_string(key, value)
  value
}

///|
pub fn accessor(target : V, key : String, read : V) -> V {
  @web.call(@web.global("Object"), "defineProperty", [
    target,
    v(key),
    @values.obj([
      ("get", read),
      ("enumerable", v(true)),
      ("configurable", v(true)),
    ]),
  ])
}

///|
pub fn fallback(item : V, other : () -> V) -> V {
  if truthy(item) {
    item
  } else {
    other()
  }
}

///|
pub fn coalesce(item : V, other : () -> V) -> V {
  if @web.exists(item) {
    item
  } else {
    other()
  }
}

///|
pub fn then_value(item : V, next : () -> V) -> V {
  if truthy(item) {
    next()
  } else {
    item
  }
}

///|
pub fn default_value(item : V, other : () -> V) -> V {
  if item.is_undefined() {
    other()
  } else {
    item
  }
}

///|
pub fn invoke(callable : V, args : FixedArray[V]) -> V {
  callable.apply(args)
}

///|
pub fn optional_method(target : V, key : String, args : FixedArray[V]) -> V {
  if @web.exists(@web.opt(target, key)) {
    @web.call(target, key, args)
  } else {
    @web.undef()
  }
}

///|
pub fn optional_invoke(callable : V, args : FixedArray[V]) -> V {
  if @web.exists(callable) {
    callable.apply(args)
  } else {
    @web.undef()
  }
}

///|
pub fn type_name(value : V) -> String {
  if value.is_string() {
    "string"
  } else if value.is_bool() {
    "boolean"
  } else if value.is_number() {
    "number"
  } else if value.is_undefined() {
    "undefined"
  } else if value.is_symbol() {
    "symbol"
  } else if !value.is_null() && @web.exists(@web.opt(value, "call")) {
    "function"
  } else {
    "object"
  }
}
