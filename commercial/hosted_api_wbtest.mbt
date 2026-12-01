///|
test "hosted API offer availability binds the live price to one granted project" {
  let offer : HostedApiOffer = {
    offer_id: "hosted-text",
    version: "2026-12",
    model_alias: "partner.text",
    display_name: "Partner Text",
    publisher: "Partner",
    state: Published,
    price_per_request: money(2L, "CNY", 2),
    effective_from_unix_ms: 100L,
    effective_until_unix_ms: 900L,
    maximum_input_bytes: 16384,
    maximum_output_tokens: 8192,
    maximum_concurrent_requests: 3,
  }
  let grant : HostedApiGrant = {
    offer_id: offer.offer_id,
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    project_id: "project-a",
    expires_unix_ms: 800L,
  }
  let catalog = HostedApiCatalog::new([offer], [grant])
  let route = fn(tenant_ref, organization_id, project_id, now) {
    catalog.offer_for_project(
      offer.model_alias,
      tenant_ref,
      organization_id,
      project_id,
      now,
    )
  }
  assert_eq(route("tenant-a", "org-a", "project-a", 100L), Some(offer))
  assert_eq(route("tenant-a", "org-a", "project-a", 99L), None)
  assert_eq(route("tenant-a", "org-a", "project-a", 800L), None)
  assert_eq(route("tenant-a", "org-a", "project-b", 100L), None)
  assert_eq(route("tenant-a", "org-b", "project-a", 100L), None)
  assert_eq(route("tenant-b", "org-a", "project-a", 100L), None)
  let paused = HostedApiCatalog::new([{ ..offer, state: Paused, }], [grant])
  assert_eq(
    paused.offer_for_project(
      offer.model_alias,
      "tenant-a",
      "org-a",
      "project-a",
      100L,
    ),
    None,
  )
  assert_eq(offer.rate_card().unit_price, offer.price_per_request)
  assert_eq(offer.rate_card().meter, HOSTED_API_REQUEST_METER)
  let duplicate = Some(HostedApiCatalog::new([offer, offer], [grant])) catch {
    _ => None
  }
  assert_true(duplicate is None)
}
