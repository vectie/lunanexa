///|
async test "default controller requires signed LunaFlux before any generic route" {
  assert_eq(text_runtime_protocol(None), "lunaflux-promoted-chat-v1")
  assert_eq(text_runtime_protocol(Some("")), "lunaflux-promoted-chat-v1")
  let values : Map[String, String] = Map([])
  let lookup = name => values.get(name)
  try configured_text_runtime(lookup~) catch {
    Failure(message) => assert_true(message.contains("LunaFlux"))
    e => raise e
  } noraise {
    _ => fail("accepted missing approval mounts")
  }
  values["LUNANEXA_RUNTIME_ENDPOINT"] = "https://fixture.invalid/v1/responses"
  values["LUNANEXA_RUNTIME_VERSION"] = "compat-v1"
  values["LUNANEXA_RUNTIME_CREDENTIAL"] = "fixture"
  values["LUNANEXA_RUNTIME_IMAGE_DIGEST"] = "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  values["LUNANEXA_MODEL_ARTIFACT_DIGEST"] = "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  for
    name in [
      "", "unknown", "openai-responses-v1", "lunaflux-responses-sse-v1", "vllm",
      "sglang", "lunaflux-promoted-chat-v1", "lunaflux-promoted-responses-v1",
    ] {
    values["LUNANEXA_RUNTIME_PROTOCOL"] = name
    try configured_text_runtime(lookup~) catch {
      Failure(_) => ()
      e => raise e
    } noraise {
      _ => fail("implicitly accepted generic adapter")
    }
  }
  for
    name in [
      "openai-responses-v1", "lunaflux-responses-sse-v1", "vllm", "sglang",
    ] {
    try text_runtime_protocol(Some(name)) catch {
      Failure(_) => ()
      e => raise e
    } noraise {
      _ => fail("obsolete runtime protocol accepted")
    }
  }
}
