///|
/// This POST owns the connection through the final frame. After its body
/// has been consumed, EOF must interrupt even a blocked upstream POST,
/// before the model has written any headers or SSE data. The caller's
/// deferred client.close() then propagates cancellation to the worker.
pub async fn until_peer_closes(
  connection : @http.ServerConnection,
  relay : async () -> Unit,
) -> Unit {
  @async.with_task_group(group => {
    group.spawn_bg(
      () => {
        ignore(connection.read_request()) catch {
          _ => ()
        }
        connection.close()
        group.return_immediately(())
      },
      no_wait=true,
    )
    relay()
  })
}
