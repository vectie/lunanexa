// Generated from docs-site/src/admin by moon run docs-site/build.mbtx
(() => {
  function _M0TPB5ArrayGUssEE(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  function $_mb_0(param0, param1, param2, param3) {
    this.locale = param0;
    this.pending = param1;
    this.payload = param2;
    this.report = param3;
  }
  function $_mb_1() {}
  $_mb_1.prototype.$tag = 0;
  var $_mb_2 = new $_mb_1();
  function $_mb_3(param0) {
    this._0 = param0;
  }
  $_mb_3.prototype.$tag = 1;
  function $_mb_4(param0, param1, param2) {
    this.buf = param0;
    this.start = param1;
    this.end = param2;
  }
  function $_mb_5(param0, param1, param2) {
    this.str = param0;
    this.start = param1;
    this.end = param2;
  }
  function $oob() {
    throw new Error("Index out of bounds");
  }
  class $PanicError extends Error {}
  function $panic(message) {
    throw new $PanicError(message);
  }
  function $_mb_6(param0) {
    this.val = param0;
  }
  var $_mb_7 = () => {
    const cryptoObj = globalThis.crypto;
    if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
      try {
        const array = new Uint32Array(1);
        cryptoObj.getRandomValues(array);
        return array[0] | 0; // Convert to signed 32
      } catch (_) {
        // The host refuses Web Crypto here, e.g. Workers at module load
      }
    }
    return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
  };
  var $_mb_8 = (x, radix) => {
    return x.toString(radix);
  };
  function _M0TPB4IterGcE(param0, param1) {
    this.f = param0;
    this.size_hint = param1;
  }
  function $make_array_len_and_init(a, b) {
    const arr = new Array(a);
    arr.fill(b);
    return arr;
  }
  function _M0TPB8MutLocalGiE(param0) {
    this.val = param0;
  }
  var $_mb_9 = (s, start, end, p) => {
    if (end - start < p.length) return -1;
    if (end === s.length) return s.indexOf(p, start);
    const i = s.substring(start, end).indexOf(p);
    return i < 0 ? i : start + i;
  };
  var $_mb_10 = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
  var $_mb_11 = (c) => String.fromCharCode(c);
  function _M0TPB5ArrayGsE(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  function $_mb_12(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  function _M0TPB3MapGssE(param0, param1, param2, param3, param4, param5, param6) {
    this.entries = param0;
    this.size = param1;
    this.capacity = param2;
    this.capacity_mask = param3;
    this.grow_at = param4;
    this.head = param5;
    this.tail = param6;
  }
  function _M0TPB5EntryGssE(param0, param1, param2, param3, param4, param5) {
    this.prev = param0;
    this.next = param1;
    this.psl = param2;
    this.hash = param3;
    this.key = param4;
    this.value = param5;
  }
  function _M0TPB9ArrayViewGsE(param0, param1, param2) {
    this.buf = param0;
    this.start = param1;
    this.end = param2;
  }
  var $_mb_13 = (self) => self.toString();
  var $_mb_14 = () => globalThis;
  var $_mb_15 = (obj, key) => obj[key];
  var $_mb_16 = (obj, key, value) => { obj[key] = value };
  var $_mb_17 = (self, args) => self(...args);
  var $_mb_18 = (self, key, args) => self[key](...args);
  var $_mb_19 = (self, args) => new self(...args);
  var $_mb_20 = () => new Object();
  var $_mb_21 = (op, on_ok, on_error) => { try { on_ok(op()); } catch (e) { on_error(e); } };
  var $_mb_22 = () => undefined;
  function $_mb_23(param0) {
    this.val = param0;
  }
  function $_mb_24(param0) {
    this._0 = param0;
  }
  $_mb_24.prototype.$tag = 0;
  function $_mb_25(param0) {
    this._0 = param0;
  }
  $_mb_25.prototype.$tag = 1;
  function $_mb_26(param0) {
    this._0 = param0;
  }
  $_mb_26.prototype.$tag = 0;
  function $_mb_27(param0) {
    this._0 = param0;
  }
  $_mb_27.prototype.$tag = 0;
  function $_mb_28(param0) {
    this._0 = param0;
  }
  $_mb_28.prototype.$tag = 1;
  var $_mb_29 = (value) => Object.is(typeof value, 'boolean');
  var $_mb_30 = (n) => Object.is(n, null);
  var $_mb_31 = (n) => Object.is(n, undefined);
  var $_mb_32 = (n) => Object.is(typeof n, "string");
  function $_mb_33(param0) {
    this.val = param0;
  }
  var $_mb_34 = { method_0: $_mb_35, method_1: $_mb_36, method_2: $_mb_37, method_3: $_mb_38, method_4: $_mb_39, method_5: $_mb_40 };
  var $_mb_41 = 0;
  var $_mb_42 = 0;
  var $_mb_43 = 0;
  var $_mb_44 = { _0: "overall-label", _1: "adapter_health" };
  var $_mb_45 = { _0: "alerts-label", _1: "active_alerts" };
  var $_mb_46 = { _0: "backlog-label", _1: "reconciliation" };
  var $_mb_47 = { _0: "revision-label", _1: "knowledge_revision" };
  var $_mb_48 = { _0: "components-kicker", _1: "dependencies" };
  var $_mb_49 = { _0: "components-title", _1: "component_health" };
  var $_mb_50 = { _0: "cluster-kicker", _1: "aggregate_state" };
  var $_mb_51 = { _0: "cluster-title", _1: "cluster_leases" };
  var $_mb_52 = { _0: "alert-kicker", _1: "typed_triggers" };
  var $_mb_53 = { _0: "alert-title", _1: "alert_codes" };
  var $_mb_54 = { _0: "skills-kicker", _1: "capabilities" };
  var $_mb_55 = { _0: "skills-title", _1: "skill_inventory" };
  var $_mb_56 = { _0: "evidence-kicker", _1: "evidence_inputs" };
  var $_mb_57 = { _0: "evidence-title", _1: "missing_evidence" };
  var $_mb_58 = { _0: "report-title", _1: "report_title" };
  var $_mb_59 = { _0: "report-description", _1: "report_description" };
  var $_mb_60 = { _0: "report-selection", _1: "report_selection" };
  var $_mb_61 = { _0: "report-health", _1: "report_health" };
  var $_mb_62 = { _0: "report-alerts", _1: "report_alerts" };
  var $_mb_63 = { _0: "report-fleet", _1: "report_fleet" };
  var $_mb_64 = { _0: "report-knowledge", _1: "report_knowledge" };
  var $_mb_65 = { _0: "report-skills", _1: "report_skills" };
  var $_mb_66 = { _0: "report-warning", _1: "report_warning" };
  var $_mb_67 = { _0: "report-review", _1: "report_review" };
  var $_mb_68 = { _0: "report-review-help", _1: "report_review_help" };
  var $_mb_69 = { _0: "report-download", _1: "report_download" };
  var $_mb_70 = { _0: "report-cancel", _1: "report_cancel" };
  var $_mb_71 = new _M0TPB5ArrayGUssEE([$_mb_44, $_mb_45, $_mb_46, $_mb_47, $_mb_48, $_mb_49, $_mb_50, $_mb_51, $_mb_52, $_mb_53, $_mb_54, $_mb_55, $_mb_56, $_mb_57, $_mb_58, $_mb_59, $_mb_60, $_mb_61, $_mb_62, $_mb_63, $_mb_64, $_mb_65, $_mb_66, $_mb_67, $_mb_68, $_mb_69, $_mb_70], 27);
  var $_mb_72 = new $_mb_0("en", false, $_mb_2, $_mb_2);
  var $_mb_73 = $_mb_14();
  var $_mb_74 = $_mb_75("document");
  var _M0FPB4seed = $_mb_7();
  var $_mb_76 = { _0: "language", _1: "语言" };
  var $_mb_77 = { _0: "coursebook", _1: "教程" };
  var $_mb_78 = { _0: "back_to_guide", _1: "返回指南" };
  var $_mb_79 = { _0: "kicker", _1: "管理员 · 只读" };
  var $_mb_80 = { _0: "title", _1: "指南诊断" };
  var $_mb_81 = { _0: "site_disabled", _1: "此入口未启用指南诊断。" };
  var $_mb_82 = { _0: "summary", _1: "用于排查文档指南的实时、受限健康与证据信息。这里不提供命令、提示词、日志、凭据或租户记录。" };
  var $_mb_83 = { _0: "refresh", _1: "刷新" };
  var $_mb_84 = { _0: "refreshing", _1: "刷新中…" };
  var $_mb_85 = { _0: "boundary", _1: "仅限已认证管理员 · 只显示汇总证据 · 每次请求均被审计" };
  var $_mb_86 = { _0: "loading", _1: "正在加载受角色保护的诊断信息…" };
  var $_mb_87 = { _0: "unavailable", _1: "诊断当前不可用。" };
  var $_mb_88 = { _0: "unavailable_detail", _1: "无法验证管理员身份、诊断适配器或控制器证据。" };
  var $_mb_89 = { _0: "adapter_health", _1: "适配器健康" };
  var $_mb_90 = { _0: "active_alerts", _1: "活动告警" };
  var $_mb_91 = { _0: "reconciliation", _1: "协调积压" };
  var $_mb_92 = { _0: "knowledge_revision", _1: "知识版本" };
  var $_mb_93 = { _0: "critical", _1: "{count} 个严重告警" };
  var $_mb_94 = { _0: "correlation", _1: "支持回执 {value}" };
  var $_mb_95 = { _0: "actions", _1: "{count} 个待处理动作" };
  var $_mb_96 = { _0: "index_build", _1: "索引构建于 {value}" };
  var $_mb_97 = { _0: "dependencies", _1: "依赖项" };
  var $_mb_98 = { _0: "component_health", _1: "组件健康" };
  var $_mb_99 = { _0: "aggregate_state", _1: "汇总状态" };
  var $_mb_100 = { _0: "cluster_leases", _1: "集群与租约" };
  var $_mb_101 = { _0: "typed_triggers", _1: "类型化触发器" };
  var $_mb_102 = { _0: "alert_codes", _1: "告警代码" };
  var $_mb_103 = { _0: "capabilities", _1: "受限能力" };
  var $_mb_104 = { _0: "skill_inventory", _1: "指南技能清单" };
  var $_mb_105 = { _0: "evidence_inputs", _1: "排障输入" };
  var $_mb_106 = { _0: "missing_evidence", _1: "缺失证据" };
  var $_mb_107 = { _0: "nodes", _1: "机器" };
  var $_mb_108 = { _0: "leases", _1: "独占租约" };
  var $_mb_109 = { _0: "total", _1: "共 {count}" };
  var $_mb_110 = { _0: "no_alerts", _1: "没有活动的类型化告警。" };
  var $_mb_111 = { _0: "no_missing", _1: "所需证据均可用。" };
  var $_mb_112 = { _0: "runbook", _1: "打开运行手册" };
  var $_mb_113 = { _0: "enabled", _1: "已启用" };
  var $_mb_114 = { _0: "disabled", _1: "已禁用" };
  var $_mb_115 = { _0: "required", _1: "所需证据" };
  var $_mb_116 = { _0: "tools", _1: "允许工具" };
  var $_mb_117 = { _0: "data", _1: "允许数据" };
  var $_mb_118 = { _0: "missing", _1: "缺失：{value}" };
  var $_mb_119 = { _0: "none", _1: "无" };
  var $_mb_120 = { _0: "truncated", _1: "仅显示前 {count}+ 条记录的汇总" };
  var $_mb_121 = { _0: "report_title", _1: "本地支持报告" };
  var $_mb_122 = { _0: "report_description", _1: "选择要包含的汇总信息，查看完整 JSON，然后下载。不会上传或发送支持请求。" };
  var $_mb_123 = { _0: "report_selection", _1: "报告内容" };
  var $_mb_124 = { _0: "report_health", _1: "组件健康与协调" };
  var $_mb_125 = { _0: "report_alerts", _1: "告警代码与数量" };
  var $_mb_126 = { _0: "report_fleet", _1: "机器与租约状态数量" };
  var $_mb_127 = { _0: "report_knowledge", _1: "知识版本与新鲜度" };
  var $_mb_128 = { _0: "report_skills", _1: "指南能力与依赖" };
  var $_mb_129 = { _0: "report_warning", _1: "报告始终包含观测时间、支持回执和缺失证据。缺失不代表零；分享前请检查运行信息。" };
  var $_mb_130 = { _0: "report_review", _1: "查看报告" };
  var $_mb_131 = { _0: "report_review_help", _1: "请阅读完整报告。下载内容与下方预览完全一致。" };
  var $_mb_132 = { _0: "report_download", _1: "下载已审阅的 JSON" };
  var $_mb_133 = { _0: "report_cancel", _1: "取消" };
  var $_mb_134 = { _0: "report_choose", _1: "请至少选择一项内容，然后重新查看报告。" };
  var $_mb_135 = { _0: "report_failed", _1: "无法准备或下载报告。请刷新诊断后重试。" };
  var $_mb_136 = { _0: "report_cancelled", _1: "报告已丢弃，未下载任何内容。" };
  var $_mb_137 = { _0: "report_requested", _1: "已请求下载。请查看浏览器下载记录；尚未验证文件保存。" };
  var $_mb_138 = [$_mb_76, $_mb_77, $_mb_78, $_mb_79, $_mb_80, $_mb_81, $_mb_82, $_mb_83, $_mb_84, $_mb_85, $_mb_86, $_mb_87, $_mb_88, $_mb_89, $_mb_90, $_mb_91, $_mb_92, $_mb_93, $_mb_94, $_mb_95, $_mb_96, $_mb_97, $_mb_98, $_mb_99, $_mb_100, $_mb_101, $_mb_102, $_mb_103, $_mb_104, $_mb_105, $_mb_106, $_mb_107, $_mb_108, $_mb_109, $_mb_110, $_mb_111, $_mb_112, $_mb_113, $_mb_114, $_mb_115, $_mb_116, $_mb_117, $_mb_118, $_mb_119, $_mb_120, $_mb_121, $_mb_122, $_mb_123, $_mb_124, $_mb_125, $_mb_126, $_mb_127, $_mb_128, $_mb_129, $_mb_130, $_mb_131, $_mb_132, $_mb_133, $_mb_134, $_mb_135, $_mb_136, $_mb_137];
  var $_mb_139 = _M0MPB3Map3MapGssE(new $_mb_4($_mb_138, 0, 62), undefined);
  var $_mb_140 = { _0: "language", _1: "Language" };
  var $_mb_141 = { _0: "coursebook", _1: "Coursebook" };
  var $_mb_142 = { _0: "back_to_guide", _1: "Back to guide" };
  var $_mb_143 = { _0: "kicker", _1: "Administrator · Read only" };
  var $_mb_144 = { _0: "title", _1: "Guide diagnostics" };
  var $_mb_145 = { _0: "site_disabled", _1: "Diagnostics are unavailable on this site." };
  var $_mb_146 = { _0: "summary", _1: "Live, bounded health and evidence for troubleshooting the documentation guide. No commands, prompts, logs, credentials, or tenant records are available here." };
  var $_mb_147 = { _0: "refresh", _1: "Refresh" };
  var $_mb_148 = { _0: "refreshing", _1: "Refreshing…" };
  var $_mb_149 = { _0: "boundary", _1: "Authenticated operator view · Aggregate evidence only · Every request is audited" };
  var $_mb_150 = { _0: "loading", _1: "Loading role-protected diagnostics…" };
  var $_mb_151 = { _0: "unavailable", _1: "Diagnostics are unavailable." };
  var $_mb_152 = { _0: "unavailable_detail", _1: "The operator identity, adapter, or controller evidence could not be verified." };
  var $_mb_153 = { _0: "adapter_health", _1: "Adapter health" };
  var $_mb_154 = { _0: "active_alerts", _1: "Active alerts" };
  var $_mb_155 = { _0: "reconciliation", _1: "Reconciliation backlog" };
  var $_mb_156 = { _0: "knowledge_revision", _1: "Knowledge revision" };
  var $_mb_157 = { _0: "critical", _1: "{count} critical" };
  var $_mb_158 = { _0: "correlation", _1: "Support receipt {value}" };
  var $_mb_159 = { _0: "actions", _1: "{count} pending actions" };
  var $_mb_160 = { _0: "index_build", _1: "Index built {value}" };
  var $_mb_161 = { _0: "dependencies", _1: "Dependencies" };
  var $_mb_162 = { _0: "component_health", _1: "Component health" };
  var $_mb_163 = { _0: "aggregate_state", _1: "Aggregate state" };
  var $_mb_164 = { _0: "cluster_leases", _1: "Cluster and leases" };
  var $_mb_165 = { _0: "typed_triggers", _1: "Typed triggers" };
  var $_mb_166 = { _0: "alert_codes", _1: "Alert codes" };
  var $_mb_167 = { _0: "capabilities", _1: "Allowlisted capabilities" };
  var $_mb_168 = { _0: "skill_inventory", _1: "Guide skill inventory" };
  var $_mb_169 = { _0: "evidence_inputs", _1: "Troubleshooting inputs" };
  var $_mb_170 = { _0: "missing_evidence", _1: "Missing evidence" };
  var $_mb_171 = { _0: "nodes", _1: "Machines" };
  var $_mb_172 = { _0: "leases", _1: "Exclusive leases" };
  var $_mb_173 = { _0: "total", _1: "{count} total" };
  var $_mb_174 = { _0: "no_alerts", _1: "No active typed alerts." };
  var $_mb_175 = { _0: "no_missing", _1: "All required evidence is available." };
  var $_mb_176 = { _0: "runbook", _1: "Open runbook" };
  var $_mb_177 = { _0: "enabled", _1: "Enabled" };
  var $_mb_178 = { _0: "disabled", _1: "Disabled" };
  var $_mb_179 = { _0: "required", _1: "Required evidence" };
  var $_mb_180 = { _0: "tools", _1: "Allowed tools" };
  var $_mb_181 = { _0: "data", _1: "Allowed data" };
  var $_mb_182 = { _0: "missing", _1: "Missing: {value}" };
  var $_mb_183 = { _0: "none", _1: "None" };
  var $_mb_184 = { _0: "truncated", _1: "Bounded at {count}+ records" };
  var $_mb_185 = { _0: "report_title", _1: "Local support report" };
  var $_mb_186 = { _0: "report_description", _1: "Choose aggregate sections, inspect the complete JSON, then download it. Nothing is uploaded and no support request is sent." };
  var $_mb_187 = { _0: "report_selection", _1: "Report sections" };
  var $_mb_188 = { _0: "report_health", _1: "Component health and reconciliation" };
  var $_mb_189 = { _0: "report_alerts", _1: "Alert codes and counts" };
  var $_mb_190 = { _0: "report_fleet", _1: "Machine and lease state counts" };
  var $_mb_191 = { _0: "report_knowledge", _1: "Knowledge revision and freshness" };
  var $_mb_192 = { _0: "report_skills", _1: "Guide capabilities and dependencies" };
  var $_mb_193 = { _0: "report_warning", _1: "Observation time, support receipt and missing evidence are always included. Missing is not zero; review operational details before sharing." };
  var $_mb_194 = { _0: "report_review", _1: "Review report" };
  var $_mb_195 = { _0: "report_review_help", _1: "Read the complete report. The downloaded content will exactly match this preview." };
  var $_mb_196 = { _0: "report_download", _1: "Download reviewed JSON" };
  var $_mb_197 = { _0: "report_cancel", _1: "Cancel" };
  var $_mb_198 = { _0: "report_choose", _1: "Select at least one section, then review again." };
  var $_mb_199 = { _0: "report_failed", _1: "The report could not be prepared or downloaded. Refresh diagnostics and try again." };
  var $_mb_200 = { _0: "report_cancelled", _1: "Report discarded. Nothing was downloaded." };
  var $_mb_201 = { _0: "report_requested", _1: "Download requested. Check your browser downloads; saving has not been verified." };
  var $_mb_202 = [$_mb_140, $_mb_141, $_mb_142, $_mb_143, $_mb_144, $_mb_145, $_mb_146, $_mb_147, $_mb_148, $_mb_149, $_mb_150, $_mb_151, $_mb_152, $_mb_153, $_mb_154, $_mb_155, $_mb_156, $_mb_157, $_mb_158, $_mb_159, $_mb_160, $_mb_161, $_mb_162, $_mb_163, $_mb_164, $_mb_165, $_mb_166, $_mb_167, $_mb_168, $_mb_169, $_mb_170, $_mb_171, $_mb_172, $_mb_173, $_mb_174, $_mb_175, $_mb_176, $_mb_177, $_mb_178, $_mb_179, $_mb_180, $_mb_181, $_mb_182, $_mb_183, $_mb_184, $_mb_185, $_mb_186, $_mb_187, $_mb_188, $_mb_189, $_mb_190, $_mb_191, $_mb_192, $_mb_193, $_mb_194, $_mb_195, $_mb_196, $_mb_197, $_mb_198, $_mb_199, $_mb_200, $_mb_201];
  var $_mb_203 = _M0MPB3Map3MapGssE(new $_mb_4($_mb_202, 0, 62), undefined);
  var $_mb_204 = $_mb_205($_mb_74, "documentElement");
  var $_mb_206 = $_mb_207($_mb_205($_mb_204, "dataset"), "coursebookDiagnostics") === "enabled";
  var $_mb_208 = 0;
  var $_mb_209 = new $_mb_5("{value}", 0, 7);
  var $_mb_210 = new $_mb_5("{count}", 0, 7);
  var $_mb_211 = "skill-card";
  var $_mb_212 = { _0: "required", _1: "required_evidence" };
  var $_mb_213 = { _0: "tools", _1: "allowed_tools" };
  var $_mb_214 = { _0: "data", _1: "allowed_data" };
  var $_mb_215 = new $_mb_5(", ", 0, 2);
  var $_mb_216 = "missing";
  var $_mb_217 = new $_mb_5(", ", 0, 2);
  var $_mb_218 = "state-summary";
  var $_mb_219 = "state-heading";
  var $_mb_220 = "chips";
  var $_mb_221 = "component";
  var $_mb_222 = "empty";
  var $_mb_223 = "alert-row";
  var $_mb_224 = "empty";
  function $_mb_225(acc, input) {
    const _p = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
    return Math.imul(_p << 17 | (_p >>> 15 | 0), 668265263) | 0;
  }
  function $_mb_226(dst, dst_offset, src, src_offset, len) {
    if (dst === src && dst_offset < src_offset) {
      let _tmp = 0;
      while (true) {
        const i = _tmp;
        if (i < len) {
          const _tmp$2 = dst_offset + i | 0;
          const _tmp$3 = src_offset + i | 0;
          if (_tmp$2 >>> 0 < dst.length) {
            dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
          } else {
            $oob();
          }
          _tmp = i + 1 | 0;
          continue;
        } else {
          return;
        }
      }
    } else {
      let _tmp = len - 1 | 0;
      let _tmp$2 = len > 0;
      while (true) {
        const i = _tmp;
        const _more = _tmp$2;
        if (_more) {
          const _tmp$3 = dst_offset + i | 0;
          const _tmp$4 = src_offset + i | 0;
          if (_tmp$3 >>> 0 < dst.length) {
            dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
          } else {
            $oob();
          }
          _tmp = i - 1 | 0;
          _tmp$2 = i > 0;
          continue;
        } else {
          return;
        }
      }
    }
  }
  function $_mb_227(dst, dst_offset, src, src_offset, len) {
    $_mb_226(dst, dst_offset, src, src_offset, len);
  }
  function $_mb_228(src, allocate_len, src_offset, dst_offset, blit_len) {
    const dst = new Array(allocate_len);
    $_mb_227(dst, dst_offset, src, src_offset, blit_len);
    return dst;
  }
  function $_mb_229(self, obj) {
    $_mb_230(obj, { self: self, method_table: $_mb_34 });
  }
  function $_mb_231(self, obj) {
    $_mb_232(obj, { self: self, method_table: $_mb_34 });
  }
  function $_mb_233(src, allocate_len, len, src_offset, dst_offset) {
    let _tmp;
    if (allocate_len >= 0) {
      let _tmp$2;
      if (len >= 0) {
        let _tmp$3;
        const _p = src.length;
        if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
          _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
        } else {
          _tmp$3 = false;
        }
        _tmp$2 = _tmp$3;
      } else {
        _tmp$2 = false;
      }
      _tmp = _tmp$2;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      return $_mb_228(src, allocate_len, src_offset, dst_offset, len);
    } else {
      const _string_builder = $_mb_234(8);
      const _p = "bounds check failed: allocate_len = ";
      _string_builder.val = `${_string_builder.val}${_p}`;
      $_mb_229(_string_builder, allocate_len);
      const _p$2 = ", src_offset = ";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      $_mb_229(_string_builder, src_offset);
      const _p$3 = ", dst_offset = ";
      _string_builder.val = `${_string_builder.val}${_p$3}`;
      $_mb_229(_string_builder, dst_offset);
      const _p$4 = ", len = ";
      _string_builder.val = `${_string_builder.val}${_p$4}`;
      $_mb_229(_string_builder, len);
      const _p$5 = ", src.length = ";
      _string_builder.val = `${_string_builder.val}${_p$5}`;
      $_mb_229(_string_builder, src.length);
      return $panic(_string_builder.val);
    }
  }
  function $_mb_234(capacity) {
    return capacity >= 0 ? new $_mb_6("") : $panic("capacity must be non-negative");
  }
  function $_mb_38(self, ch) {
    self.val = `${self.val}${String.fromCodePoint(ch)}`;
  }
  function $_mb_35(self, str) {
    self.val = `${self.val}${str}`;
  }
  function $_mb_235(leading, trailing) {
    return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
  }
  function $_mb_236(acc) {
    let acc$2 = acc;
    acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
    acc$2 = Math.imul(acc$2, -2048144777) | 0;
    acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
    acc$2 = Math.imul(acc$2, -1028477379) | 0;
    acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
    return acc$2;
  }
  function $_mb_237(acc) {
    return $_mb_236(acc);
  }
  function $_mb_39(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: $_mb_34 });
  }
  function $_mb_40(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: $_mb_34 });
  }
  function $_mb_238(self, start, end) {
    const len = self.length;
    let lo;
    if (start <= 0) {
      lo = 0;
    } else {
      if (start >= len) {
        lo = len;
      } else {
        let _tmp;
        const _p = self.charCodeAt(start);
        if (_p >= 56320 && _p <= 57343) {
          const _p$2 = self.charCodeAt(start - 1 | 0);
          _tmp = _p$2 >= 55296 && _p$2 <= 56319;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          lo = start + 1 | 0;
        } else {
          lo = start;
        }
      }
    }
    let hi;
    if (end === undefined) {
      hi = len;
    } else {
      const _Some = end;
      const _e = _Some;
      if (_e <= 0) {
        hi = 0;
      } else {
        if (_e >= len) {
          hi = len;
        } else {
          let _tmp;
          const _p = self.charCodeAt(_e);
          if (_p >= 56320 && _p <= 57343) {
            const _p$2 = self.charCodeAt(_e - 1 | 0);
            _tmp = _p$2 >= 55296 && _p$2 <= 56319;
          } else {
            _tmp = false;
          }
          if (_tmp) {
            hi = _e - 1 | 0;
          } else {
            hi = _e;
          }
        }
      }
    }
    return lo >= hi ? new $_mb_5(self, lo, lo) : new $_mb_5(self, lo, hi);
  }
  function $_mb_36(self, value, start, len) {
    $_mb_37(self, $_mb_238(value, start, start + len | 0));
  }
  function $_mb_230(self, logger) {
    logger.method_table.method_0(logger.self, $_mb_239(self));
  }
  function $_mb_232(self, logger) {
    logger.method_table.method_0(logger.self, self);
  }
  function _M0MPB4Iter4nextGcE(self) {
    const _func = self.f;
    const result = _func();
    const _bind = self.size_hint;
    if (result === -1) {
      self.size_hint = $_mb_42;
    } else {
      if (_bind === undefined) {
      } else {
        const _Some = _bind;
        const _n = _Some;
        self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_41;
      }
    }
    return result;
  }
  function $_mb_240(self, radix) {
    return $_mb_8(self, radix);
  }
  function _M0MPB4Iter4IterGcE(f, size_hint) {
    let size_hint$2;
    if (size_hint === undefined) {
      size_hint$2 = undefined;
    } else {
      const _Some = size_hint;
      const _n = _Some;
      size_hint$2 = _n > 0 ? _n : $_mb_43;
    }
    return new _M0TPB4IterGcE(f, size_hint$2);
  }
  function $_mb_241(length, value) {
    if (length <= 0) {
      return [];
    } else {
      const array = $make_array_len_and_init(length, value(0));
      let _tmp = 1;
      while (true) {
        const i = _tmp;
        if (i < length) {
          if (i >>> 0 < array.length) {
            array[i] = value(i);
          } else {
            $oob();
          }
          _tmp = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return array;
    }
  }
  function $_mb_242(self) {
    return self.str.substring(self.start, self.end);
  }
  function $_mb_243(self) {
    const start = self.start;
    const end = self.end;
    const index = new _M0TPB8MutLocalGiE(start);
    return _M0MPB4Iter4IterGcE(() => {
      if (index.val < end) {
        const c1 = self.str.charCodeAt(index.val);
        if (c1 >= 55296 && c1 <= 56319 && (index.val + 1 | 0) < self.end) {
          const c2 = self.str.charCodeAt(index.val + 1 | 0);
          if (c2 >= 56320 && c2 <= 57343) {
            index.val = index.val + 2 | 0;
            return $_mb_235(c1, c2);
          }
        }
        index.val = index.val + 1 | 0;
        return c1;
      } else {
        return -1;
      }
    }, undefined);
  }
  function $_mb_244(self, iter) {
    while (true) {
      const _bind = _M0MPB4Iter4nextGcE(iter);
      if (_bind === -1) {
        return;
      } else {
        const _Some = _bind;
        const _ch = _Some;
        $_mb_38(self, _ch);
        continue;
      }
    }
  }
  function $_mb_37(self, str) {
    self.val = `${self.val}${$_mb_242(str)}`;
  }
  function $_mb_245(pattern) {
    const m = pattern.end - pattern.start | 0;
    const table = $make_array_len_and_init(m, 0);
    let k = 0;
    let _tmp = 1;
    while (true) {
      const i = _tmp;
      if (i < m) {
        const c = pattern.str.charCodeAt(pattern.start + i | 0);
        while (true) {
          if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
            const _tmp$2 = k - 1 | 0;
            k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
            continue;
          } else {
            break;
          }
        }
        if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
          k = k + 1 | 0;
        }
        if (i >>> 0 < table.length) {
          table[i] = k;
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return table;
  }
  function $_mb_246(target, pattern, start) {
    const n = target.end - target.start | 0;
    const m = pattern.end - pattern.start | 0;
    const table = $_mb_245(pattern);
    let k = 0;
    let _tmp = start;
    while (true) {
      const i = _tmp;
      if (i < n) {
        const c = target.str.charCodeAt(target.start + i | 0);
        while (true) {
          if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
            const _tmp$2 = k - 1 | 0;
            k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
            continue;
          } else {
            break;
          }
        }
        if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
          k = k + 1 | 0;
        }
        if (k === m) {
          return (i - m | 0) + 1 | 0;
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return undefined;
  }
  function $_mb_247(data, start, candidate_end, first, last_offset, last) {
    let _tmp = start;
    while (true) {
      const pos = _tmp;
      if (pos < candidate_end) {
        if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
          return pos;
        }
        _tmp = pos + 1 | 0;
        continue;
      } else {
        return -1;
      }
    }
  }
  function $_mb_248(data, start, candidate_end, first, last_offset, last) {
    return $_mb_247(data, start, candidate_end, first, last_offset, last);
  }
  function $_mb_249(left, left_start, right, right_start, length) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < length) {
        if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
          return false;
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return true;
  }
  function $_mb_250(target, pattern) {
    const target_len = target.end - target.start | 0;
    const pattern_len = pattern.end - pattern.start | 0;
    const target_start = target.start;
    const pattern_start = pattern.start;
    const last_offset = pattern_len - 1 | 0;
    const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
    const first = pattern.str.charCodeAt(pattern.start);
    const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
    const middle_len = last_offset - 1 | 0;
    let _tmp = target_start;
    let _tmp$2 = 0;
    while (true) {
      const pos = _tmp;
      const failures = _tmp$2;
      if (pos < candidate_end) {
        const found = $_mb_248(target.str, pos, candidate_end, first, last_offset, last);
        if (found < 0) {
          return undefined;
        }
        if ($_mb_249(target.str, found + 1 | 0, pattern.str, pattern_start + 1 | 0, middle_len)) {
          return found - target_start | 0;
        }
        const failures$2 = failures + 1 | 0;
        const scanned = found - target_start | 0;
        if (failures$2 > 64 || failures$2 > (4 + (scanned / 8 | 0) | 0)) {
          return $_mb_246(target, pattern, scanned + 1 | 0);
        }
        _tmp = found + 1 | 0;
        _tmp$2 = failures$2;
        continue;
      } else {
        return undefined;
      }
    }
  }
  function $_mb_251(target, pattern) {
    if ((pattern.end - pattern.start | 0) <= 250) {
      const target_start = target.start;
      const pattern_start = pattern.start;
      const found = $_mb_9(target.str, target_start, target_start + (target.end - target.start | 0) | 0, $_mb_10(pattern.str, pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
      return found < 0 ? undefined : found - target_start | 0;
    } else {
      return $_mb_250(target, pattern);
    }
  }
  function $_mb_252(data, start, end, code) {
    let _tmp = start;
    while (true) {
      const pos = _tmp;
      if (pos < end) {
        if (data.charCodeAt(pos) === code) {
          return pos;
        }
        _tmp = pos + 1 | 0;
        continue;
      } else {
        return -1;
      }
    }
  }
  function $_mb_253(data, start, end, code) {
    return (end - start | 0) <= 8 ? $_mb_252(data, start, end, code) : $_mb_9(data, start, end, $_mb_11(code));
  }
  function $_mb_254(target, start, end, code) {
    const target_start = target.start;
    const found = $_mb_253(target.str, target_start + start | 0, target_start + end | 0, code);
    return found < 0 ? -1 : found - target_start | 0;
  }
  function $_mb_255(self, code) {
    const found = $_mb_254(self, 0, self.end - self.start | 0, code);
    return found < 0 ? undefined : found;
  }
  function $_mb_256(self, str) {
    const pattern_len = str.end - str.start | 0;
    switch (pattern_len) {
      case 0: {
        return $_mb_208;
      }
      case 1: {
        return $_mb_255(self, str.str.charCodeAt(str.start));
      }
      default: {
        return pattern_len > (self.end - self.start | 0) ? undefined : $_mb_251(self, str);
      }
    }
  }
  function $_mb_257(self, str) {
    return $_mb_256(new $_mb_5(self, 0, self.length), str);
  }
  function $_mb_258(current, len, required) {
    if (required < len) {
      $panic("Array capacity overflow");
    }
    const start = current === 0 ? 8 : current;
    let _tmp = start;
    while (true) {
      const space = _tmp;
      if (space < required) {
        const next = Math.imul(space, 2) | 0;
        if (next <= space) {
          return required;
        }
        _tmp = next;
        continue;
      } else {
        return space;
      }
    }
  }
  function $_mb_259(self) {
    return self.buf.length;
  }
  function $_mb_260(self, new_capacity) {
    const old_buf = self.buf;
    self.buf = [];
    const len = self.len;
    const copy_len = len < new_capacity ? len : new_capacity;
    const new_buf = $_mb_233(old_buf, new_capacity, copy_len, 0, 0);
    self.buf = new_buf;
  }
  function $_mb_261(self, required) {
    const old_cap = $_mb_259(self);
    const new_cap = $_mb_258(old_cap, self.len, required);
    $_mb_260(self, new_cap);
  }
  function $_mb_262(self, value) {
    if (self.len === self.buf.length) {
      $_mb_261(self, self.len + 1 | 0);
    }
    const length = self.len;
    self.buf[length] = value;
    self.len = length + 1 | 0;
  }
  function $_mb_263(self, old, new$$) {
    const _bind = $_mb_257(self, old);
    if (_bind === undefined) {
      return self;
    } else {
      const _Some = _bind;
      const _end = _Some;
      const _self = $_mb_234(8);
      $_mb_244(_self, $_mb_243(new $_mb_5(self, 0, _end)));
      $_mb_244(_self, $_mb_243(new$$));
      $_mb_244(_self, $_mb_243(new $_mb_5(self, _end + (old.end - old.start | 0) | 0, self.length)));
      const _p = _self;
      return _p.val;
    }
  }
  function $_mb_264(self) {
    return new $_mb_5(self, 0, self.length);
  }
  function $_mb_265(parts, separator) {
    if ((parts.end - parts.start | 0) === 0) {
      return "";
    } else {
      if ((parts.end - parts.start | 0) === 1) {
        const _one = parts.buf[parts.start];
        return $_mb_242($_mb_264(_one));
      } else {
        const _first = parts.buf[parts.start];
        const _x_buf = parts.buf;
        const _x_start = 1 + parts.start | 0;
        const _x_end = parts.end;
        const separator$2 = $_mb_242(separator);
        let result = $_mb_242($_mb_264(_first));
        const _bind = _x_end - _x_start | 0;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind) {
            const part = _x_buf[_x_start + _ | 0];
            result = `${result}${separator$2}`;
            result = `${result}${$_mb_242($_mb_264(part))}`;
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        return result;
      }
    }
  }
  function $_mb_239(self) {
    return $_mb_240(self, 10);
  }
  function $_mb_266(len) {
    return new _M0TPB5ArrayGsE(new Array(len), len);
  }
  function $_mb_267(len) {
    return new $_mb_12(new Array(len), len);
  }
  function $_mb_268(self, separator) {
    return $_mb_265(self, separator);
  }
  function $_mb_269(self, default$$) {
    if (self === undefined) {
      return default$$;
    } else {
      const _Some = self;
      const _t = _Some;
      return _t;
    }
  }
  function $_mb_270(capacity) {
    return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
  }
  function $_mb_271(self) {
    if (self >= 0) {
      if (self <= 1) {
        return 1;
      }
      if (self > 1073741824) {
        return 1073741824;
      }
      return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
    } else {
      return $panic();
    }
  }
  function _M0FPB8new__mapGssE(capacity) {
    const capacity$2 = $_mb_271(capacity);
    const _bind = capacity$2 - 1 | 0;
    const _bind$2 = $_mb_270(capacity$2);
    const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
    const _bind$4 = undefined;
    return new _M0TPB3MapGssE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
  }
  function $_mb_272(length) {
    if (length <= $_mb_270(1073741824)) {
      let capacity = $_mb_271(length);
      if (length > $_mb_270(capacity)) {
        capacity = Math.imul(capacity, 2) | 0;
      }
      return capacity;
    } else {
      return $panic("Map capacity overflow");
    }
  }
  function $_mb_273(self, idx, entry) {
    const _bind = self.tail;
    if (_bind === -1) {
      self.head = entry;
    } else {
      const _tmp = self.entries;
      const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
      let _tmp$2;
      if (_p === undefined) {
        _tmp$2 = $panic();
      } else {
        const _p$2 = _p;
        _tmp$2 = _p$2;
      }
      _tmp$2.next = entry;
    }
    self.tail = idx;
    self.entries[idx] = entry;
    self.size = self.size + 1 | 0;
  }
  function $_mb_274(self, entry, new_idx) {
    const _bind = entry.next;
    if (_bind === undefined) {
      self.tail = new_idx;
    } else {
      const _Some = _bind;
      const _next = _Some;
      _next.prev = new_idx;
    }
    self.entries[new_idx] = entry;
  }
  function $_mb_275(self, idx, entry) {
    let _tmp = entry.psl + 1 | 0;
    let _tmp$2 = idx + 1 & self.capacity_mask;
    let _tmp$3 = entry;
    while (true) {
      const psl = _tmp;
      const idx$2 = _tmp$2;
      const entry$2 = _tmp$3;
      const _bind = self.entries[idx$2];
      if (_bind === undefined) {
        entry$2.psl = psl;
        $_mb_274(self, entry$2, idx$2);
        return;
      } else {
        const _Some = _bind;
        const _curr_entry = _Some;
        if (psl > _curr_entry.psl) {
          entry$2.psl = psl;
          $_mb_274(self, entry$2, idx$2);
          _tmp = _curr_entry.psl + 1 | 0;
          _tmp$2 = idx$2 + 1 & self.capacity_mask;
          _tmp$3 = _curr_entry;
          continue;
        } else {
          _tmp = psl + 1 | 0;
          _tmp$2 = idx$2 + 1 & self.capacity_mask;
          continue;
        }
      }
    }
  }
  function $_mb_276(self, outer) {
    const hash = outer.hash;
    let _tmp = 0;
    let _tmp$2 = hash & self.capacity_mask;
    while (true) {
      const psl = _tmp;
      const idx = _tmp$2;
      const _bind = self.entries[idx];
      if (_bind === undefined) {
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_273(self, idx, outer);
        return undefined;
      } else {
        const _Some = _bind;
        const _curr = _Some;
        if (psl > _curr.psl) {
          $_mb_275(self, idx, _curr);
          outer.psl = psl;
          outer.prev = self.tail;
          $_mb_273(self, idx, outer);
          return undefined;
        } else {
          _tmp = psl + 1 | 0;
          _tmp$2 = idx + 1 & self.capacity_mask;
          continue;
        }
      }
    }
  }
  function _M0MPB3Map4growGssE(self) {
    const old_head = self.head;
    const new_capacity = self.capacity << 1;
    self.entries = $make_array_len_and_init(new_capacity, undefined);
    self.capacity = new_capacity;
    self.capacity_mask = new_capacity - 1 | 0;
    self.grow_at = $_mb_270(self.capacity);
    self.size = 0;
    self.head = undefined;
    self.tail = -1;
    let _tmp = old_head;
    while (true) {
      const x = _tmp;
      if (x === undefined) {
        return;
      } else {
        const _Some = x;
        const _e = _Some;
        const next_in_chain = _e.next;
        _e.next = undefined;
        $_mb_276(self, _e);
        _tmp = next_in_chain;
        continue;
      }
    }
  }
  function $_mb_277(self, key, value, hash) {
    let _tmp = 0;
    let _tmp$2 = hash & self.capacity_mask;
    while (true) {
      const psl = _tmp;
      const idx = _tmp$2;
      const _bind = self.entries[idx];
      if (_bind === undefined) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
        $_mb_273(self, idx, entry);
        return undefined;
      } else {
        const _Some = _bind;
        const _curr_entry = _Some;
        if (_curr_entry.hash === hash && _curr_entry.key === key) {
          _curr_entry.value = value;
          return undefined;
        }
        if (psl > _curr_entry.psl) {
          if (self.size >= self.grow_at) {
            _M0MPB3Map4growGssE(self);
            _tmp = 0;
            _tmp$2 = hash & self.capacity_mask;
            continue;
          }
          $_mb_275(self, idx, _curr_entry);
          const _bind$2 = self.tail;
          const _bind$3 = undefined;
          const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
          $_mb_273(self, idx, entry);
          return undefined;
        }
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
  function _M0MPB3Map3setGssE(self, key, value) {
    $_mb_277(self, key, value, $_mb_278(key));
  }
  function _M0MPB3Map3MapGssE(arr, capacity) {
    const length = arr.end - arr.start | 0;
    let capacity$2;
    if (capacity === undefined) {
      capacity$2 = length === 0 ? 8 : $_mb_272(length);
    } else {
      const _Some = capacity;
      const _capacity = _Some;
      capacity$2 = _capacity >= 0 ? $_mb_272(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
    }
    const m = _M0FPB8new__mapGssE(capacity$2);
    const _bind = arr.end - arr.start | 0;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const e = arr.buf[arr.start + _ | 0];
        _M0MPB3Map3setGssE(m, e._0, e._1);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return m;
  }
  function _M0MPB3Map3getGssE(self, key) {
    const hash = $_mb_278(key);
    let _tmp = 0;
    let _tmp$2 = hash & self.capacity_mask;
    while (true) {
      const i = _tmp;
      const idx = _tmp$2;
      const _bind = self.entries[idx];
      if (_bind === undefined) {
        return undefined;
      } else {
        const _Some = _bind;
        const _entry = _Some;
        if (_entry.hash === hash && _entry.key === key) {
          return _entry.value;
        }
        if (i > _entry.psl) {
          return undefined;
        }
        _tmp = i + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
  function $_mb_278(self) {
    let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
    const _bind = self.length;
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < _bind) {
        acc = (acc >>> 0) + (4 >>> 0) | 0;
        const v = self.charCodeAt(i);
        acc = $_mb_225(acc, v);
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return $_mb_237(acc);
  }
  function $_mb_279(self, separator) {
    return $_mb_268(new _M0TPB9ArrayViewGsE(self.buf, 0, self.len), separator);
  }
  function $_mb_280(self) {
    return self;
  }
  function $_mb_281(self, key) {
    return $_mb_15(self, key);
  }
  function $_mb_282(self, key) {
    return $_mb_15(self, key);
  }
  function $_mb_283(self, key) {
    return $_mb_15(self, key);
  }
  function $_mb_284(self, key) {
    return $_mb_15(self, key);
  }
  function $_mb_285(self, index) {
    return $_mb_15(self, index);
  }
  function $_mb_286(self, key, value) {
    $_mb_16(self, key, value);
  }
  function $_mb_287(self, key, value) {
    $_mb_16(self, key, value);
  }
  function $_mb_288(self, args) {
    return $_mb_17(self, args);
  }
  function $_mb_289(self, key, args) {
    return $_mb_18(self, key, args);
  }
  function $_mb_290(self, key, args) {
    return $_mb_18(self, key, args);
  }
  function $_mb_291(self, args) {
    return $_mb_19(self, args);
  }
  function $_mb_292(op, map_ok) {
    const res = new $_mb_23(new $_mb_25($_mb_22()));
    $_mb_21(op, (v) => {
      res.val = new $_mb_25(v);
    }, (e) => {
      res.val = new $_mb_24(new $_mb_26(e));
    });
    const _bind = res.val;
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _v = _Ok._0;
      return new $_mb_28(map_ok(_v));
    } else {
      const _Err = _bind;
      const _e = _Err._0;
      return new $_mb_27(_e);
    }
  }
  function $_mb_293(op, map_ok$46$opt) {
    let map_ok;
    if (map_ok$46$opt === undefined) {
      map_ok = $_mb_280;
    } else {
      const _Some = map_ok$46$opt;
      map_ok = _Some;
    }
    return $_mb_292(op, map_ok);
  }
  function $_mb_294(self, key, value) {
    $_mb_16(self, key, value);
  }
  function $_mb_295(self, key, value) {
    $_mb_16(self, key, value);
  }
  function $_mb_296(self, key, value) {
    $_mb_16(self, key, value);
  }
  function $_mb_205(target, key) {
    return $_mb_284(target, key);
  }
  function $_mb_207(target, key) {
    return $_mb_282(target, key);
  }
  function $_mb_297(target, key) {
    return $_mb_283(target, key);
  }
  function $_mb_298(v) {
    return !$_mb_30(v) && !$_mb_31(v);
  }
  function $_mb_299(target, name, args) {
    return $_mb_289(target, name, args);
  }
  function $_mb_300(target, name, args) {
    $_mb_299(target, name, args);
  }
  function $_mb_75(name) {
    return $_mb_205($_mb_73, name);
  }
  function $_mb_301(selector, parent) {
    return $_mb_299(parent, "querySelector", [selector]);
  }
  function $_mb_302(selector, parent$46$opt) {
    let parent;
    if (parent$46$opt.$tag === 1) {
      const _Some = parent$46$opt;
      parent = _Some._0;
    } else {
      parent = $_mb_75("document");
    }
    return $_mb_301(selector, parent);
  }
  function $_mb_303(selector, parent) {
    const elements = $_mb_299(parent, "querySelectorAll", [selector]);
    const _p = $_mb_281(elements, "length");
    if (_p <= 0) {
      return new $_mb_12([], 0);
    } else {
      const _p$2 = $_mb_267(_p);
      let _tmp = 0;
      while (true) {
        const _p$3 = _tmp;
        if (_p$3 < _p) {
          const _p$4 = $_mb_285(elements, _p$3);
          _p$2.buf[_p$3] = _p$4;
          _tmp = _p$3 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return _p$2;
    }
  }
  function $_mb_304(selector, parent$46$opt) {
    let parent;
    if (parent$46$opt.$tag === 1) {
      const _Some = parent$46$opt;
      parent = _Some._0;
    } else {
      parent = $_mb_75("document");
    }
    return $_mb_303(selector, parent);
  }
  function $_mb_305(target, key, content) {
    $_mb_300(target, "setAttribute", [key, content]);
  }
  function $_mb_306(target, event, listener, passive) {
    const options = $_mb_20();
    $_mb_295(options, "passive", passive);
    $_mb_300(target, "addEventListener", [event, listener, options]);
  }
  function $_mb_307(ms, callback) {
    return $_mb_299($_mb_73, "setTimeout", [callback, ms]);
  }
  function $_mb_308(key) {
    const _string_builder = $_mb_234(8);
    const _p = "[data-";
    _string_builder.val = `${_string_builder.val}${_p}`;
    $_mb_231(_string_builder, key);
    const _p$2 = "]";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    return $_mb_302(_string_builder.val, $_mb_2);
  }
  function $_mb_309(key, text) {
    $_mb_286($_mb_308(key), "textContent", text);
  }
  function $_mb_310(key, hidden) {
    $_mb_287($_mb_308(key), "hidden", hidden);
  }
  function $_mb_311(key, disabled) {
    $_mb_287($_mb_308(key), "disabled", disabled);
  }
  function $_mb_312(key) {
    const n = $_mb_308(key);
    while (true) {
      if ($_mb_298($_mb_205(n, "firstChild"))) {
        $_mb_300($_mb_205(n, "firstChild"), "remove", []);
        continue;
      } else {
        break;
      }
    }
    return n;
  }
  function $_mb_313(v, key) {
    const s = $_mb_205(v, key);
    return $_mb_298(s) ? $_mb_13(s) : "";
  }
  function $_mb_314(v, key) {
    const xs = $_mb_205(v, key);
    if ($_mb_290($_mb_75("Array"), "isArray", [xs])) {
      const _p = $_mb_281(xs, "length");
      if (_p <= 0) {
        return new $_mb_12([], 0);
      } else {
        const _p$2 = $_mb_267(_p);
        let _tmp = 0;
        while (true) {
          const _p$3 = _tmp;
          if (_p$3 < _p) {
            const _p$4 = $_mb_285(xs, _p$3);
            _p$2.buf[_p$3] = _p$4;
            _tmp = _p$3 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        return _p$2;
      }
    } else {
      return new $_mb_12([], 0);
    }
  }
  function $_mb_315(key) {
    if ($_mb_72.locale === "zh-CN") {
      const _bind = _M0MPB3Map3getGssE($_mb_139, key);
      if (_bind === undefined) {
      } else {
        const _Some = _bind;
        const _value = _Some;
        return _value;
      }
    }
    return $_mb_269(_M0MPB3Map3getGssE($_mb_203, key), key);
  }
  function $_mb_316(key, value) {
    return $_mb_263($_mb_263($_mb_315(key), $_mb_209, new $_mb_5(value, 0, value.length)), $_mb_210, new $_mb_5(value, 0, value.length));
  }
  function $_mb_317(tag, class_name, content, attrs) {
    const node = $_mb_299($_mb_74, "createElement", [tag]);
    const _p = "";
    if (!(class_name === _p)) {
      $_mb_286(node, "className", class_name);
    }
    const _p$2 = "";
    if (!(content === _p$2)) {
      $_mb_286(node, "textContent", content);
    }
    const _bind = attrs.len;
    const _bind$2 = attrs.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const _foreach_element = _bind$2[_];
        const _key = _foreach_element._0;
        const _value = _foreach_element._1;
        $_mb_305(node, _key, _value);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return node;
  }
  function $_mb_318(tag, class_name$46$opt, content$46$opt, attrs$46$opt) {
    let class_name;
    if (class_name$46$opt === undefined) {
      class_name = "";
    } else {
      const _Some = class_name$46$opt;
      class_name = _Some;
    }
    let content;
    if (content$46$opt === undefined) {
      content = "";
    } else {
      const _Some = content$46$opt;
      content = _Some;
    }
    let attrs;
    if (attrs$46$opt === undefined) {
      attrs = new _M0TPB5ArrayGUssEE([], 0);
    } else {
      const _Some = attrs$46$opt;
      attrs = _Some;
    }
    return $_mb_317(tag, class_name, content, attrs);
  }
  function $_mb_319(parent, children) {
    $_mb_300(parent, "append", children);
  }
  function $_mb_320(value) {
    const zh = $_mb_72.locale === "zh-CN";
    switch (value) {
      case "healthy": {
        return zh ? "健康" : "Healthy";
      }
      case "degraded": {
        return zh ? "降级" : "Degraded";
      }
      case "unavailable": {
        return zh ? "不可用" : "Unavailable";
      }
      case "stale": {
        return zh ? "已过期" : "Stale";
      }
      case "disabled": {
        return zh ? "未启用" : "Disabled";
      }
      default: {
        return value;
      }
    }
  }
  function $_mb_321(item) {
    const page_id = $_mb_313(item, "runbook_page_id");
    const advanced = page_id === "source-ledger" ? "&view=advanced" : "";
    const encoded = $_mb_288($_mb_75("encodeURIComponent"), [page_id]);
    const _tmp = $_mb_315("runbook");
    const _string_builder = $_mb_234(8);
    const _p = "./?page=";
    _string_builder.val = `${_string_builder.val}${_p}`;
    $_mb_231(_string_builder, encoded);
    $_mb_231(_string_builder, advanced);
    return $_mb_317("a", "", _tmp, new _M0TPB5ArrayGUssEE([{ _0: "href", _1: _string_builder.val }], 1));
  }
  function $_mb_322() {
    $_mb_286($_mb_204, "lang", $_mb_72.locale);
    $_mb_286($_mb_74, "title", `能源谷“创未来”生态街区 · ${$_mb_315("title")}`);
    $_mb_309("language-label", $_mb_315("language"));
    $_mb_309("coursebook-link", $_mb_315($_mb_206 ? "coursebook" : "back_to_guide"));
    $_mb_309("title", $_mb_315("title"));
    if (!$_mb_206) {
      return $_mb_309("diagnostics-unavailable", $_mb_315("site_disabled"));
    }
    let _bind_buf = ["kicker", "summary", "boundary", "loading"];
    let _bind_len = 4;
    const _bind = _bind_len;
    const _bind$2 = _bind_buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const key = _bind$2[_];
        $_mb_309(key, $_mb_315(key));
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_309("refresh-label", $_mb_315($_mb_72.pending ? "refreshing" : "refresh"));
    $_mb_309("error-title", $_mb_315("unavailable"));
    $_mb_309("error-message", $_mb_315("unavailable_detail"));
    const _bind$3 = $_mb_71.len;
    const _bind$4 = $_mb_71.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const _foreach_element = _bind$4[_];
        const _name = _foreach_element._0;
        const _key = _foreach_element._1;
        $_mb_309(_name, $_mb_315(_key));
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  }
  function $_mb_323() {
    $_mb_72.report = $_mb_2;
    $_mb_309("report-content", "");
    $_mb_310("report-preview", true);
    $_mb_311("report-download", true);
    $_mb_309("report-status", "");
  }
  function $_mb_324() {
    $_mb_323();
    if (!$_mb_72.pending) {
      const _bind = $_mb_72.payload;
      if (_bind.$tag === 1) {
        const _Some = _bind;
        const _payload = _Some._0;
        const _p = $_mb_304("[data-report-section]", $_mb_2);
        const _p$2 = new $_mb_12([], 0);
        const _p$3 = _p.len;
        const _p$4 = _p.buf;
        let _p$5;
        let _tmp = 0;
        while (true) {
          const _p$6 = _tmp;
          if (_p$6 < _p$3) {
            const _p$7 = _p$4[_p$6];
            if ($_mb_297(_p$7, "checked")) {
              $_mb_262(_p$2, _p$7);
            }
            _tmp = _p$6 + 1 | 0;
            continue;
          } else {
            _p$5 = _p$2;
            break;
          }
        }
        const _p$6 = $_mb_266(_p$5.len);
        const _p$7 = _p$5.len;
        const _p$8 = _p$5.buf;
        let _tmp$2 = 0;
        while (true) {
          const _p$9 = _tmp$2;
          if (_p$9 < _p$7) {
            const _p$10 = _p$8[_p$9];
            const _p$11 = $_mb_207($_mb_205(_p$10, "dataset"), "reportSection");
            _p$6.buf[_p$9] = _p$11;
            _tmp$2 = _p$9 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const selected = _p$6;
        if (selected.len === 0) {
          return $_mb_309("report-status", $_mb_315("report_choose"));
        }
        let report;
        let _try_err;
        _L: {
          _L$2: {
            const _bind$2 = $_mb_293(() => {
              const _tmp$3 = $_mb_75("LunaNexaDiagnosticReport");
              const _p$9 = $_mb_241(selected.len, (i) => {
                if (i < 0 || i >= selected.len) {
                  $panic();
                }
                return selected.buf[i];
              });
              return $_mb_299(_tmp$3, "build", [_payload, _p$9]);
            }, undefined);
            if (_bind$2.$tag === 1) {
              const _ok = _bind$2;
              report = _ok._0;
            } else {
              const _err = _bind$2;
              _try_err = _err._0;
              break _L$2;
            }
            break _L;
          }
          return $_mb_309("report-status", $_mb_315("report_failed"));
        }
        $_mb_72.report = new $_mb_3(report);
        $_mb_309("report-content", $_mb_313(report, "content"));
        $_mb_310("report-preview", false);
        $_mb_311("report-download", false);
        $_mb_300($_mb_308("report-content"), "focus", []);
        return;
      } else {
        return;
      }
    } else {
      return;
    }
  }
  function $_mb_325() {
    $_mb_300($_mb_308("report-review"), "focus", []);
  }
  function $_mb_326(_env) {
    const revoke = _env._1;
    const anchor = _env._0;
    const _bind = anchor.val;
    if (_bind.$tag === 1) {
      const _Some = _bind;
      const _link = _Some._0;
      $_mb_300(_link, "remove", []);
    }
    const _bind$2 = revoke.val;
    if (_bind$2.$tag === 1) {
      const _Some = _bind$2;
      const _url = _Some._0;
      $_mb_307(1000, () => {
        $_mb_300($_mb_75("URL"), "revokeObjectURL", [_url]);
      });
    }
    $_mb_325();
  }
  function $_mb_327() {
    if (!$_mb_72.pending) {
      const _bind = $_mb_72.payload;
      if (_bind.$tag === 1) {
        const _bind$2 = $_mb_72.report;
        if (_bind$2.$tag === 1) {
          const _Some = _bind$2;
          const _report = _Some._0;
          const anchor = new $_mb_33($_mb_2);
          const revoke = new $_mb_33($_mb_2);
          const _env = { _0: anchor, _1: revoke };
          let _try_err;
          _L: {
            _L$2: {
              const _bind$3 = $_mb_293(() => {
                const options = $_mb_20();
                $_mb_294(options, "type", "application/json;charset=utf-8");
                const chunks = [$_mb_313(_report, "content")];
                const blob = $_mb_291($_mb_75("Blob"), [chunks, options]);
                const url = $_mb_299($_mb_75("URL"), "createObjectURL", [blob]);
                revoke.val = new $_mb_3(url);
                const link = $_mb_317("a", "", "", new _M0TPB5ArrayGUssEE([{ _0: "href", _1: $_mb_13(url) }, { _0: "download", _1: $_mb_313(_report, "filename") }], 2));
                anchor.val = new $_mb_3(link);
                $_mb_287(link, "hidden", true);
                $_mb_319($_mb_205($_mb_74, "body"), [link]);
                return $_mb_299(link, "click", []);
              }, undefined);
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                _ok._0;
              } else {
                const _err = _bind$3;
                _try_err = _err._0;
                break _L$2;
              }
              break _L;
            }
            $_mb_323();
            const _bind$3 = $_mb_309("report-status", $_mb_315("report_failed"));
            $_mb_326(_env);
            return _bind$3;
          }
          $_mb_323();
          $_mb_309("report-status", $_mb_315("report_requested"));
          $_mb_326(_env);
          return;
        } else {
          return;
        }
      } else {
        return;
      }
    } else {
      return;
    }
  }
  function $_mb_328(parent, title, summary) {
    const section = $_mb_318("section", $_mb_218, undefined, undefined);
    const heading = $_mb_318("div", $_mb_219, undefined, undefined);
    const key = $_mb_297(summary, "truncated") ? "truncated" : "total";
    $_mb_319(heading, [$_mb_318("strong", undefined, title, undefined), $_mb_318("span", undefined, $_mb_316(key, $_mb_313(summary, "total")), undefined)]);
    const chips = $_mb_318("div", $_mb_220, undefined, undefined);
    const states = $_mb_314(summary, "by_state");
    const _bind = states.len;
    const _bind$2 = states.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const row = _bind$2[_];
        $_mb_319(chips, [$_mb_318("span", undefined, `${$_mb_313(row, "code")} ${$_mb_313(row, "count")}`, undefined)]);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (states.len === 0) {
      $_mb_319(chips, [$_mb_318("span", undefined, $_mb_315("none"), undefined)]);
    }
    $_mb_319(section, [heading, chips]);
    $_mb_319(parent, [section]);
  }
  function $_mb_329(skill) {
    const card = $_mb_318("article", $_mb_211, undefined, undefined);
    const header = $_mb_318("header", undefined, undefined, undefined);
    const identity = $_mb_318("div", undefined, undefined, undefined);
    $_mb_319(identity, [$_mb_318("strong", undefined, $_mb_313(skill, "name"), undefined), $_mb_318("small", undefined, `${$_mb_313(skill, "id")} · ${$_mb_313(skill, "version")}`, undefined)]);
    const active = $_mb_315($_mb_297(skill, "enabled") ? "enabled" : "disabled");
    $_mb_319(header, [identity, $_mb_317("span", "", active, new _M0TPB5ArrayGUssEE([{ _0: "data-health", _1: $_mb_313(skill, "health") }], 1))]);
    const details = $_mb_318("dl", undefined, undefined, undefined);
    let _bind_buf = [$_mb_212, $_mb_213, $_mb_214];
    let _bind_len = 3;
    const _bind = _bind_len;
    const _bind$2 = _bind_buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const _foreach_element = _bind$2[_];
        const _label = _foreach_element._0;
        const _key = _foreach_element._1;
        const _p = $_mb_314(skill, _key);
        const _p$2 = $_mb_266(_p.len);
        const _p$3 = _p.len;
        const _p$4 = _p.buf;
        let _tmp$2 = 0;
        while (true) {
          const _p$5 = _tmp$2;
          if (_p$5 < _p$3) {
            const _p$6 = _p$4[_p$5];
            const _p$7 = $_mb_13(_p$6);
            _p$2.buf[_p$5] = _p$7;
            _tmp$2 = _p$5 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const values = $_mb_279(_p$2, $_mb_215);
        $_mb_319(details, [$_mb_318("dt", undefined, $_mb_315(_label), undefined), $_mb_318("dd", undefined, values === "" ? $_mb_315("none") : values, undefined)]);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_319(card, [header, details]);
    const missing = $_mb_314(skill, "missing_evidence");
    if (!(missing.len === 0)) {
      const _p = $_mb_266(missing.len);
      const _p$2 = missing.len;
      const _p$3 = missing.buf;
      let _tmp$2 = 0;
      while (true) {
        const _p$4 = _tmp$2;
        if (_p$4 < _p$2) {
          const _p$5 = _p$3[_p$4];
          const _p$6 = $_mb_13(_p$5);
          _p.buf[_p$4] = _p$6;
          _tmp$2 = _p$4 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_319(card, [$_mb_318("p", $_mb_216, $_mb_316("missing", $_mb_279(_p, $_mb_217)), undefined)]);
    }
    $_mb_319(card, [$_mb_321(skill)]);
    return card;
  }
  function $_mb_330(payload) {
    const v = $_mb_205(payload, "diagnostics");
    $_mb_310("dashboard", false);
    $_mb_310("error", true);
    $_mb_310("loading", true);
    const health = $_mb_313($_mb_205(v, "adapter"), "health");
    $_mb_309("adapter-health", $_mb_320(health));
    $_mb_286($_mb_205($_mb_308("adapter-health"), "dataset"), "health", health);
    $_mb_309("correlation", $_mb_316("correlation", $_mb_313(payload, "correlation_receipt")));
    const active = $_mb_205(v, "active_alerts");
    $_mb_309("alert-count", $_mb_313(active, "total"));
    $_mb_309("critical-count", $_mb_316("critical", $_mb_313(active, "critical")));
    const pending = $_mb_313($_mb_205(v, "reconciliation"), "pending_actions");
    $_mb_309("backlog-count", pending);
    $_mb_309("backlog-detail", $_mb_316("actions", pending));
    const knowledge = $_mb_205(v, "knowledge");
    $_mb_309("revision", $_mb_313(knowledge, "revision"));
    const index = $_mb_313(knowledge, "last_successful_index_build");
    $_mb_309("index-build", $_mb_316("index_build", index === "" ? "—" : index));
    const components = $_mb_312("components");
    const _bind = $_mb_314(v, "components");
    const _bind$2 = _bind.len;
    const _bind$3 = _bind.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const item = _bind$3[_];
        const card = $_mb_318("article", $_mb_221, undefined, undefined);
        const value = $_mb_313(item, "health");
        $_mb_319(card, [$_mb_318("strong", undefined, $_mb_313(item, "code"), undefined), $_mb_317("span", "", $_mb_320(value), new _M0TPB5ArrayGUssEE([{ _0: "data-health", _1: value }], 1)), $_mb_321(item)]);
        $_mb_319(components, [card]);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const cluster = $_mb_312("cluster");
    $_mb_328(cluster, $_mb_315("nodes"), $_mb_205(v, "nodes"));
    $_mb_328(cluster, $_mb_315("leases"), $_mb_205(v, "exclusive_leases"));
    const alerts = $_mb_312("alert-codes");
    const codes = $_mb_314(active, "by_code");
    if (codes.len === 0) {
      $_mb_319(alerts, [$_mb_318("p", $_mb_222, $_mb_315("no_alerts"), undefined)]);
    }
    const _bind$4 = codes.len;
    const _bind$5 = codes.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const alert = _bind$5[_];
        const row = $_mb_318("div", $_mb_223, undefined, undefined);
        $_mb_319(row, [$_mb_318("strong", undefined, $_mb_313(alert, "code"), undefined), $_mb_318("span", undefined, $_mb_313(alert, "count"), undefined), $_mb_321(alert)]);
        $_mb_319(alerts, [row]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const skills = $_mb_312("skills");
    const _bind$6 = $_mb_314(v, "skills");
    const _bind$7 = _bind$6.len;
    const _bind$8 = _bind$6.buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$7) {
        const skill = _bind$8[_];
        $_mb_319(skills, [$_mb_329(skill)]);
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const missing = $_mb_312("missing-evidence");
    const items = $_mb_314(v, "missing_evidence");
    if (items.len === 0) {
      $_mb_319(missing, [$_mb_318("p", $_mb_224, $_mb_315("no_missing"), undefined)]);
      return;
    } else {
      const list = $_mb_318("ul", undefined, undefined, undefined);
      const _bind$9 = items.len;
      const _bind$10 = items.buf;
      let _tmp$4 = 0;
      while (true) {
        const _ = _tmp$4;
        if (_ < _bind$9) {
          const item = _bind$10[_];
          $_mb_319(list, [$_mb_318("li", undefined, $_mb_13(item), undefined)]);
          _tmp$4 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_319(missing, [list]);
      return;
    }
  }
  function $_mb_331() {
    $_mb_310("dashboard", true);
    $_mb_310("loading", true);
    $_mb_310("error", false);
  }
  function $_mb_332() {
    $_mb_72.pending = false;
    $_mb_311("refresh", false);
    $_mb_322();
  }
  function $_mb_333(payload) {
    const ok = $_mb_205(payload, "ok");
    if ($_mb_29(ok) && $_mb_297(payload, "ok")) {
      $_mb_330(payload);
      $_mb_72.payload = new $_mb_3(payload);
      $_mb_311("report-review", false);
      return;
    } else {
      $_mb_331();
      return;
    }
  }
  function $_mb_334(response) {
    if ($_mb_297(response, "ok")) {
      return $_mb_299($_mb_299(response, "json", []), "then", [$_mb_333]);
    } else {
      $_mb_331();
      const _p = undefined;
      return _p;
    }
  }
  function $_mb_335() {
    if ($_mb_72.pending) {
      const _p = undefined;
      return _p;
    }
    $_mb_72.payload = $_mb_2;
    $_mb_323();
    $_mb_311("report-review", true);
    $_mb_72.pending = true;
    $_mb_322();
    $_mb_311("refresh", true);
    $_mb_310("error", true);
    const headers = $_mb_20();
    $_mb_294(headers, "Accept", "application/json");
    const options = $_mb_20();
    $_mb_296(options, "headers", headers);
    $_mb_294(options, "cache", "no-store");
    let request;
    let _try_err;
    _L: {
      _L$2: {
        const _bind = $_mb_293(() => {
          const _p = "./api/coursebook/admin/diagnostics?category=overview";
          return $_mb_299($_mb_73, "fetch", [_p, options]);
        }, undefined);
        if (_bind.$tag === 1) {
          const _ok = _bind;
          request = _ok._0;
        } else {
          const _err = _bind;
          _try_err = _err._0;
          break _L$2;
        }
        break _L;
      }
      $_mb_331();
      $_mb_332();
      const _p = undefined;
      return _p;
    }
    const result = $_mb_299(request, "then", [$_mb_334]);
    const _p = (_discard_) => {
      $_mb_331();
    };
    const recover = $_mb_299(result, "catch", [_p]);
    return $_mb_299(recover, "finally", [$_mb_332]);
  }
  function $_mb_336() {
    let locale;
    let _try_err;
    _L: {
      _L$2: {
        const _bind = $_mb_293(() => {
          const _tmp = $_mb_75("localStorage");
          const _p = "lunanexa.locale";
          return $_mb_299(_tmp, "getItem", [_p]);
        }, undefined);
        if (_bind.$tag === 1) {
          const _ok = _bind;
          locale = _ok._0;
        } else {
          const _err = _bind;
          _try_err = _err._0;
          break _L$2;
        }
        break _L;
      }
      const _p = "zh-CN";
      locale = _p;
    }
    $_mb_72.locale = $_mb_32(locale) && $_mb_13(locale) === "en" ? "en" : "zh-CN";
    $_mb_286($_mb_308("locale"), "value", $_mb_72.locale);
    $_mb_306($_mb_308("locale"), "change", (event) => {
      $_mb_72.locale = $_mb_313($_mb_205(event, "target"), "value") === "zh-CN" ? "zh-CN" : "en";
      let _try_err$2;
      _L$2: {
        _L$3: {
          const _bind = $_mb_293(() => {
            const _tmp = $_mb_75("localStorage");
            const _p = "lunanexa.locale";
            const _p$2 = $_mb_72.locale;
            return $_mb_299(_tmp, "setItem", [_p, _p$2]);
          }, undefined);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            const _err = _bind;
            _try_err$2 = _err._0;
            break _L$3;
          }
          break _L$2;
        }
      }
      $_mb_322();
      if ($_mb_206) {
        $_mb_335();
        return;
      } else {
        return;
      }
    }, false);
    $_mb_322();
    if (!$_mb_206) {
      return undefined;
    }
    $_mb_310("diagnostics-unavailable", true);
    let _bind_buf = ["kicker", "summary", "refresh", "boundary", "loading"];
    let _bind_len = 5;
    const _bind = _bind_len;
    const _bind$2 = _bind_buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const key = _bind$2[_];
        $_mb_310(key, false);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _tmp$2 = $_mb_308("refresh");
    const _p = "click";
    $_mb_300(_tmp$2, "addEventListener", [_p, $_mb_335]);
    $_mb_306($_mb_308("report-review"), "click", (_discard_) => {
      $_mb_324();
    }, false);
    $_mb_306($_mb_308("report-download"), "click", (_discard_) => {
      $_mb_327();
    }, false);
    $_mb_306($_mb_308("report-cancel"), "click", (_discard_) => {
      $_mb_323();
      $_mb_309("report-status", $_mb_315("report_cancelled"));
      $_mb_325();
    }, false);
    const _bind$3 = $_mb_304("[data-report-section]", $_mb_2);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$4) {
        const input = _bind$5[_];
        $_mb_306(input, "change", (_discard_) => {
          $_mb_323();
        }, false);
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_335();
  }
  (() => {
    $_mb_306($_mb_75("window"), "DOMContentLoaded", (_discard_) => {
      $_mb_336();
    }, false);
  })();
})();
