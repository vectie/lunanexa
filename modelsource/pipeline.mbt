///|
priv struct TransferFile {
  file : ModelScopeFile
  path : String
  prefix : Int64
}

///|
async fn staged_length(path : String, size : Int64) -> Int64 {
  if @fs.exists(path) {
    guard @fs.kind(path, follow_symlink=false) == Regular else {
      raise FilesystemRejected
    }
    let existing = @fs.open(path, mode=ReadOnly)
    defer existing.close()
    let length = existing.size()
    if length <= size {
      return length
    }
  }
  if size == 0L {
    @fs.write_file(path, b"", create_mode=CreateOrTruncate, permission=0o600)
  }
  0L
}

///|
// Both import workers share one disk reader. A waiting checksum never holds
// the download queue, the store lock or a network connection.
async fn ModelScopeClient::check_file(
  self : ModelScopeClient,
  item : TransferFile,
  cancelled : async () -> Bool,
) -> Bool {
  self.checks.acquire()
  defer self.checks.release()
  if cancelled() {
    raise ImportCancelled
  }
  verified_file(item.path, item.file.sha256, cancelled)
}

///|
// A file belongs to exactly one queue or one active operation. The queues
// hold metadata only, bounded by the manifest. Repairs use the same writer.
async fn ModelScopeClient::transfer_files(
  self : ModelScopeClient,
  model_id : String,
  revision : String,
  files : Array[(ModelScopeFile, String)],
  report : async (Int64, Int32) -> Unit,
  cancelled : async () -> Bool,
) -> Unit {
  let downloads : @async.Queue[TransferFile?] = Queue(kind=Unbounded)
  let ready : @async.Queue[TransferFile] = Queue(kind=Unbounded)
  let mut bytes = 0L
  let mut verified = 0
  for (file, path) in files {
    if cancelled() {
      raise ImportCancelled
    }
    let prefix = staged_length(path, file.size)
    bytes += prefix
    let item = TransferFile::{ file, path, prefix, }
    if prefix == file.size {
      ready.put(item)
    } else {
      downloads.put(Some(item))
    }
  }
  report(bytes, verified)
  @async.with_task_group <| group => {
    // A large file can spend minutes in the OS checksum utility. Cancellation
    // must also interrupt that child when no more network reads are pending.
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        @async.sleep(1000)
        if cancelled() {
          raise ImportCancelled
        }
      }
    })
    group.spawn_bg(() => {
      while downloads.get() is Some(item) {
        self.write_ranges(
          model_id,
          revision,
          item.file,
          item.path,
          item.prefix,
          delta => {
            bytes += delta
            report(bytes, verified)
          },
          cancelled,
        )
        ready.put(item)
      }
    })
    while verified < files.length() {
      let item = ready.get()
      if self.check_file(item, cancelled) {
        verified += 1
      } else if item.prefix > 0L {
        // A resumed prefix may belong to an older revision. Replace only
        // this file once, and never trust the replacement without a check.
        bytes -= item.file.size
        downloads.put(Some({ ..item, prefix: 0L, }))
      } else {
        raise FileDigestMismatch
      }
      report(bytes, verified)
    }
    downloads.put(None)
    if cancelled() {
      raise ImportCancelled
    }
  }
}

///|
/// Download one revision into private staging. Progress counts staged bytes
/// and verified files separately. Only successful return permits publication.
pub async fn ModelScopeClient::download_tree(
  self : ModelScopeClient,
  model_id : String,
  tree : ModelScopeTree,
  staging : String,
  progress : async (Int64, Int32) -> Unit,
  cancelled : async () -> Bool,
) -> Unit {
  let files = []
  let paths : Set[String] = Set([])
  for file in tree.files {
    guard valid_repository_path(file.path) && !paths.contains(file.path) else {
      raise InvalidRepositoryPath
    }
    paths.insert(file.path)
    if file.path.rev_find("/") is Some(i) {
      @fs.mkdir(
        staging + "/" + file.path[:i].to_owned(),
        permission=0o700,
        recursive=true,
        allow_exist=true,
      )
    }
    files.push((file, staging + "/" + file.path))
  }
  self.transfer_files(model_id, tree.revision, files, progress, cancelled)
}

///|
/// Single-file callers receive byte deltas and wait for verified content.
pub async fn ModelScopeClient::download_file(
  self : ModelScopeClient,
  model_id : String,
  revision : String,
  file : ModelScopeFile,
  destination : String,
  progress : async (Int64) -> Unit,
  cancelled : async () -> Bool,
) -> Unit {
  let mut last = 0L
  self.transfer_files(
    model_id,
    revision,
    [(file, destination)],
    (bytes, _) => {
      let delta = bytes - last
      last = bytes
      if delta != 0L {
        progress(delta)
      }
    },
    cancelled,
  )
}
