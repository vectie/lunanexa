///|
async fn read_hosted_api_file(path : String, limit : Int32) -> String {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let contents = @buffer.Buffer(capacity=limit.min(8192))
  for total = 0 {
    match file.read_some(max_len=(limit - total + 1).min(8192)) {
      None => return @utf8.decode(contents.to_bytes())
      Some(chunk) => {
        let next = total + chunk.length()
        guard next <= limit else {
          raise Failure("hosted API configuration file is too large")
        }
        contents.write_bytesview(chunk[:])
        continue next
      }
    }
  }
}

///|
async fn configure_hosted_api(service : @api.ApiService) -> @api.ApiService {
  guard @env.get_env_var("LUNANEXA_HOSTED_API_CONFIG_FILE") is Some(path) else {
    return service
  }
  guard path.has_prefix("/") &&
    @env.get_env_var("LUNANEXA_HOSTED_API_SECRET_DIR") is Some(directory) &&
    directory.has_prefix("/") else {
    raise Failure(
      "hosted API configuration and secret mount paths are required",
    )
  }
  let config : @api.HostedApiConfig = @json.from_json(
    @json.parse(read_hosted_api_file(path, 262144)),
  ) catch {
    _ => raise Failure("failed to load hosted API configuration")
  }
  let mount = @fs.realpath(directory) catch {
    _ => raise Failure("hosted API secret mount is unavailable")
  }
  let credentials : Map[String, String] = Map([])
  for upstream in config.upstreams {
    let name = upstream.credential_ref
    guard @api.HostedApiUpstream::valid_credential_ref(name) else {
      raise Failure("hosted API credential reference is invalid")
    }
    if credentials.contains(name) {
      continue
    }
    let token = try {
      let resolved = @fs.realpath(mount + "/" + name)
      guard resolved.has_prefix(mount + "/") &&
        @fs.kind(resolved, follow_symlink=true) == Regular else {
        raise Failure("invalid credential file")
      }
      read_hosted_api_file(resolved, 4096).trim().to_owned()
    } catch {
      _ => raise Failure("failed to read hosted API credential reference")
    }
    credentials[name] = token
  }
  service.with_hosted_api(config, credentials)
}
