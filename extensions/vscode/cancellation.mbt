///|
/// Capture the authority once and share one pending request between gestures.
fn cancellation(args : @js.Value) -> @js.Value raise {
  let workload = s(args, "workloadId")
  let url = operation_endpoint(g(args, "base"), workload, "cancel")
  let mut finished = false
  let mut pending = undef()
  let mut controller = undef()
  let ignored = obj({ "state": v("ignored") })
  fn publish(status : @js.Value) -> @js.Value {
    let listener = g(args, "onStatus")
    if !finished && exists(listener) {
      apply(listener, [status]) |> ignore
    }
    status
  }
  fn request() -> @js.Value {
    if finished {
      return call(global("Promise"), "resolve", [ignored])
    }
    if exists(pending) {
      return pending
    }
    pending = promise(() => {
      let _ = wait(undef)
      if finished {
        return ignored
      }
      controller = create("AbortController", [])
      let timer = deadline(
        controller,
        positive_int(g(args, "timeoutMs"), 10000),
      )
      defer @web.clear(Some(timer))
      publish(
        obj({
          "state": v("requesting"),
          "message": v("Requesting server cancellation…"),
        }),
      )
      |> ignore
      try {
        let response = fetch(args, url, controller, body="")
        if n(g(response, "status")) != 202 {
          raise reject_response(response)
        }
        let result = bounded_json(response)
        let receipt = s(result, "receipt")
        guard s(result, "workload_id") == workload &&
          flag(result, "accepted") &&
          receipt != "" &&
          receipt.length() <= 512 &&
          public_text(v(receipt), 512) == receipt else {
          raise ClientError(
            "The cancellation receipt did not match this workload.",
          )
        }
        publish(
          obj({
            "state": v("accepted"),
            "receipt": v(receipt),
            "message": v(
              "Server cancellation accepted. Waiting for the request's terminal outcome.",
            ),
          }),
        )
      } catch {
        error => {
          let detail = if error is ClientError(message) {
            message
          } else if aborted(controller) {
            "The cancellation request reached its local deadline."
          } else {
            "The cancellation request could not be completed."
          }
          publish(
            obj({
              "state": v("unconfirmed"),
              "message": v("Cancellation is not confirmed. " + detail),
            }),
          )
        }
      }
    })
    pending
  }
  fn finish() {
    finished = true
    if exists(controller) {
      invoke(controller, "abort", [])
    }
  }
  obj({ "request": v(request), "finish": v(finish) })
}
