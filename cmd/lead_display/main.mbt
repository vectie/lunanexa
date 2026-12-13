///|
fn main {
  let doc = @web.global("document")
  let slides = @web.list(".slide")
  let dots = @web.list(".dot")
  let play = @web.query("#play")
  let full = @web.query("#fullscreen")
  let reduced = @web.call(@js.globalThis, "matchMedia", [
    @web.value("(prefers-reduced-motion: reduce)"),
  ])
  let mut index = 0
  let mut playing = !@web.flag(reduced, "matches")
  let mut timer : @js.Value? = None
  let mut idle : @js.Value? = None
  fn select(next : Int32, manual : Bool) {
    index = (next + slides.length()) % slides.length()
    for i, slide in slides {
      let active = i == index
      @web.invoke(@web.get(slide, "classList"), "toggle", [
        @web.value("active"),
        @web.value(active),
      ])
      @web.attr(slide, "aria-hidden", (!active).to_string())
      slide.set_with_string("inert", !active)
      if active {
        @web.attr(dots[i], "aria-current", "true")
      } else {
        @web.invoke(dots[i], "removeAttribute", [@web.value("aria-current")])
      }
    }
    if manual {
      @web.label(
        "#announcement",
        @web.call(slides[index], "getAttribute", [@web.value("aria-label")]).cast(),
      )
    }
  }
  fn schedule() {
    @web.clear(timer)
    if playing && !@web.flag(doc, "hidden") {
      timer = Some(
        @web.timer(15000, () => {
          select(index + 1, false)
          schedule()
        }),
      )
    }
  }
  fn show(next : Int32, manual : Bool) {
    select(next, manual)
    schedule()
  }
  fn update_play() {
    let label = if playing { "暂停轮播" } else { "播放轮播" }
    @web.attr(play, "aria-label", label)
    play.set_with_string("title", label + "（空格）")
    @web.attr(
      @web.query("#play-path"),
      "d",
      if playing {
        "M9 5v14M15 5v14"
      } else {
        "m9 5 10 7-10 7Z"
      },
    )
    schedule()
  }
  fn wake() {
    let classes = @web.get(@web.get(doc, "body"), "classList")
    @web.invoke(classes, "remove", [@web.value("idle")])
    @web.clear(idle)
    if !@web.flag(reduced, "matches") {
      idle = Some(
        @web.timer(3500, () => {
          let focused : Bool = @web.call(@web.query(".controls"), "contains", [
            @web.get(doc, "activeElement"),
          ]).cast()
          if !focused {
            @web.invoke(classes, "add", [@web.value("idle")])
          }
        }),
      )
    }
  }
  @web.on(@web.query("#previous"), "click", _ => show(index - 1, true))
  @web.on(@web.query("#next"), "click", _ => show(index + 1, true))
  for i, dot in dots {
    @web.on(dot, "click", _ => show(i, true))
  }
  @web.on(play, "click", _ => {
    playing = !playing
    update_play()
  })
  fn fullscreen() -> Bool {
    @web.exists(@web.get(doc, "fullscreenElement"))
  }
  @web.on(full, "click", _ => {
    @web.request(
      () => {
        if fullscreen() {
          @web.call(doc, "exitFullscreen", [])
        } else {
          @web.call(@web.get(doc, "documentElement"), "requestFullscreen", [])
        }
      },
      _ => (),
      _ => {
        @web.label(
          "#announcement", "浏览器未允许全屏，可使用浏览器全屏功能。",
        )
      },
    )
  })
  @web.on(doc, "fullscreenchange", _ => {
    let label = if fullscreen() { "退出全屏" } else { "进入全屏" }
    @web.attr(full, "aria-label", label)
    full.set_with_string("title", label + "（F）")
  })
  @web.on(doc, "keydown", event => {
    wake()
    if @web.flag(event, "altKey") ||
      @web.flag(event, "ctrlKey") ||
      @web.flag(event, "metaKey") {
      return
    }
    let key = @web.text(event, "key")
    fn prevent() {
      @web.invoke(event, "preventDefault", [])
    }
    if key == "ArrowRight" {
      prevent()
      show(index + 1, true)
    }
    if key == "ArrowLeft" {
      prevent()
      show(index - 1, true)
    }
    if @web.text(event, "code") == "Space" &&
      @web.text(@web.get(event, "target"), "tagName") != "BUTTON" {
      prevent()
      playing = !playing
      update_play()
    }
    if key is ("F" | "f") {
      prevent()
      @web.invoke(full, "click", [])
    }
  })
  @web.on(doc, "visibilitychange", _ => schedule())
  for name in ["pointermove", "pointerdown"] {
    @web.on(doc, name, _ => wake(), passive=true)
  }
  @web.on(doc, "focusin", _ => wake())
  @web.on(reduced, "change", _ => {
    if @web.flag(reduced, "matches") {
      playing = false
      update_play()
    }
    wake()
  })
  fn load_error() {
    @web.query("#load-error").set_with_string("hidden", false)
    playing = false
    update_play()
    wake()
  }
  for slide in slides {
    let image = @web.query("img", parent=slide)
    @web.on(image, "error", _ => load_error())
    if @web.flag(image, "complete") &&
      image.get_with_string("naturalWidth") == 0 {
      load_error()
    }
  }
  @web.on(@web.query("#retry"), "click", _ => {
    @web.invoke(@web.global("location"), "reload", [])
  })
  if !@web.flag(doc, "fullscreenEnabled") {
    full.set_with_string("hidden", true)
  }
  update_play()
  wake()
}
