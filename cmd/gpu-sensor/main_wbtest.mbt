///|
test "a name alone cannot exempt another process, image, cgroup or user" {
  let digest = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  let rule : Rule = {
    service: "Text",
    role: "llm",
    uid: "123",
    executable: "/opt/serve",
    comm: "python",
    cgroup: "pod-a",
    sha256: digest,
  }
  let id = ["42", "123", "python", "/opt/serve", "pod-a", "10"]
  assert_eq(classify([rule], id, digest, false).1, "LLM")
  assert_eq(classify([rule], id, "", false).1, "Changed")
  assert_eq(
    classify([{ ..rule, role: "graphics", }], id, digest, false).1,
    "Unapproved",
  )
  assert_eq(classify([{ ..rule, role: "graphics", }], id, digest, true).1, "OS")
  assert_eq(classify([rule], [], digest, false).1, "Unverified")
  for i in 1..<5 {
    let altered = id.copy()
    altered[i] = "other"
    assert_eq(classify([rule], altered, digest, false).1, "Unapproved")
  }
}

///|
test "aggregate GPU memory per service without losing smaller nonserving clients" {
  let a : Client = {
    service: "Text",
    reason: "LLM",
    pid: 1,
    key: "a",
    mib: 50,
  }
  let f = aggregate(
    "node-a",
    500000L,
    true,
    [
      { ..a, service: "Desktop", reason: "OS", mib: 1000, },
      a,
      { ..a, key: "b", pid: 2, mib: 45, },
      { key: "c", pid: 3, mib: 67, service: "Image", reason: "Unapproved", },
    ],
    [],
  )
  assert_eq(f.leader, "Text")
  assert_eq(f.mib, 95)
  assert_eq(f.findings.length(), 1)
  assert_eq(f.findings[0].service, "Image")
  assert_true(f.valid("node-a", 500100L))
  assert_false(f.valid("node-b", 500100L))
  assert_false(f.valid("node-a", 535000L))
  let next = aggregate("node-a", 501000L, true, [], f.findings)
  assert_eq(next.leader, "")
  assert_eq(next.findings.length(), 1)
  assert_true(
    aggregate("node-a", 801000L, true, [], next.findings).findings.is_empty(),
  )
  assert_eq(
    aggregate(
      "node-a",
      501000L,
      true,
      [a, { ..a, service: "Other", mib: -1, }],
      [],
    ).mib,
    -1,
  )
}
