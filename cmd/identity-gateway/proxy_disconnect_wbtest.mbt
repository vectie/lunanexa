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
