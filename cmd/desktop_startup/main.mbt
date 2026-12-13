///|
fn release_config() -> @js.Value? {
  let tag = @web.query("meta[name=lunanexa-config]")
  guard @web.exists(tag) else { return None }
  let config : @js.Value = @js.Error_::wrap(() => {
    let ascii = @web.call(@js.globalThis, "atob", [@web.get(tag, "content")])
    @web.call(@web.global("JSON"), "parse", [ascii])
  }) catch {
    _ => return None
  }
  guard @web.exists(config) && config.is_object() else { return None }
  for name in ["targetUrl", "managementOrigin"] {
    let value = @web.get(config, name)
    guard value.is_string() && @web.text(config, name) != "" else {
      return None
    }
  }
  let timeout = @web.get(config, "probeTimeoutMs")
  let integer : Bool = @web.call(@web.global("Number"), "isInteger", [timeout]).cast()
  guard integer else { return None }
  let ms : Int32 = timeout.cast()
  if ms >= 1000 && ms <= 30000 {
    Some(config)
  } else {
    None
  }
}

///|
fn state(
  error : Bool,
  eyebrow : String,
  title : String,
  message : String,
  detail : String,
) -> Unit {
  let retry = @web.query("#retry-button")
  @web.invoke(
    @web.get(@web.query(".startup-card"), "classList"),
    if error {
      "add"
    } else {
      "remove"
    },
    [@web.value("is-error")],
  )
  @web.label("#status-eyebrow", eyebrow)
  @web.label("#startup-title", title)
  @web.label("#status-message", message)
  @web.label("#attempt-state", detail)
  retry.set_with_string("hidden", !error)
  retry.set_with_string("disabled", !error)
  @web.query("#diagnostics").set_with_string("hidden", !error)
  if error {
    @web.invoke(retry, "focus", [])
  }
}

///|
fn unavailable(detail : String) -> Unit {
  state(
    true, "CONNECTION UNAVAILABLE", "Management node could not be reached", "LunaNexa stayed on this safe startup screen. Check the management service and network, then retry.",
    detail,
  )
}

///|
fn main {
  let config = release_config()
  match config {
    None => {
      @web.label("#management-origin", "Invalid release configuration")
      @web.label("#application-route", "—")
      @web.label("#required-transport", "HTTPS in production")
    }
    Some(settings) => {
      @web.global("document").set_with_string(
        "title",
        @web.text(settings, "productName"),
      )
      @web.label("#product-edition", @web.text(settings, "edition"))
      let origin = @web.text(settings, "managementOrigin")
      @web.label("#management-origin", origin)
      @web.label("#application-route", @web.text(settings, "applicationRoute"))
      @web.label(
        "#required-transport",
        if origin.has_prefix("https://") {
          "HTTPS"
        } else {
          "Loopback HTTP · development only"
        },
      )
    }
  }
  let mut current : @js.Value? = None
  let mut serial = 0
  fn connect() {
    guard config is Some(settings) else {
      return unavailable("Invalid desktop release configuration")
    }
    serial += 1
    let this_attempt = serial
    if current is Some(active) {
      @web.invoke(active, "abort", [])
    }
    let controller : @js.Value = @web.global("AbortController").new(
      FixedArray::make(0, settings),
    )
    current = Some(controller)
    state(
      false, "MANAGEMENT CONNECTION", "Connecting to LunaNexa", "Checking the configured management node before opening the app.",
      "Checking…",
    )
    let timer = @web.timer(settings.get_with_string("probeTimeoutMs"), () => {
      @web.invoke(controller, "abort", [])
    })
    let options = @js.Object::new()
    options["method"] = "GET"
    options["mode"] = "no-cors"
    options["credentials"] = "include"
    options["cache"] = "no-store"
    options["redirect"] = "follow"
    options["signal"] = @web.get(controller, "signal")
    let destination = @web.get(settings, "targetUrl")
    @web.request(
      () => {
        @web.call(@js.globalThis, "fetch", [destination, options.to_value()])
      },
      _ => {
        @web.clear(Some(timer))
        if serial == this_attempt {
          @web.label("#attempt-state", "Connected · opening app")
          @web.invoke(@web.global("location"), "replace", [destination])
        }
      },
      error => {
        @web.clear(Some(timer))
        if serial == this_attempt {
          unavailable(
            if @web.exists(error) && @web.text(error, "name") == "AbortError" {
              "Connection timed out"
            } else {
              "Connection failed"
            },
          )
        }
      },
    )
  }
  @web.on(@web.query("#retry-button"), "click", _ => connect())
  connect()
}
