///|
fn export_drafts_promise(value : String) -> @js.Promise[@js.Value] {
  @web.promise(() => {
    @web.save(
      "lunanexa-browser-drafts.json",
      @web.value(value),
      mime="application/json;charset=utf-8",
      mount=true,
      delay_ms=1000,
    )
    @web.undef()
  })
}

///|
fn copy_diagnostic_promise(value : String) -> @js.Promise[@js.Value] {
  @web.promise(() => {
    let clipboard = @web.opt(@web.global("navigator"), "clipboard")
    guard @web.exists(@web.opt(clipboard, "writeText")) else {
      fail("clipboard unavailable")
    }
    @web.run(clipboard, "writeText", [@web.value(value)])
  })
}

///|
/// Capture the File before async work. Reset the input so the same file can be
/// retried. Only this selected File is read; its name never becomes a path/URL.
fn read_drafts_promise() -> @js.Promise[@js.Value] {
  @web.read_file("workbench-draft-file", drafts=true)
}

///|
// The pinned core exposes its parser depth limit through a deprecated label.
// Keep this narrow bound until the supported replacement API is available.
#warnings("-deprecated")
fn decode_draft_text(
  text : String,
) -> Result[Array[@workbench_ui.DraftFile], @workbench_ui.DraftImportError] {
  if text.length() > 4194304 {
    return Err(LimitExceeded)
  }
  @workbench_ui.decode_drafts(@json.parse(text, max_nesting_depth=8)) catch {
    _ => Err(InvalidPacket)
  }
}

///|
fn read_drafts_command(
  generation : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let promise = read_drafts_promise()
  @rabbita.perform(message => emit(Workbench(message)), async fn() noraise {
    let result = try {
      let value = promise.wait()
      if value.is_null() {
        Err(@workbench_ui.DraftImportError::ReadCancelled)
      } else {
        decode_draft_text(value.cast())
      }
    } catch {
      _ => Err(ReadFailed)
    }
    DraftFileRead(generation, result)
  })
}
