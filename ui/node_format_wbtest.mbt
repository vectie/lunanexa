///|
test "node capacity units preserve readable scale at storage boundaries" {
  assert_eq(storage_gib(-1L), "0 B")
  assert_eq(storage_gib(1023L), "1023 B")
  assert_eq(storage_gib(1024L), "1.0 KiB")
  assert_eq(storage_gib(1073741824L), "1.0 GiB")
  assert_eq(storage_gib(10995116277760L), "10.0 TiB")
  assert_eq(node_count_label(ChineseSimplified, 1000000000L), "10.0亿")
  assert_eq(node_count_label(English, 1000000000L), "1.0B")
}

///|
test "stale node snapshots stay visible and failed initial reads do not show enrollment actions" {
  let base = demo_state()
  let node = { ..base.nodes[0], last_seen: "frozen-heartbeat-fixture", }
  let stale = {
    ..base,
    locale: English,
    route: Nodes,
    cluster_snapshot_stale: true,
    nodes: [node],
  }
  let nodes = render(stale)
  assert_true(nodes.contains("Showing the last known snapshot"))
  assert_true(nodes.contains(">Retry</button>"))
  assert_true(nodes.contains(node.node_id))
  assert_true(nodes.contains("Current heartbeat unknown"))
  assert_false(nodes.contains("frozen-heartbeat-fixture"))
  let overview = render({ ..stale, route: Overview, })
  assert_true(overview.contains("Node status unavailable"))
  assert_false(overview.contains("Node heartbeats healthy"))
  assert_false(overview.contains("frozen-heartbeat-fixture"))
  let empty = render({ ..stale, nodes: [], })
  assert_true(empty.contains("Could not load node data"))
  assert_false(empty.contains("No nodes enrolled"))
  assert_false(empty.contains("Open enrollment policy"))
  assert_false(empty.contains("Storage monitoring is not configured"))
}
