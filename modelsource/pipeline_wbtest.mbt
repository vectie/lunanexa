///|
fn pipeline_file(path : String, data : Bytes) -> ModelScopeFile {
  {
    path,
    size: data.length().to_int64(),
    revision: "rev1",
    sha256: @crypto.bytes_to_hex_string(@crypto.sha256(data)),
    lfs: true,
  }
}

///|
async test "two imports keep writing behind a blocked checksum and cannot publish early" {
  let dir = @fs.tmpdir(prefix="lnx-background-")
  defer @fs.rmdir(dir, recursive=true)
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let client : ModelScopeClient = {
    origin: "http://\{server.addr}",
    checks: Mutex(),
  }
  let requests : Array[String] = []
  let held = Ref(true)
  let finished = Ref(0)
  let written : @async.Queue[String] = Queue(kind=Unbounded)
  let tree : ModelScopeTree = {
    revision: "rev1",
    files: [pipeline_file("one", b"abc"), pipeline_file("more/two", b"abc")],
  }
  @async.with_timeout(6000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        server.run_forever((request, _, conn) => {
          let range = request.headers.get("Range").unwrap_or("")
          requests.push(range)
          let partial = range == "bytes=1-2"
          conn.send_response(206, "Partial Content", extra_headers={
            "Content-Range": if partial {
              "bytes 1-2/3"
            } else {
              "bytes 0-2/3"
            },
          })
          conn.write_string(if partial { "bc" } else { "abc" })
          conn.end_response()
        })
      })
      client.checks.acquire()
      for name in ["weights", "engram"] {
        let folder = dir + "/" + name
        @fs.mkdir(folder)
        @fs.write_file(folder + "/one", b"a")
        group.spawn_bg(() => {
          let checkpoints : Array[(Int64, Int32)] = []
          client.download_tree(
            "owner/" + name,
            tree,
            folder,
            (bytes, count) => {
              checkpoints.push((bytes, count))
              if held.val && bytes == 6L && count == 0 {
                written.put(name)
              }
            },
            () => false,
          )
          assert_false(held.val)
          assert_eq(checkpoints[0], (1L, 0))
          assert_eq(checkpoints.last(), Some((6L, 2)))
          finished.val += 1
        })
      }
      let first = written.get()
      let second = written.get()
      assert_true(first != second)
      assert_eq(finished.val, 0)
      assert_eq(requests.filter(r => r == "bytes=1-2").length(), 2)
      assert_eq(requests.filter(r => r == "bytes=0-2").length(), 2)
      held.val = false
      client.checks.release()
    })
  })
  assert_eq(finished.val, 2)
}

///|
async test "stale complete file gets one repair and wrong replacement blocks publication" {
  let dir = @fs.tmpdir(prefix="lnx-recheck-")
  defer @fs.rmdir(dir, recursive=true)
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let client : ModelScopeClient = {
    origin: "http://\{server.addr}",
    checks: Mutex(),
  }
  let requests = Ref(0)
  let tree : ModelScopeTree = {
    revision: "rev1",
    files: [pipeline_file("a", b"one"), pipeline_file("b", b"two")],
  }
  @fs.write_file(dir + "/a", "one")
  @fs.write_file(dir + "/b", "old")
  let counters : Array[(Int64, Int32)] = []
  @async.with_timeout(5000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        server.run_forever((request, _, conn) => {
          requests.val += 1
          assert_eq(request.headers.get("Range"), Some("bytes=0-2"))
          conn.send_response(206, "Partial Content", extra_headers={
            "Content-Range": "bytes 0-2/3",
          })
          conn.write_string(if requests.val == 1 { "bad" } else { "two" })
          conn.end_response()
        })
      })
      let report : async (Int64, Int32) -> Unit = (bytes, count) => {
        counters.push((bytes, count))
      }
      try
        client.download_tree("owner/test", tree, dir, report, () => false)
      catch {
        ModelSourceError::FileDigestMismatch => ()
        _ => fail("unexpected error")
      } noraise {
        _ => fail("bad download was published")
      }
      assert_eq(requests.val, 1)
      assert_eq(counters.last(), Some((6L, 1)))
      assert_true(counters.contains((3L, 1)))
      client.download_tree("owner/test", tree, dir, report, () => false)
      assert_eq(requests.val, 2)
      assert_eq(counters.last(), Some((6L, 2)))
      assert_eq(@fs.read_file(dir + "/b").text(), "two")
    })
  })
}

///|
async test "cancellation during verification leaves resumable files and releases the queue" {
  let dir = @fs.tmpdir(prefix="lnx-cancel-check-")
  defer @fs.rmdir(dir, recursive=true)
  let client = ModelScopeClient::new()
  @fs.write_file(dir + "/data", "abc")
  let tree : ModelScopeTree = {
    revision: "rev1",
    files: [pipeline_file("data", b"abc")],
  }
  client.checks.acquire()
  let cancel = Ref(false)
  try
    @async.with_timeout(3000, () => {
      client.download_tree(
        "owner/test",
        tree,
        dir,
        (_, _) => cancel.val = true,
        () => cancel.val,
      )
    })
  catch {
    ModelSourceError::ImportCancelled => ()
    _ => fail("waiting for the reader blocked cancellation")
  } noraise {
    _ => fail("cancelled import passed")
  }
  client.checks.release()
  assert_eq(@fs.read_file(dir + "/data").text(), "abc")
  @async.with_timeout(2000, () => {
    client.download_tree("owner/test", tree, dir, (_, _) => (), () => false)
  })
}
