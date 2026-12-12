///|
/// Synchronizes request budgets on existing active leases derived from an
/// exact policy receipt. It never creates access, renews a lease, resets usage,
/// or changes concurrency. Persistence is atomic within the workspace domain.
pub async fn FileWorkspaceDirectory::sync_policy_output_budget(
  self : FileWorkspaceDirectory,
  tenant_ref : String,
  policy_receipt : String,
  output_tokens : Int32,
  now : Int64,
  input_bytes? : Int32,
) -> Int32 {
  if output_tokens <= 0 || output_tokens > 131072 {
    raise @workspace.WorkspaceDirectoryError::InvalidDirectoryState(
      "invalid output budget",
    )
  }
  if input_bytes is Some(value) && (value <= 0 || value > 65536) {
    raise @workspace.WorkspaceDirectoryError::InvalidDirectoryState(
      "invalid input budget",
    )
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.leases.copy()
  errdefer {
    self.leases = previous
  }
  let mut changed = 0
  for id, lease in previous {
    if lease.tenant_ref != tenant_ref ||
      lease.policy_receipt != policy_receipt ||
      lease.state != Active ||
      now < lease.starts_unix_ms ||
      now >= lease.expires_unix_ms {
      continue
    }
    guard user_for_subject(self.users, lease.subject_ref) is Some(user) &&
      self.has_grant_for_lease_unlocked(user, lease, now) else {
      continue
    }
    let capabilities = lease.limits.capabilities.map(limit => {
      if limit.capability == TextGenerate {
        {
          ..limit,
          max_output_units_per_request: output_tokens,
          max_input_units_per_request: input_bytes.unwrap_or(
            limit.max_input_units_per_request,
          ),
        }
      } else {
        limit
      }
    })
    let updated = { ..lease, limits: { ..lease.limits, capabilities, }, }
    @workspace.validate_workspace_lease(updated)
    if updated != lease {
      self.leases[id] = updated
      changed += 1
    }
  }
  if changed > 0 {
    self.persist()
  }
  changed
}

///|
/// Adjusts only the input allowance of a current non-trial text lease. The
/// expected value prevents an operator from overwriting a concurrent edit.
pub async fn FileWorkspaceDirectory::update_text_input_budget(
  self : FileWorkspaceDirectory,
  lease_id : String,
  expected_input_bytes : Int32,
  input_bytes : Int32,
  now : Int64,
) -> Bool {
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.leases.get(lease_id) is Some(lease) &&
    lease.state == Active &&
    now >= lease.starts_unix_ms &&
    now < lease.expires_unix_ms &&
    !lease.policy_receipt.has_prefix("trial:") &&
    user_for_subject(self.users, lease.subject_ref) is Some(user) &&
    self.has_grant_for_lease_unlocked(user, lease, now) &&
    @workspace.capability_limit(lease, TextGenerate) is Some(current) else {
    raise @workspace.WorkspaceDirectoryError::InvalidDirectoryState(
      "a current non-trial text lease with a live grant is required",
    )
  }
  if current.max_input_units_per_request == input_bytes {
    return false
  }
  if current.max_input_units_per_request != expected_input_bytes {
    raise @workspace.WorkspaceDirectoryError::InvalidDirectoryState(
      "the current text input budget changed",
    )
  }
  let revised = { ..current, max_input_units_per_request: input_bytes, }
  @workspace.validate_capability_limit(revised)
  let capabilities = lease.limits.capabilities.map(limit => {
    if limit.capability == TextGenerate {
      revised
    } else {
      limit
    }
  })
  let updated = { ..lease, limits: { ..lease.limits, capabilities, }, }
  errdefer {
    self.leases[lease_id] = lease
  }
  self.leases[lease_id] = updated
  self.persist()
  true
}
