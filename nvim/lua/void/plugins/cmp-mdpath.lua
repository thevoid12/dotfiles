-- nvim-cmp source: file completion inside markdown links/images, like VS Code.
-- After `](` it lists files from the markdown file's folder recursively, and
-- cmp narrows them as you type (fuzzy: `img/lo` finds `assets/img/logo.png`).
-- `![](` lists only images. Start with `../` to look in the parent folder.
local M = {}

local IMAGE_EXT = { png = true, jpg = true, jpeg = true, gif = true, svg = true, webp = true, avif = true, bmp = true }
local SKIP_DIR = { [".git"] = true, node_modules = true, [".venv"] = true, target = true, dist = true }
local MAX_ITEMS = 3000

local source = {}

function source.new()
  return setmetatable({}, { __index = source })
end

function source:get_trigger_characters()
  return { "(", "/" }
end

-- keyword = everything typed after `](`
function source:get_keyword_pattern()
  return [[[^)(]*]]
end

local function link_text(before)
  -- text typed after the last `](` with no closing paren yet
  local is_image = before:match("!%[[^%]]*%]%([^)]*$") ~= nil
  local typed = before:match("%]%(([^)]*)$")
  return typed, is_image
end

function source:is_available()
  return vim.bo.filetype == "markdown"
end

function source:complete(params, callback)
  local typed, is_image = link_text(params.context.cursor_before_line)
  if not typed then
    return callback()
  end

  local bufdir = vim.fn.expand("%:p:h")
  local up = typed:match("^(%.%./)+") -- leading ../../
  local prefix = up or ""
  local base = vim.fn.resolve(bufdir .. "/" .. prefix)

  local items = {}
  for name, kind in vim.fs.dir(base, {
    depth = 5,
    skip = function(dir)
      return not SKIP_DIR[vim.fs.basename(dir)]
    end,
  }) do
    if kind == "file" and #items < MAX_ITEMS then
      local base_name = vim.fs.basename(name)
      local ext = base_name:match("%.(%w+)$")
      local hidden = base_name:sub(1, 1) == "."
      local ok = not hidden and (not is_image or (ext and IMAGE_EXT[ext:lower()]))
      if ok then
        local rel = prefix .. name
        items[#items + 1] = {
          label = rel,
          filterText = rel,
          insertText = rel,
          kind = (ext and IMAGE_EXT[ext:lower()]) and 17 or 1, -- File / Text
          sortText = string.format("%03d%s", select(2, rel:gsub("/", "")), rel), -- shallow files first
        }
      end
    end
  end
  callback({ items = items, isIncomplete = false })
end

function M.setup()
  local ok, cmp = pcall(require, "cmp")
  if not ok then
    return
  end
  cmp.register_source("mdpath", source.new())
end

return M
