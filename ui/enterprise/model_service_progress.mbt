///|
extern "js" fn model_service_browser_time() -> Int64 = "() => BigInt(Date.now())"

///|
pub fn ExternalModelServiceView::can_start_runtime(
  self : ExternalModelServiceView,
  now_unix_ms : Int64,
) -> Bool {
  (
    self.restore_model_alias is Some(_) ||
    (self.can_stop && self.state == "Stopped")
  ) &&
  !self.transition.map_or(false, transition => transition.is_active(now_unix_ms))
}

///|
pub fn ExternalModelServiceView::can_stop_runtime(
  self : ExternalModelServiceView,
  now_unix_ms : Int64,
) -> Bool {
  self.can_stop &&
  (match self.transition {
    Some(transition) if transition.is_active(now_unix_ms) =>
      transition.kind == Starting
    _ => self.state == "Running" || self.state == "Partial"
  })
}

///|
fn model_service_status_label(
  service : ExternalModelServiceView,
  now : Int64,
  locale : @i18n.Locale,
) -> String {
  match service.transition {
    Some(transition) => {
      let active = transition.is_active(now)
      match transition.kind {
        Starting if active => copy(locale, "Starting…", "启动中…")
        Stopping if active => copy(locale, "Stopping…", "停止中…")
        Starting => copy(locale, "Start unconfirmed", "启动未确认")
        Stopping => copy(locale, "Stop unconfirmed", "停止未确认")
      }
    }
    None =>
      match service.state {
        "Running" =>
          if service.ready {
            copy(locale, "Running", "运行中")
          } else {
            copy(locale, "Inference not ready", "推理尚未就绪")
          }
        "Stopped" => copy(locale, "Stopped", "已停止")
        "Partial" => copy(locale, "Service not ready", "服务尚未就绪")
        "Unavailable" =>
          copy(locale, "Service status unavailable", "服务状态暂不可用")
        _ =>
          copy(
            locale, "Externally operated; stop is not yet available", "站外运行 · 暂不可在此停止",
          )
      }
  }
}

///|
fn model_service_needs_attention(
  service : ExternalModelServiceView,
  now : Int64,
) -> Bool {
  match service.transition {
    Some(transition) => !transition.is_active(now)
    None => service.state == "Partial" || service.state == "Unavailable"
  }
}
