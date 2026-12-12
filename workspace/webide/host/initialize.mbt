///|
// POSIX link() atomically publishes a complete file without replacing an
// existing name. NFS supports this even when RENAME_NOREPLACE returns EINVAL.
// This runs only in the single-purpose init process before any app is served.
#borrow(source, destination)
extern "c" fn publish_initial_link(
  source : Bytes,
  destination : Bytes,
) -> Int32 = "link"

///|
/// Runs as an init container before ComfyUI starts, with only the workspace
/// volume mounted. The image and custom-node directories stay read-only.
pub async fn initialize_workspace(root : String, model : String) -> Unit {
  if !root.has_prefix("/") ||
    root == "/" ||
    root.has_suffix("/") ||
    root.contains("\u0000") ||
    root.split("/").any(part => part == "." || part == "..") ||
    model.is_empty() ||
    model.length() > 128 ||
    !model.all(c => {
      (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      (c >= '0' && c <= '9') ||
      c == '-' ||
      c == '_' ||
      c == '.' ||
      c == ':'
    }) {
    raise HostError::InvalidConfiguration
  }
  guard @fs.kind(root, follow_symlink=false) is Directory else {
    raise HostError::InvalidConfiguration
  }
  for
    suffix in [
      ".lunanexa-bootstrap", "user", "input", "output", "user/default", "user/default/workflows",
    ] {
    let path = root + "/" + suffix
    @fs.mkdir(path, permission=0o700) catch {
      @os_error.OSError(_) as error if error.is_EEXIST() => {
        guard @fs.kind(path, follow_symlink=false) is Directory else {
          raise HostError::InvalidConfiguration
        }
      }
      error => raise error
    }
  }
  create_initial_file(
    root + "/user/default/workflows/LunaNexa Video - " + model + ".json",
    root + "/.lunanexa-bootstrap/staged.json",
    starter_workflow(model),
  )
  create_initial_file(
    root + "/user/default/comfy.settings.json",
    root + "/.lunanexa-bootstrap/staged.json",
    { "Comfy.UseNewMenu": "Top", "Comfy.TutorialCompleted": true },
  )
}

///|
/// Atomic, no-replace publication preserves edits and refuses symlinks. A
/// crash can leave only the private staging file, never a truncated workflow.
/// This package never initializes a live/shared directory: the init container
/// finishes before the single workspace pod can serve user requests.
async fn create_initial_file(
  path : String,
  staging : String,
  content : Json,
) -> Unit {
  let existing = Some(@fs.kind(path, follow_symlink=false)) catch {
    @os_error.OSError(_) as error if error.is_ENOENT() => None
    error => raise error
  }
  if existing is Some(Regular) {
    return
  }
  if existing is Some(_) {
    raise HostError::InvalidConfiguration
  }
  let staged_kind = Some(@fs.kind(staging, follow_symlink=false)) catch {
    @os_error.OSError(_) as error if error.is_ENOENT() => None
    error => raise error
  }
  if staged_kind is Some(kind) && kind != Regular {
    raise HostError::InvalidConfiguration
  }
  @fs.write_file(
    staging,
    content.stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
    sync=Full,
  )
  if publish_initial_link(@utf8.encode(staging), @utf8.encode(path)) != 0 {
    // A competing completed initialization is safe; every other failure stays
    // closed. In particular, never replace an existing symlink or directory.
    guard @fs.kind(path, follow_symlink=false) is Regular else {
      raise HostError::InvalidConfiguration
    }
  }
  @fs.remove(staging)
}

///|
fn workflow_widget(name : String, kind : String) -> Json {
  { "name": name, "type": kind, "widget": { "name": name }, "link": null }
}

///|
fn starter_workflow(model : String) -> Json {
  {
    "id": "2c90c86d-9f87-4f65-bafd-c98d55c2f491",
    "revision": 0,
    "last_node_id": 2,
    "last_link_id": 1,
    "nodes": [
      {
        "id": 1,
        "type": "LoadVideo",
        "pos": [80, 80],
        "size": [340, 340],
        "flags": {},
        "order": 0,
        "mode": 0,
        "inputs": [workflow_widget("file", "COMBO")],
        "outputs": [{ "name": "VIDEO", "type": "VIDEO", "links": [1] }],
        "properties": { "Node name for S&R": "LoadVideo" },
        "widgets_values": [""],
      },
      {
        "id": 2,
        "type": "SaveVideo",
        "pos": [520, 80],
        "size": [360, 350],
        "flags": {},
        "order": 1,
        "mode": 0,
        "inputs": [
          { "name": "video", "type": "VIDEO", "link": 1 },
          workflow_widget("filename_prefix", "STRING"),
          workflow_widget("format", "COMFY_DYNAMICCOMBO_V3"),
          workflow_widget("format.codec", "COMFY_DYNAMICCOMBO_V3"),
          workflow_widget("codec", "COMFY_DYNAMICCOMBO_V3"),
        ],
        "outputs": [{ "name": "video", "type": "VIDEO", "links": null }],
        "properties": { "Node name for S&R": "SaveVideo" },
        "widgets_values": ["video/LunaNexa", "auto", "auto", "auto"],
        "widgets_values_named": {
          "filename_prefix": "video/LunaNexa",
          "format": "auto",
          "format.codec": "auto",
          "codec": "auto",
        },
      },
    ],
    "links": [[1, 1, 0, 2, 0, "VIDEO"]],
    "groups": [],
    "config": {},
    "extra": {
      "ds": { "scale": 0.9, "offset": [0, 0] },
      "workspace_model": Json(model),
    },
    "version": 0.4,
  }
}
