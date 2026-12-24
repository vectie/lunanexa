///|
test "route proof is specific to one current pod and expires" {
  assert_true(current_route("a 100\n", "a", 101000L))
  for bad in ["b 100", "a 50", "a 110", "", "a abc", "a 100 100"] {
    assert_false(current_route(bad, "a", 101000L))
  }
}

///|
async test "complete file verification rejects same-length corruption" {
  let dir = @fs.tmpdir(prefix="lnx-file-")
  defer @fs.rmdir(dir, recursive=true)
  let path = dir + "/file"
  @fs.write_file(path, "abc")
  let expected = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
  assert_true(verified_file(path, expected, () => false))
  @fs.write_file(path, "abd", create_mode=CreateOrTruncate)
  assert_false(verified_file(path, expected, () => false))
}

///|
async test "two workers claim distinct imports and preserve a racing cancel on restart" {
  let dir = @fs.tmpdir(prefix="import-parallel-")
  defer @fs.rmdir(dir, recursive=true)
  let path = dir + "/imports.json"
  let store = FileImportStore::open(path)
  let a = store.create(
    { model_id: "owner/weights", revision: "main", },
    "mit",
    1L,
  )
  let b = store.create(
    { model_id: "owner/tables", revision: "main", },
    "mit",
    2L,
  )
  @async.with_task_group(fn(group) {
    for _ in 0..<2 {
      group.spawn_bg(allow_failure=false, () => {
        guard store.next_queued() is Some(job) else { fail("no second job") }
        ignore(store.replace({ ..job, bytes_completed: 23L, }))
      })
    }
  })
  assert_true(store.next_queued() is None)
  guard store.get(a.import_id) is Some(stale) else { fail("lost import") }
  ignore(store.cancel(a.import_id, 4L))
  assert_true(store.replace(stale).cancel_requested)
  let recovered = FileImportStore::open(path)
  assert_eq(recovered.get(a.import_id).unwrap().state, Cancelled)
  let remaining = recovered.next_queued().unwrap()
  assert_eq(remaining.import_id, b.import_id)
  assert_eq(remaining.bytes_completed, 23L)
  assert_true(recovered.next_queued() is None)
}

///|
async test "a partial response and a 503 retry at the last committed byte" {
  let dir = @fs.tmpdir(prefix="model-resume-")
  defer @fs.rmdir(dir, recursive=true)
  let path = dir + "/model.bin"
  @fs.write_file(path, "ab")
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let client : ModelScopeClient = {
    origin: "http://\{server.addr}",
    checks: Mutex(),
  }
  let requests : Array[String] = []
  let progress = Ref(0L)
  @async.with_timeout(10000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, allow_failure=true, () => {
        server.run_forever(allow_failure=true, (request, _, conn) => {
          requests.push(request.headers.get("Range").unwrap_or(""))
          match requests.length() {
            1 => {
              conn.send_response(206, "Partial Content", extra_headers={
                "Content-Range": "bytes 2-5/6",
              })
              conn.write_string("cd")
            }
            2 => conn.send_response(503, "Unavailable")
            _ => {
              conn.send_response(206, "Partial Content", extra_headers={
                "Content-Range": "bytes 4-5/6",
              })
              conn.write_string("ef")
            }
          }
          conn.end_response()
        })
      })
      client.download_file(
        "owner/model",
        "main",
        {
          path: "model.bin",
          size: 6L,
          sha256: @crypto.bytes_to_hex_string(@crypto.sha256(b"abcdef")),
          revision: "main",
          lfs: true,
        },
        path,
        delta => progress.val += delta,
        () => false,
      )
    })
  })
  assert_eq(requests, ["bytes=2-5", "bytes=4-5", "bytes=4-5"])
  assert_eq(progress.val, 6L)
  assert_eq(@fs.read_file(path).text(), "abcdef")
}

///|
async test "permanent failures and cancellation never restart a transfer" {
  assert_true(temporary_status(429))
  assert_false(temporary_status(403))
  let attempts = Ref(0)
  try
    resume_transfer(() => false, () => {
      attempts.val += 1
      raise ModelSourceError::InvalidUpstreamResponse
    })
  catch {
    ModelSourceError::InvalidUpstreamResponse => ()
    _ => fail("unexpected error")
  } noraise {
    value => {
      let _ : Unit = value
      fail("invalid Range was accepted")
    }
  }
  try
    resume_transfer(() => attempts.val == 2, () => {
      attempts.val += 1
      raise TransferInterruption::Transport
    })
  catch {
    ModelSourceError::ImportCancelled => ()
    _ => fail("expected cancellation")
  } noraise {
    value => {
      let _ : Unit = value
      fail("unexpected success")
    }
  }
  assert_eq(attempts.val, 2)
}
