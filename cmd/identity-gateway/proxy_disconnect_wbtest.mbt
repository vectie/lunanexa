///|
async test "an interrupted buffered response never reaches the fallback HTTP writer" {
  let upstream = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer upstream.close()
  let proxy = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer proxy.close()
  @async.with_timeout(10000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        upstream.run_forever(
          (_, reader, peer) => {
            ignore(reader.read_all())
            peer.send_response(200, "OK")
            peer.write(Bytes::make(8 * 1024 * 1024, b'x'))
            peer.end_response()
          },
          allow_failure=true,
        )
      })
      let finished = group.spawn(() => {
        let (conn, _) = proxy.accept()
        defer conn.close()
        let request = conn.read_request()
        // Propagating a write failure here would invoke the outer 503 writer.
        proxy_request(
          request,
          conn,
          conn,
          "http://\{upstream.addr}",
          no_store=false,
        )
      })
      let client = @http.Client("http://\{proxy.addr}")
      defer client.close()
      let response = client.get("/bundle.js")
      assert_eq(response.code, 200)
      assert_eq(header(response.headers, "Content-Length"), Some("8388608"))
      assert_eq(client.read_exactly(1), b"x")
      client.close()
      finished.wait()
    })
  })
}

///|
async test "public chat abort propagates before the controller sends headers" {
  let controller = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer controller.close()
  let gateway = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer gateway.close()
  @async.with_timeout(3000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (c, _) = gateway.accept()
        defer c.close()
        let req = c.read_request()
        proxy_request(req, c, c, "http://\{controller.addr}", no_store=true)
      })
      let client = @socket.Tcp::connect(gateway.addr)
      defer client.close()
      client.write(
        "POST /v1/chat/completions HTTP/1.1\r\nHost: test\r\nContent-Length: 2\r\n\r\n{}",
      )
      let (peer, _) = controller.accept()
      defer peer.close()
      ignore(peer.read_request())
      assert_eq(peer.read_all().text(), "{}")
      client.close()
      let closed = try {
        ignore(peer.read_request())
        false
      } catch {
        _ => true
      }
      assert_true(closed)
    })
  })
}
