local color_captions = true

local function wrap_caption_label(inlines)
  local prefix = pandoc.List()
  local split_idx = nil

  for idx, el in ipairs(inlines) do
    if el.t == "Str" then
      local before, after = el.text:match("^(.-:)(.*)$")
      if before then
        prefix:insert(pandoc.Str(before))
        if after ~= "" then
          inlines[idx] = pandoc.Str(after)
          split_idx = idx - 1
        else
          split_idx = idx
        end
        break
      else
        prefix:insert(el)
      end
    elseif el.t == "Space" then
      prefix:insert(el)
    else
      break
    end
  end

  if not split_idx or #prefix == 0 then
    return inlines
  end

  -- Only wrap numbered crossref prefixes (e.g., "Figure 1:", "Table S1:")
  local prefix_text = pandoc.utils.stringify(prefix)
  if not prefix_text:match("%d") or #prefix_text > 32 then
    return inlines
  end

  local rest = pandoc.List()
  for idx = split_idx + 1, #inlines do
    rest:insert(inlines[idx])
  end

  local out = pandoc.List({
    pandoc.Span(prefix, pandoc.Attr("", { "sar-caption-label" })),
  })
  out:extend(rest)
  return out
end

local function process_blocks(blocks)
  local in_figcaption = false
  local wrapped_label = false

  for _, blk in ipairs(blocks) do
    if blk.t == "RawBlock" and blk.format == "html" then
      if blk.text:match("^<figcaption%f[%s>]") and blk.text:match("quarto%-float%-caption") then
        in_figcaption = true
        wrapped_label = false
        if not color_captions then
          blk.text = blk.text:gsub('class="([^"]*)"', 'class="%1 sar-caption-hybrid"', 1)
        end
      elseif blk.text:match("^</figcaption>") then
        in_figcaption = false
        wrapped_label = false
      end
    elseif in_figcaption and not wrapped_label and (blk.t == "Plain" or blk.t == "Para") then
      blk.content = wrap_caption_label(blk.content)
      wrapped_label = true
    end
  end

  return blocks
end

return {
  {
    Meta = function(meta)
      local val = meta["color-captions"]
      if val == false or (val ~= nil and pandoc.utils.stringify(val) == "false") then
        color_captions = false
      end
    end,
  },
  {
    Blocks = function(blocks)
      if not quarto.doc.is_format("html") then
        return nil
      end
      return process_blocks(blocks)
    end,
  },
}
