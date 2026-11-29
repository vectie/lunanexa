///|
#derive(Debug, Eq)
pub(all) suberror ContractPreviewError {
  InvalidDraft(String)
  MoonLeafPreviewFailed(String)
}

///|
pub extend ContractPreviewError with Debug::{to_repr}

///|
pub extend ContractPreviewError with Eq::{not_equal, equal}

///|
/// The retained youth-policy DOCX omits `w:pgMar`. WPS applies the Chinese
/// document default in that case: 1 inch vertically and 1.25 inches
/// horizontally. Keep that inherited layout explicit in MoonLeaf so browser
/// wrapping and the generated document use the same 8305-twip content box.
fn youthpolicy_pagination_profile() -> @docx.PaginationProfile {
  {
    ..@docx.PaginationProfile::default(),
    default_margin_right_twips: 1800,
    default_margin_left_twips: 1800,
  }
}

///|
fn empty_block(
  kind : String,
  runs : Array[@contractdoc.ContractPreviewRun],
) -> @contractdoc.ContractPreviewBlock {
  {
    kind,
    level: 0,
    ordered: false,
    runs,
    rows: [],
    alignment: None,
    spacing_before_twips: None,
    spacing_after_twips: None,
    line_twips: None,
    line_rule: None,
    left_indent_twips: None,
    right_indent_twips: None,
    first_line_twips: None,
    hanging_twips: None,
    grid_widths_twips: [],
  }
}

///|
fn preview_run(run : @docx.RunMetadata) -> @contractdoc.ContractPreviewRun {
  {
    text: run.text,
    bold: run.bold,
    italic: run.italic,
    underline: run.underline,
    font_size_half_points: run.font_size_half_points,
    color: run.color,
    font_ascii: run.font_ascii,
    font_east_asia: run.font_east_asia,
    font_complex_script: run.font_complex_script,
  }
}

///|
fn preview_paragraph(
  paragraph : @docx.ParagraphInfo,
) -> @contractdoc.ContractPreviewParagraph {
  {
    runs: paragraph.runs.map(preview_run),
    alignment: paragraph.metadata.alignment,
    spacing_before_twips: paragraph.metadata.spacing_before_twips,
    spacing_after_twips: paragraph.metadata.spacing_after_twips,
    line_twips: paragraph.metadata.line_twips,
    line_rule: paragraph.metadata.line_rule,
    left_indent_twips: paragraph.metadata.left_indent_twips,
    right_indent_twips: paragraph.metadata.right_indent_twips,
    first_line_twips: paragraph.metadata.first_line_twips,
    hanging_twips: paragraph.metadata.hanging_twips,
  }
}

///|
fn preview_row(row : @docx.TableRowInfo) -> @contractdoc.ContractPreviewRow {
  {
    cells: row.cells.map(cell => {
      text: cell.text,
      paragraphs: cell.paragraphs.map(preview_paragraph),
      grid_span: cell.grid_span,
      vertical_merge: cell.vertical_merge,
      width_twips: cell.width_twips,
      margin_top_twips: cell.margin_top_twips,
      margin_right_twips: cell.margin_right_twips,
      margin_bottom_twips: cell.margin_bottom_twips,
      margin_left_twips: cell.margin_left_twips,
      vertical_alignment: cell.vertical_alignment,
    }),
    height_twips: row.height_twips,
    height_rule: row.height_rule,
  }
}

///|
fn preview_flow_block(
  block : @docx.DocxFlowBlock,
) -> @contractdoc.ContractPreviewBlock? {
  match block {
    FlowParagraph(paragraph) => {
      let runs = paragraph.runs.map(preview_run)
      Some({
        ..empty_block("paragraph", runs),
        level: paragraph.outline_level.unwrap_or(0),
        alignment: paragraph.metadata.alignment,
        spacing_before_twips: paragraph.metadata.spacing_before_twips,
        spacing_after_twips: paragraph.metadata.spacing_after_twips,
        line_twips: paragraph.metadata.line_twips,
        line_rule: paragraph.metadata.line_rule,
        left_indent_twips: paragraph.metadata.left_indent_twips,
        right_indent_twips: paragraph.metadata.right_indent_twips,
        first_line_twips: paragraph.metadata.first_line_twips,
        hanging_twips: paragraph.metadata.hanging_twips,
      })
    }
    FlowTable(table) =>
      Some({
        ..empty_block("table", []),
        rows: table.rows.map(preview_row),
        grid_widths_twips: table.grid_widths_twips,
      })
    FlowPageBreak | FlowSection(_) => None
  }
}

///| Apply MoonLeaf's physical page boundaries from a materialized copy to the

///| marker-preserving scene used by the browser demo. Paragraphs remain in

///|
/// source order; split tables retain the corresponding source row slice.
fn marker_preserving_pages(
  source : @docx.DocxPreviewDocument,
  layout : @docx.PagedDocxDocument,
) -> Array[Array[@contractdoc.ContractPreviewBlock]] {
  let source_index = Ref(0)
  let source_table_row = Ref(0)
  fn skip_non_content(
    blocks : Array[@docx.DocxFlowBlock],
    source_index : Ref[Int32],
  ) -> Unit {
    while source_index.val < blocks.length() {
      match blocks[source_index.val] {
        FlowPageBreak | FlowSection(_) =>
          source_index.val = source_index.val + 1
        _ => break
      }
    }
  }
  layout.pages.map(page => {
    let output : Array[@contractdoc.ContractPreviewBlock] = []
    for layout_block in page.blocks {
      skip_non_content(source.blocks, source_index)
      match layout_block {
        FlowParagraph(_) =>
          if source_index.val < source.blocks.length() {
            match source.blocks[source_index.val] {
              FlowParagraph(paragraph) => {
                match preview_flow_block(FlowParagraph(paragraph)) {
                  Some(block) => output.push(block)
                  None => ()
                }
                source_index.val = source_index.val + 1
              }
              _ => ()
            }
          }
        FlowTable(fragment) =>
          if source_index.val < source.blocks.length() {
            match source.blocks[source_index.val] {
              FlowTable(table) => {
                let rows : Array[@docx.TableRowInfo] = []
                let row_end = (source_table_row.val + fragment.rows.length()).min(
                  table.rows.length(),
                )
                for row_index = source_table_row.val
                    row_index < row_end
                    row_index = row_index + 1 {
                  rows.push(table.rows[row_index])
                }
                match preview_flow_block(FlowTable({ ..table, rows, })) {
                  Some(block) => output.push(block)
                  None => ()
                }
                source_table_row.val = row_end
                if source_table_row.val >= table.rows.length() {
                  source_index.val = source_index.val + 1
                  source_table_row.val = 0
                }
              }
              _ => ()
            }
          }
        FlowPageBreak | FlowSection(_) => ()
      }
    }
    output
  })
}

///|
/// Resolve each physical page to its source form from the authoritative form
/// heading in the MoonLeaf scene. A form continues onto following pages until
/// the next declared heading; no browser copy or page-number table is used.
fn page_forms_from_source_headings(
  pages : Array[Array[@contractdoc.ContractPreviewBlock]],
  forms : Array[@contractdoc.ContractFormDefinition],
) -> Array[@contractdoc.ContractFormKind] raise ContractPreviewError {
  guard forms.get(0) is Some(first) else {
    raise InvalidDraft("contract manifest has no forms")
  }
  let mut current = first.form
  let page_forms : Array[@contractdoc.ContractFormKind] = []
  for page in pages {
    let text = page.fold(init="", fn(acc, block) {
      let runs = block.runs.map(run => run.text).join("")
      let cells = block.rows.fold(init="", fn(row_text, row) {
        row_text + row.cells.map(cell => cell.text).join("")
      })
      acc + runs + cells
    })
    for index, definition in forms {
      if index > 0 && text.contains(definition.title_zh_cn) {
        current = definition.form
      }
    }
    page_forms.push(current)
  }
  for definition in forms {
    if !page_forms.contains(definition.form) {
      raise InvalidDraft("MoonLeaf scene is missing a declared contract form")
    }
  }
  page_forms
}

///|
fn selected_form_pages(
  pages : Array[Array[@contractdoc.ContractPreviewBlock]],
  page_forms : Array[@contractdoc.ContractFormKind],
  form : @contractdoc.ContractFormKind,
) -> Array[Array[@contractdoc.ContractPreviewBlock]] raise ContractPreviewError {
  if pages.length() != page_forms.length() {
    raise InvalidDraft("MoonLeaf page ownership is incomplete")
  }
  let selected : Array[Array[@contractdoc.ContractPreviewBlock]] = []
  for index, page in pages {
    if page_forms.get(index) == Some(form) {
      selected.push(page)
    }
  }
  if selected.length() == 0 {
    raise InvalidDraft("selected contract form has no MoonLeaf pages")
  }
  selected
}

///|
fn flattened_pages(
  pages : Array[Array[@contractdoc.ContractPreviewBlock]],
) -> Array[@contractdoc.ContractPreviewBlock] {
  let blocks : Array[@contractdoc.ContractPreviewBlock] = []
  for page in pages {
    for block in page {
      blocks.push(block)
    }
  }
  blocks
}

///|
/// Apply a role-scoped, non-persistent draft to a packet for preview only.
fn preview_packet(
  manifest : @contractdoc.ContractTemplateManifest,
  packet : @contractdoc.ContractPacket,
  actor : @contractdoc.ContractFieldOwner,
  changes : Array[@contractdoc.ContractFieldValue],
) -> @contractdoc.ContractPacket raise ContractPreviewError {
  if changes.length() == 0 {
    return packet
  }
  if packet.state
    is (GenerationRequested
    | Generated
    | GenerationFailed
    | Effective
    | Closed
    | Superseded) {
    // The UI sends its role-scoped current values when opening a preview, even
    // for a frozen packet. These are a read, not a request to edit legal bytes.
    guard packet.template_id == manifest.template_id &&
      packet.template_version == manifest.template_version &&
      packet.template_sha256 == manifest.sha256 &&
      changes.length() <= 256 else {
      raise InvalidDraft("frozen preview template or field count mismatch")
    }
    let seen : Map[String, Unit] = Map([])
    for change in changes {
      guard manifest.field(change.field_id) is Some(definition) &&
        packet.active_forms.contains(definition.form) &&
        definition.owner == actor &&
        definition.owner.can_edit(actor) &&
        definition.collection_policy != CompleteOffline &&
        !seen.contains(change.field_id) &&
        packet.value(change.field_id).unwrap_or("") == change.value else {
        raise InvalidDraft(
          "a frozen preview cannot change fields or their authority",
        )
      }
      seen[change.field_id] = ()
    }
    return packet
  }
  packet.update_information(
    manifest,
    packet.revision,
    changes,
    actor,
    if actor == ManagerOperator {
      "preview-operator"
    } else {
      "preview-customer"
    },
    "moonleaf-preview",
    packet.updated_unix_ms + 1L,
  ) catch {
    error => raise InvalidDraft("\{Repr(error)}")
  }
}

///| Build a live preview exclusively through MoonLeaf: exact declared markers

///| are replaced in a verified copy, then the copy is reopened through

///|
/// MoonLeaf's rich ordered DOCX preview model for Rabbita rendering.
pub fn render(
  template : FixedArray[Byte],
  manifest : @contractdoc.ContractTemplateManifest,
  packet : @contractdoc.ContractPacket,
  actor : @contractdoc.ContractFieldOwner,
  form : @contractdoc.ContractFormKind,
  changes : Array[@contractdoc.ContractFieldValue],
) -> @contractdoc.ContractPreviewDocument raise ContractPreviewError {
  if !packet.active_forms.contains(form) || template.length() == 0 {
    raise InvalidDraft("preview form or template is unavailable")
  }
  let draft = preview_packet(manifest, packet, actor, changes)
  let markers = @worker.exact_docx_markers(template) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let replacements = markers.map(marker => @worker.TextReplacement::{
    placeholder: marker,
    value: draft.marker_value(marker) catch {
      error => raise MoonLeafPreviewFailed("\{Repr(error)}")
    },
  })
  let customized = @worker.customize_exact_docx_template(template, replacements) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let session = @moonleaf.open_session(
    manifest.fillable_filename,
    customized.bytes,
  ) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let archive = @opc.open(customized.bytes) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let rich = @docx.preview_document(archive) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let paged = @docx.paginate_document(
    archive,
    profile=youthpolicy_pagination_profile(),
  ) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let all_pages = marker_preserving_pages(rich, paged)
  let page_forms = page_forms_from_source_headings(all_pages, manifest.forms)
  let pages = selected_form_pages(all_pages, page_forms, form)
  let blocks = flattened_pages(pages)
  {
    engine: "moonleaf",
    packet_id: packet.packet_id,
    packet_revision: draft.revision,
    form,
    blocks,
    pages,
    diagnostic_codes: session.diagnostics().map(item => item.code),
    page_width_twips: Some(paged.page_width_twips),
    page_height_twips: Some(paged.page_height_twips),
    margin_top_twips: Some(paged.margin_top_twips),
    margin_right_twips: Some(paged.margin_right_twips),
    margin_bottom_twips: Some(paged.margin_bottom_twips),
    margin_left_twips: Some(paged.margin_left_twips),
  }
}

///|
/// Build a marker-preserving MoonLeaf scene for the read-only browser demo.
/// It contains no customer or operator values and is never used for release.
pub fn template(
  source : FixedArray[Byte],
  manifest : @contractdoc.ContractTemplateManifest,
) -> @contractdoc.ContractPreviewTemplate raise ContractPreviewError {
  let markers = @worker.exact_docx_markers(source) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let marker_defaults = markers.map(marker => @contractdoc.ContractPreviewMarker::{
    marker,
    value: if marker.has_suffix(".mark}}") {
      "□"
    } else {
      ""
    },
  })
  let archive = @opc.open(source) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let rich = @docx.preview_document(archive) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let layout_copy = @worker.customize_exact_docx_template(
    source,
    marker_defaults.map(item => { placeholder: item.marker, value: item.value, }),
  ) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let layout_archive = @opc.open(layout_copy.bytes) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let paged = @docx.paginate_document(
    layout_archive,
    profile=youthpolicy_pagination_profile(),
  ) catch {
    error => raise MoonLeafPreviewFailed("\{Repr(error)}")
  }
  let blocks : Array[@contractdoc.ContractPreviewBlock] = []
  for block in rich.blocks {
    match block {
      FlowParagraph(paragraph) =>
        blocks.push({
          ..empty_block("paragraph", paragraph.runs.map(preview_run)),
          level: paragraph.outline_level.unwrap_or(0),
          alignment: paragraph.metadata.alignment,
          spacing_before_twips: paragraph.metadata.spacing_before_twips,
          spacing_after_twips: paragraph.metadata.spacing_after_twips,
          line_twips: paragraph.metadata.line_twips,
          line_rule: paragraph.metadata.line_rule,
          left_indent_twips: paragraph.metadata.left_indent_twips,
          right_indent_twips: paragraph.metadata.right_indent_twips,
          first_line_twips: paragraph.metadata.first_line_twips,
          hanging_twips: paragraph.metadata.hanging_twips,
        })
      FlowTable(table) =>
        blocks.push({
          ..empty_block("table", []),
          rows: table.rows.map(preview_row),
          grid_widths_twips: table.grid_widths_twips,
        })
      FlowPageBreak => blocks.push(empty_block("page-break", []))
      FlowSection(_) => ()
    }
  }
  let pages = marker_preserving_pages(rich, paged)
  let page_forms = page_forms_from_source_headings(pages, manifest.forms)
  {
    template_id: manifest.template_id,
    template_version: manifest.template_version,
    template_sha256: manifest.fillable_sha256,
    scene: {
      engine: "moonleaf",
      packet_id: "demo-template",
      packet_revision: 0L,
      form: MasterLease,
      blocks,
      pages,
      diagnostic_codes: rich.warnings.map(warning => warning.code),
      page_width_twips: Some(paged.page_width_twips),
      page_height_twips: Some(paged.page_height_twips),
      margin_top_twips: Some(paged.margin_top_twips),
      margin_right_twips: Some(paged.margin_right_twips),
      margin_bottom_twips: Some(paged.margin_bottom_twips),
      margin_left_twips: Some(paged.margin_left_twips),
    },
    page_forms,
    marker_defaults,
  }
}
