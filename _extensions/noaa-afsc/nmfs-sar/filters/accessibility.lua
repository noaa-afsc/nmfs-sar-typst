-- Accessibility and asset-path enhancements for nmfs-sar (Typst & HTML):
-- 1. Math alt text via Span wrappers:
--      [$N_t = N_0 \exp(r t)$]{alt="Population size N at time t ..."}
--    In Typst, emits `#math.equation(block: ..., alt: "...", [ ... ])` for
--    PDF/UA-1 compliance. In HTML, strips the non-standard `alt` attribute from
--    `<span>` so MathJax v4 handles speech and Braille cleanly.
-- 2. Language metadata on Spans and Divs in Typst:
--      [Pakicetus inachus]{lang="la"} -> #text(lang: "la")[Pakicetus inachus]
--      ::: {lang="es"} ... :::        ->  #[#set text(lang: "es") ... ]
--    Pandoc's Typst writer drops `lang` attributes on spans/divs; propagating
--    them preserves screen-reader pronunciation and hyphenation in Tagged PDFs.
-- 3. HTML `gt` table header `id` and `headers` sanitization:
--    `gt` writes raw row-group and column labels into `<th id="...">` and
--    `<td headers="...">` (introducing whitespace, double-escaped entities, and
--    cross-table duplicate IDs that violate HTML5 and WCAG 2.0 A 1.3.1
--    `td-headers-attr`). Rewriting each `gt_table`'s cell IDs to valid,
--    table-scoped slugs preserves semantic header links with zero R-side changes.
-- 4. Portable SAR asset paths and ISO publication-date formatting in Meta.

local months = {
  "January", "February", "March", "April", "May", "June",
  "July", "August", "September", "October", "November", "December",
}

local function format_iso_date(raw)
  local s = raw:gsub("^%s+", ""):gsub("%s+$", "")
  local y, m, d = s:match("^(%d%d%d%d)%-(%d%d?)%-(%d%d?)$")
  if y and m and d then
    local mi = tonumber(m)
    local di = tonumber(d)
    if mi and di and mi >= 1 and mi <= 12 and di >= 1 and di <= 31 then
      return string.format("%s %d, %s", months[mi], di, y)
    end
  end
  return s
end

local function resolve_asset_abs(rel_from_filter)
  local ok, resolved = pcall(quarto.utils.resolve_path, rel_from_filter)
  if not ok or not resolved or resolved == "" then
    return nil
  end
  local abs_path = resolved
  if pandoc.path.is_relative(abs_path) then
    abs_path = pandoc.path.join({ pandoc.system.get_working_directory(), abs_path })
  end
  return pandoc.path.normalize(abs_path)
end

local function resolve_typst_asset(rel_from_filter)
  local abs_path = resolve_asset_abs(rel_from_filter)
  if not abs_path then
    return nil
  end
  local proj_dir = quarto and quarto.project and quarto.project.directory or nil
  if proj_dir and proj_dir ~= "" then
    proj_dir = pandoc.path.normalize(proj_dir)
    local rel = pandoc.path.make_relative(abs_path, proj_dir, false)
    if not rel:match("^%.%.") then
      return "/" .. rel:gsub("^/+", "")
    end
  end
  local input_file = PANDOC_STATE.input_files and PANDOC_STATE.input_files[1] or nil
  if input_file then
    local doc_dir = pandoc.path.directory(input_file)
    if pandoc.path.is_relative(doc_dir) then
      doc_dir = pandoc.path.join({ pandoc.system.get_working_directory(), doc_dir })
    end
    doc_dir = pandoc.path.normalize(doc_dir)
    return pandoc.path.make_relative(abs_path, doc_dir, false)
  end
  return abs_path
end

local function resolve_html_asset(rel_from_filter)
  if quarto and quarto.project and quarto.project.offset and quarto.project.offset ~= "" then
    local offset = quarto.project.offset:gsub("/+$", "")
    local rel_ext = "_extensions/noaa-afsc/nmfs-sar/assets/fisheries-logo-h.png"
    if offset == "." or offset == "" then
      return rel_ext
    end
    return offset .. "/" .. rel_ext
  end
  local abs_path = resolve_asset_abs(rel_from_filter)
  if not abs_path then
    return nil
  end
  local input_file = PANDOC_STATE.input_files and PANDOC_STATE.input_files[1] or nil
  if input_file then
    local doc_dir = pandoc.path.directory(input_file)
    if pandoc.path.is_relative(doc_dir) then
      doc_dir = pandoc.path.join({ pandoc.system.get_working_directory(), doc_dir })
    end
    doc_dir = pandoc.path.normalize(doc_dir)
    return pandoc.path.make_relative(abs_path, doc_dir, false)
  end
  return abs_path
end

local function escape_typst_string(s)
  s = s:gsub("\\", "\\\\")
  s = s:gsub("“", '"'):gsub("”", '"')
  s = s:gsub("‘", "'"):gsub("’", "'")
  s = s:gsub('"', '\\"')
  s = s:gsub("\r?\n", " ")
  return s
end

local function format_typst_lang_args(lang_tag)
  local lang, region = lang_tag:match("^([A-Za-z]+)%-([A-Za-z][A-Za-z])$")
  if lang and region then
    return string.format(
      'lang: "%s", region: "%s"',
      escape_typst_string(lang:lower()),
      escape_typst_string(region:upper())
    )
  end
  return string.format('lang: "%s"', escape_typst_string(lang_tag))
end

local function extract_single_math(inlines)
  local math_el = nil
  for _, el in ipairs(inlines) do
    if el.t == "Math" then
      if math_el ~= nil then
        return nil
      end
      math_el = el
    elseif el.t ~= "Space" and el.t ~= "SoftBreak" then
      return nil
    end
  end
  return math_el
end

local gt_table_count = 0

local function decode_basic_entities(s)
  local prev
  repeat
    prev = s
    s = s:gsub("&amp;", "&")
      :gsub("&lt;", "<")
      :gsub("&gt;", ">")
      :gsub("&quot;", '"')
      :gsub("&#39;", "'")
      :gsub("&apos;", "'")
  until s == prev
  return s
end

local function normalize_key(s)
  s = decode_basic_entities(s)
  s = s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  return s
end

local function slugify_id(s, prefix, used_ids)
  local base = normalize_key(s):lower():gsub("[^a-z0-9]+", "-"):gsub("^%-+", ""):gsub("%-+$", "")
  if base == "" then
    base = "hdr"
  end
  local candidate = prefix .. base
  if not used_ids[candidate] then
    used_ids[candidate] = true
    return candidate
  end
  local idx = 2
  while used_ids[candidate .. "-" .. idx] do
    idx = idx + 1
  end
  local unique = candidate .. "-" .. idx
  used_ids[unique] = true
  return unique
end

local function resolve_headers(raw_headers, id_map, sorted_keys)
  local norm = normalize_key(raw_headers)
  if norm == "" then
    return nil
  end
  local out = {}
  local seen = {}
  local pos = 1
  local len = #norm
  while pos <= len do
    while pos <= len and norm:sub(pos, pos) == " " do
      pos = pos + 1
    end
    if pos > len then
      break
    end
    local matched = false
    for _, key in ipairs(sorted_keys) do
      local klen = #key
      if klen > 0 and pos + klen - 1 <= len and norm:sub(pos, pos + klen - 1) == key then
        local next_pos = pos + klen
        if next_pos > len or norm:sub(next_pos, next_pos) == " " then
          local target = id_map[key]
          if target and not seen[target] then
            seen[target] = true
            table.insert(out, target)
          end
          pos = next_pos
          matched = true
          break
        end
      end
    end
    if not matched then
      local next_space = norm:find(" ", pos, true)
      if next_space then
        pos = next_space + 1
      else
        break
      end
    end
  end
  if #out == 0 then
    return nil
  end
  return table.concat(out, " ")
end

local function map_rows_cells(rows, fn)
  for r_idx = 1, #rows do
    local row = rows[r_idx]
    local cells = row.cells
    for c_idx = 1, #cells do
      cells[c_idx] = fn(cells[c_idx])
    end
    row.cells = cells
    rows[r_idx] = row
  end
  return rows
end

function Meta(meta)
  if meta["publication-date"] ~= nil and meta["publication-date-formatted"] == nil then
    local raw = pandoc.utils.stringify(meta["publication-date"])
    if raw ~= "" then
      meta["publication-date-formatted"] = pandoc.MetaString(format_iso_date(raw))
    end
  end

  if quarto.doc.is_format("typst") and meta["sar-corner-logo"] == nil then
    local logo_path = resolve_typst_asset("../assets/noaa-fisheries-corner-tall.png")
    if logo_path then
      meta["sar-corner-logo"] = pandoc.MetaInlines({ pandoc.RawInline("typst", logo_path) })
    end
  end

  if quarto.doc.is_format("html") and meta["sar-html-logo"] == nil then
    local logo_path = resolve_html_asset("../assets/fisheries-logo-h.png")
    if logo_path then
      meta["sar-html-logo"] = pandoc.MetaInlines({ pandoc.RawInline("html", logo_path) })
    end
  end

  return meta
end

function Table(tbl)
  if not quarto.doc.is_format("html") then
    return nil
  end
  if not tbl.attr.classes:includes("gt_table") then
    return nil
  end

  gt_table_count = gt_table_count + 1
  local prefix = string.format("gt-t%d-", gt_table_count)
  local used_ids = {}
  local id_map = {}

  local function rewrite_cell_id(cell)
    local attr = cell.attr
    local orig_id = attr.identifier
    if orig_id and orig_id ~= "" then
      local new_id = slugify_id(orig_id, prefix, used_ids)
      attr.identifier = new_id
      cell.attr = attr
      local norm_key = normalize_key(orig_id)
      if norm_key ~= "" and not id_map[norm_key] then
        id_map[norm_key] = new_id
      end
      if not id_map[orig_id] then
        id_map[orig_id] = new_id
      end
    end
    return cell
  end

  local head = tbl.head
  head.rows = map_rows_cells(head.rows, rewrite_cell_id)
  local bodies = tbl.bodies
  for b_idx = 1, #bodies do
    local body = bodies[b_idx]
    body.head = map_rows_cells(body.head, rewrite_cell_id)
    body.body = map_rows_cells(body.body, rewrite_cell_id)
    bodies[b_idx] = body
  end
  local foot = tbl.foot
  foot.rows = map_rows_cells(foot.rows, rewrite_cell_id)

  local sorted_keys = {}
  for k, _ in pairs(id_map) do
    table.insert(sorted_keys, k)
  end
  table.sort(sorted_keys, function(a, b)
    if #a ~= #b then
      return #a > #b
    end
    return a < b
  end)

  local function rewrite_cell_headers(cell)
    local attr = cell.attr
    local raw_headers = attr.attributes["headers"]
    if raw_headers and raw_headers ~= "" then
      attr.attributes["headers"] = resolve_headers(raw_headers, id_map, sorted_keys)
      cell.attr = attr
    end
    return cell
  end

  head.rows = map_rows_cells(head.rows, rewrite_cell_headers)
  for b_idx = 1, #bodies do
    local body = bodies[b_idx]
    body.head = map_rows_cells(body.head, rewrite_cell_headers)
    body.body = map_rows_cells(body.body, rewrite_cell_headers)
    bodies[b_idx] = body
  end
  foot.rows = map_rows_cells(foot.rows, rewrite_cell_headers)

  tbl.head = head
  tbl.bodies = bodies
  tbl.foot = foot
  return tbl
end

function Span(el)
  local alt = el.attributes["alt"]
  if alt and alt ~= "" then
    local math_el = extract_single_math(el.content)
    if math_el then
      if quarto.doc.is_format("typst") then
        local is_block = math_el.mathtype == "DisplayMath" and "true" or "false"
        local escaped_alt = escape_typst_string(alt)
        return {
          pandoc.RawInline(
            "typst",
            '#math.equation(block: ' .. is_block .. ', alt: "' .. escaped_alt .. '", ['
          ),
          math_el,
          pandoc.RawInline("typst", "])"),
        }
      elseif quarto.doc.is_format("html") then
        el.attributes["alt"] = nil
        local has_attrs = false
        for _ in pairs(el.attributes) do
          has_attrs = true
          break
        end
        if el.identifier == "" and #el.classes == 0 and not has_attrs then
          return math_el
        end
        return el
      end
    end
  end

  local lang = el.attributes["lang"]
  if lang and lang ~= "" and quarto.doc.is_format("typst") then
    local out = pandoc.List({
      pandoc.RawInline("typst", "#text(" .. format_typst_lang_args(lang) .. ")["),
    })
    out:extend(el.content)
    out:insert(pandoc.RawInline("typst", "]"))
    return out
  end

  return nil
end

function Div(el)
  local lang = el.attributes["lang"]
  if lang and lang ~= "" and quarto.doc.is_format("typst") then
    local out = pandoc.List({
      pandoc.RawBlock("typst", "#[\n#set text(" .. format_typst_lang_args(lang) .. ")"),
    })
    out:extend(el.content)
    out:insert(pandoc.RawBlock("typst", "]"))
    return out
  end
  return nil
end
