///|
test "an unloaded rental never shows or previews another order and resolves after refresh" {
  let manifest = @contractdoc.undertaking_ofl_manifest()
  let packet = @contractdoc.new_packet(
    manifest,
    "other-packet",
    "key",
    "tenant-b",
    "org-b",
    "subject-b",
    "other-order",
    None,
    [MasterLease],
    1000L,
  )
  let initial = {
    ..@contract_documents.default_state(English),
    actor_owner: CustomerMessenger,
    manifest: Some(manifest),
    available_manifests: [manifest],
    packets: [packet],
    selected_packet_id: Some(packet.packet_id),
  }
  let focused = initial.open_order("rental-a", "tenant-a", manifest.template_id)
  assert_eq(focused.selected_packet_id, None)
  assert_true(focused.preview_request() is None)
  assert_false(@contract_documents.render(focused).contains("other-packet"))
  let mine = {
    ..packet,
    packet_id: "mine",
    order_ref: "rental-a",
    tenant_ref: "tenant-a",
  }
  let loaded = { ..focused, packets: [packet, mine], }.restore_order_context()
  assert_eq(loaded.selected_packet_id, Some("mine"))
  assert_eq(loaded.creation_order_ref, "rental-a")
  let draft = loaded.update(
    FieldChanged("lessee.legal_name", "Unsaved company"),
  )
  assert_eq(
    draft.open_order("rental-a", "tenant-a", manifest.template_id).draft_values,
    draft.draft_values,
  )
}

///|
test "user access with no tenant contract does not fall back to another tenant" {
  let manifest = @contractdoc.undertaking_ofl_manifest()
  let packet = @contractdoc.new_packet(
    manifest,
    "other-packet",
    "key",
    "other-tenant",
    "other-org",
    "other-subject",
    "other-order",
    None,
    [MasterLease],
    1000L,
  )
  let state = {
    ..@contract_documents.default_state(English),
    manifest: Some(manifest),
    available_manifests: [manifest],
    packets: [packet],
  }.update(SelectTenant("new-tenant"))
  assert_eq(state.selected_packet_id, None)
  assert_true(state.preview_request() is None)
  assert_eq(state.current_order(), None)
  assert_false(@contract_documents.render(state).contains("other-packet"))
}

///|
test "order entry opens the current packet while an explicitly selected history remains readable" {
  let manifest = @contractdoc.undertaking_ofl_manifest()
  let current = @contractdoc.new_packet(
    manifest,
    "current",
    "key",
    "tenant-a",
    "org-a",
    "subject-a",
    "order-a",
    None,
    [MasterLease],
    1000L,
  )
  let archived = {
    ..current,
    packet_id: "historical",
    state: Superseded,
    supersession: Some({
      successor_ref: current.packet_id,
      reason: "updated",
      superseded_by: "operator",
      superseded_unix_ms: 2000L,
    }),
  }
  let state = {
    ..@contract_documents.default_state(English),
    manifest: Some(manifest),
    packets: [archived, current],
    selected_packet_id: Some(archived.packet_id),
    preview_loading: true,
    order_context: Some("order-a"),
    selected_tenant_ref: Some("tenant-a"),
  }
  assert_eq(
    state.restore_order_context().selected_packet_id,
    Some(archived.packet_id),
  )
  let work = state.open_order("order-a", "tenant-a", manifest.template_id)
  assert_eq(work.selected_packet_id, Some(current.packet_id))
  assert_false(work.preview_loading)
  let archived_only = { ..state, packets: [archived], }
  assert_eq(
    archived_only.open_order("order-a", "tenant-a", manifest.template_id).selected_packet_id,
    Some(archived.packet_id),
  )
}

///|
test "historical contract links to the visible successor and follows its order with no stale preview" {
  let manifest = @contractdoc.undertaking_ofl_manifest()
  let successor = @contractdoc.new_packet(
    manifest,
    "successor",
    "key",
    "tenant-a",
    "org-a",
    "subject-a",
    "renewal-order",
    None,
    [MasterLease],
    1000L,
  )
  let archived = {
    ..successor,
    packet_id: "historical",
    order_ref: "prior-order",
    state: Superseded,
    supersession: Some({
      successor_ref: successor.packet_id,
      reason: "renewed",
      superseded_by: "operator",
      superseded_unix_ms: 2000L,
    }),
  }
  let state = {
    ..@contract_documents.default_state(English),
    manifest: Some(manifest),
    packets: [archived, successor],
    selected_packet_id: Some(archived.packet_id),
    order_context: Some(archived.order_ref),
    selected_tenant_ref: Some(archived.tenant_ref),
  }
  assert_true(
    @contract_documents.render(state).contains("Open successor packet"),
  )
  let opened = state.update(FollowSuccessor(archived.packet_id))
  assert_eq(opened.selected_packet_id, Some(successor.packet_id))
  assert_eq(opened.current_order(), Some(successor.order_ref))
  assert_true(opened.update(FollowSuccessor(archived.packet_id)) == opened)
  let unrelated = {
    ..state,
    packets: [archived, { ..successor, organization_id: "org-b", }],
  }
  assert_false(
    @contract_documents.render(unrelated).contains("Open successor packet"),
  )
  assert_true(
    unrelated.update(FollowSuccessor(archived.packet_id)) == unrelated,
  )
  let obsolete : @contractdoc.ContractPreviewDocument = {
    engine: "moonleaf",
    packet_id: archived.packet_id,
    packet_revision: archived.revision,
    form: MasterLease,
    blocks: [],
    pages: [],
    diagnostic_codes: [],
    page_width_twips: None,
    page_height_twips: None,
    margin_top_twips: None,
    margin_right_twips: None,
    margin_bottom_twips: None,
    margin_left_twips: None,
  }
  assert_true(opened.update(PreviewLoaded(obsolete)) == opened)
  let preview = {
    ..obsolete,
    packet_id: successor.packet_id,
    packet_revision: successor.revision,
  }
  assert_eq(opened.update(PreviewLoaded(preview)).preview, Some(preview))
}

///|
test "only one current passed scan is selected without inventing a signing date" {
  let manifest = @contractdoc.undertaking_manifest()
  let packet = @contractdoc.new_packet(
    manifest,
    "packet",
    "key",
    "tenant",
    "org",
    "subject",
    "order",
    None,
    [MasterLease],
    1000L,
  )
  let state = {
    ..@contract_documents.default_state(English),
    packets: [packet],
    confirmation: Some(SubmitUndertaking("packet", 1L, "", "")),
    signed_artifacts: [("order", "scan", "v1", 2000L)],
  }
  assert_eq(
    state.select_only_signed_scan().confirmation,
    Some(SubmitUndertaking("packet", 1L, "scan", "")),
  )
  let ambiguous = {
    ..state,
    signed_artifacts: [
      ..state.signed_artifacts,
      ("order", "scan2", "v2", 3000L),
    ],
  }
  assert_eq(
    ambiguous.select_only_signed_scan().confirmation,
    state.confirmation,
  )
}
