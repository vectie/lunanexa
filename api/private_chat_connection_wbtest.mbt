///|
async test "private chat abort closes upstream before headers or during SSE" {
  for stream in [false, true] {
    let gateway = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    defer gateway.close()
    let worker = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    defer worker.close()
    @async.with_timeout(3000, () => {
      let caller = @socket.Tcp::connect(gateway.addr)
      defer caller.close()
      caller.write(
        "POST / HTTP/1.1\r\nHost: test\r\nContent-Length: 2\r\n\r\n{}",
      )
      let (c, _) = gateway.accept()
      defer c.close()
      ignore(c.read_request())
      ignore(c.read_all())
      @async.with_task_group(group => {
        group.spawn_bg(() => {
          let client = @http.Client("http://\{worker.addr}")
          defer client.close()
          @chatrelay.until_peer_closes(c, () => {
            ignore(client.post("/v1/chat/completions", "{}"))
            ignore(client.read_all())
          })
        })
        let (peer, _) = worker.accept()
        defer peer.close()
        ignore(peer.read_request())
        ignore(peer.read_all())
        if stream {
          peer.send_response(200, "OK", extra_headers={
            "Content-Type": "text/event-stream",
          })
          peer.write(": queued\n\n")
          peer.flush()
          @async.sleep(5)
        }
        caller.close()
        let disconnected = try {
          ignore(peer.read_request())
          false
        } catch {
          _ => true
        }
        assert_true(disconnected)
      })
    })
  }
}

///|
async test "private chat finishes normally while downstream stays open" {
  let gateway = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer gateway.close()
  let caller = @http.Client("http://\{gateway.addr}")
  defer caller.close()
  @async.with_timeout(3000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (c, _) = gateway.accept()
        defer c.close()
        ignore(c.read_request())
        ignore(c.read_all())
        @chatrelay.until_peer_closes(c, () => {
          @async.sleep(5)
          c.send_response(200, "OK", extra_headers={ "Connection": "close" })
          c.write("done")
          c.end_response()
        })
      })
      let response = caller.post("/", "{}")
      assert_eq(response.code, 200)
      assert_eq(caller.read_all().text(), "done")
    })
  })
}
