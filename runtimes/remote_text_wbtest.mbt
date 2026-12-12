///|
test "Responses input translation accepts canonical text payload shapes" {
  assert_eq(responses_input({ "input": "hello" }).stringify(), "\"hello\"")
  assert_eq(responses_input({ "prompt": "hello" }).stringify(), "\"hello\"")
  assert_eq(
    responses_input({ "messages": [{ "role": "user", "content": "hello" }] }).stringify(),
    "[{\"role\":\"user\",\"content\":\"hello\"}]",
  )
}

///|
test "Responses input translation rejects nested object input" {
  try responses_input({ "input": { "text": "hello" } }) catch {
    InvalidUpstreamResponse(message) =>
      assert_true(message.contains("string or message array"))
    error => fail("unexpected error: \{Repr(error)}")
  } noraise {
    _ => fail("nested object input was accepted")
  }
}

///|
test "attested chat preserves ordered text and inline image parts" {
  let message : Json = {
    "role": "user",
    "content": [
      { "type": "input_text", "text": "Describe this" },
      {
        "type": "image_url",
        "image_url": { "url": "data:image/png;base64,YQ==", "detail": "low" },
      },
    ],
  }
  assert_eq(chat_message_from_item(message, inline_images=true), {
    "role": "user",
    "content": [
      { "type": "text", "text": "Describe this" },
      {
        "type": "image_url",
        "image_url": { "url": "data:image/png;base64,YQ==", "detail": "low" },
      },
    ],
  })
  assert_eq(
    chat_content([{ "type": "text", "text": "plain text" }], inline_images=true),
    Json::string("plain text"),
  )
  let denied = try {
    ignore(chat_message_from_item(message, inline_images=false))
    false
  } catch {
    UnsupportedCapability => true
    error => raise error
  }
  assert_true(denied)
}

///|
test "inline images reject external URLs and non-user image parts" {
  for
    (role, url) in [
      ("user", "https://example.invalid/image.png"),
      ("user", "file:///tmp/photo.png"),
      ("user", "data:image/svg+xml;base64,YQ=="),
      ("user", "data:image/png;base64,"),
      ("system", "data:image/png;base64,YQ=="),
    ] {
    let message : Json = {
      "role": role,
      "content": [{ "type": "image_url", "image_url": { "url": url } }],
    }
    let denied = try {
      ignore(chat_message_from_item(message, inline_images=true))
      false
    } catch {
      UnsupportedCapability => true
      error => raise error
    }
    assert_true(denied)
  }
}
