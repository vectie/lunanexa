///|
/// Budget units are transport bytes and requested output tokens. Never infer
/// the input token count from the length of a serialized chat.
fn request_limit_message(
  ceiling : @contracts.ResourceCeiling,
  input : Int32,
  output : Int32,
  source : String,
) -> String {
  let reasons = []
  if ceiling.max_input_units > input {
    reasons.push(
      "requested input \{ceiling.max_input_units} UTF-8 bytes, input maximum \{input} UTF-8 bytes. Shorten history or reduce attachments",
    )
  }
  if ceiling.max_output_units > output {
    reasons.push(
      "max_tokens \{ceiling.max_output_units}, output maximum \{output} tokens. Reduce max_tokens",
    )
  }
  source + " · " + reasons.join(". ")
}

///|
fn policy_limit_message(
  request : @contracts.WorkloadEnvelope,
  budgets : @settings.RequestBudgetSettings,
  now : Int64,
) -> String {
  let ceiling = request.resource_ceiling
  let deadline = ceiling.max_runtime_ms.max(request.deadline_unix_ms - now)
  if deadline > budgets.openai_max_deadline_ms {
    return "requested deadline \{deadline} ms, maximum \{budgets.openai_max_deadline_ms} ms"
  }
  if ceiling.max_accelerator_memory_mib >
    budgets.openai_max_accelerator_memory_mib {
    return "requested memory \{ceiling.max_accelerator_memory_mib} MiB, maximum \{budgets.openai_max_accelerator_memory_mib} MiB"
  }
  request_limit_message(
    ceiling,
    budgets.openai_max_input_units,
    budgets.openai_max_output_units,
    "Administrator policy",
  )
}

///|
/// Reuse the existing readiness observation. The runtime owns tokenization.
fn context_limit_reply(output : Int32, observed : Int32?) -> HttpReply? {
  guard observed is Some(window) && output >= window else { return None }
  Some(
    api_error(
      400,
      "ContextWindowExceeded",
      "max_tokens \{output} leaves no input space in the \{window}-token context window. Reserve space for your messages by reducing max_tokens",
      false,
    ),
  )
}
