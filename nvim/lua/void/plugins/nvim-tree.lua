local ok, nvimtree = pcall(require, "nvim-tree")
if not ok then
  return
end

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.cmd([[ highlight NvimTreeIndentMarker guifg=#3FC5FF ]])

-- paste an image from the system clipboard (Wayland) into the folder under the cursor
local has_wl = vim.fn.executable("wl-paste") == 1

local function clipboard_image_mime()
  if not has_wl then
    return nil
  end
  for _, t in ipairs(vim.fn.systemlist({ "wl-paste", "--list-types" })) do
    if t:match("^image/") then
      return t
    end
  end
end

-- files/folders copied in a file manager (or anywhere) show up as file:// URIs in the clipboard
local function clipboard_files()
  if not has_wl then
    return nil
  end
  local types = vim.fn.systemlist({ "wl-paste", "--list-types" })
  local has = {}
  for _, t in ipairs(types) do
    has[t] = true
  end
  local mime = (has["x-special/gnome-copied-files"] and "x-special/gnome-copied-files")
    or (has["text/uri-list"] and "text/uri-list")
    or (has["application/x-kde4-urilist"] and "application/x-kde4-urilist")
  if not mime then
    return nil
  end
  local out = vim.fn.system({ "wl-paste", "--no-newline", "--type", mime })
  local is_cut = has["application/x-kde-cutselection"] and vim.fn.system({ "wl-paste", "--no-newline", "--type", "application/x-kde-cutselection" }):match("1") ~= nil
  local paths = {}
  for line in out:gmatch("[^\r\n]+") do
    if line == "cut" then
      is_cut = true
    elseif line:match("^file://") then
      paths[#paths + 1] = vim.uri_to_fname(line)
    end
  end
  if #paths == 0 then
    return nil
  end
  return paths, is_cut
end

-- name that does not collide: foo.txt -> foo-copy.txt -> foo-copy2.txt
local function free_name(dir, name)
  if not vim.uv.fs_stat(dir .. "/" .. name) then
    return name
  end
  local stem, ext = name:match("^(.*)(%.[^./]+)$")
  if not stem or stem == "" then
    stem, ext = name, ""
  end
  local n = 1
  while true do
    local cand = stem .. "-copy" .. (n > 1 and n or "") .. ext
    if not vim.uv.fs_stat(dir .. "/" .. cand) then
      return cand
    end
    n = n + 1
  end
end

local function paste_files()
  local api = require("nvim-tree.api")
  local node = api.tree.get_node_under_cursor()
  if not node then
    return
  end
  local dir = node.type == "directory" and node.absolute_path or vim.fn.fnamemodify(node.absolute_path, ":h")
  local paths, is_cut = clipboard_files()
  if not paths then
    vim.notify("No files in clipboard", vim.log.levels.WARN)
    return
  end
  local done, failed = 0, {}
  for _, src in ipairs(paths) do
    if not vim.uv.fs_stat(src) then
      failed[#failed + 1] = src .. " (missing)"
    elseif src == dir or dir:sub(1, #src + 1) == src .. "/" then
      failed[#failed + 1] = src .. " (cannot paste a folder into itself)"
    else
      local name = free_name(dir, vim.fs.basename(src))
      local cmd = is_cut and { "mv", "--", src, dir .. "/" .. name } or { "cp", "-a", "--", src, dir .. "/" .. name }
      local res = vim.system(cmd):wait()
      if res.code == 0 then
        done = done + 1
      else
        failed[#failed + 1] = src .. " (" .. vim.trim(res.stderr or "") .. ")"
      end
    end
  end
  api.tree.reload()
  local msg = (is_cut and "Moved " or "Copied ") .. done .. " item(s) into " .. dir
  if #failed > 0 then
    msg = msg .. "\nFailed:\n" .. table.concat(failed, "\n")
  end
  vim.notify(msg, #failed > 0 and vim.log.levels.WARN or vim.log.levels.INFO)
end

local function paste_image()
  local api = require("nvim-tree.api")
  local node = api.tree.get_node_under_cursor()
  if not node then
    return
  end
  local dir = node.type == "directory" and node.absolute_path or vim.fn.fnamemodify(node.absolute_path, ":h")

  local mime = clipboard_image_mime()
  if not mime then
    vim.notify("No image in clipboard", vim.log.levels.WARN)
    return
  end
  local ext = mime:match("^image/(%w+)") or "png"
  if ext == "jpeg" then ext = "jpg" end

  vim.ui.input({ prompt = "Image name: ", default = os.date("image-%Y%m%d-%H%M%S") .. "." .. ext }, function(name)
    if not name or name == "" then
      return
    end
    local path = dir .. "/" .. name
    if vim.uv.fs_stat(path) then
      vim.notify(name .. " already exists", vim.log.levels.ERROR)
      return
    end
    local res = vim.system({ "sh", "-c", 'wl-paste --type "$1" > "$2"', "sh", mime, path }):wait()
    if res.code ~= 0 then
      vim.notify("wl-paste failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
      return
    end
    api.tree.reload()
    vim.notify("Saved " .. path)
  end)
end

-- open the folder containing the file (or the folder itself) in the system file manager
local function open_in_file_manager()
  local path
  if vim.bo.filetype == "NvimTree" then
    local node = require("nvim-tree.api").tree.get_node_under_cursor()
    path = node and node.absolute_path
  else
    path = vim.api.nvim_buf_get_name(0)
  end
  if not path or path == "" then
    path = vim.fn.getcwd()
  end
  local dir = vim.fn.isdirectory(path) == 1 and path or vim.fn.fnamemodify(path, ":h")
  vim.system({ vim.fn.has("mac") == 1 and "open" or "xdg-open", dir }, { detach = true })
  vim.notify("Opened " .. dir .. " in file manager")
end
_G.void_open_in_file_manager = open_in_file_manager

-- right-click menu entry
vim.cmd([[anoremenu PopUp.-FMSep- <Nop>]])
vim.cmd([[anoremenu PopUp.Open\ in\ File\ Manager <Cmd>lua void_open_in_file_manager()<CR>]])

local function on_attach(bufnr)
  local api = require("nvim-tree.api")
  api.config.mappings.default_on_attach(bufnr)
  vim.keymap.set("n", "go", open_in_file_manager, { buffer = bufnr, desc = "Open in file manager" })
  vim.keymap.set("n", "gi", paste_image, { buffer = bufnr, desc = "Paste clipboard image" })

  -- `p` pastes a file copied/cut inside the tree; otherwise pastes a system-clipboard image
  local tree_clip = false
  local function copy_node()
    tree_clip = true
    api.fs.copy.node()
  end
  vim.keymap.set("n", "c", copy_node, { buffer = bufnr, desc = "Copy" })
  vim.keymap.set("n", "y", copy_node, { buffer = bufnr, desc = "Copy" })
  vim.keymap.set("n", "x", function()
    tree_clip = true
    api.fs.cut()
  end, { buffer = bufnr, desc = "Cut" })
  vim.keymap.set("n", "p", function()
    if not tree_clip and clipboard_files() then
      paste_files()
    elseif not tree_clip and clipboard_image_mime() then
      paste_image()
    else
      tree_clip = false
      api.fs.paste()
    end
  end, { buffer = bufnr, desc = "Paste (files, folders or image from system clipboard)" })
end

nvimtree.setup({
  on_attach = on_attach,
  sync_root_with_cwd = false,
  respect_buf_cwd = false,
  update_cwd = false,

  update_focused_file = {
    enable = true,
    update_root = false, -- 🔑 CRITICAL
    ignore_list = { "TelescopePrompt" },
  },

  actions = {
    open_file = {
      window_picker = {
        enable = false,
      },
    },
  },
})

local function open_nvim_tree(data)
  local directory = vim.fn.isdirectory(data.file) == 1
  if directory then
    require("nvim-tree.api").tree.open({ path = data.file })
  else
    require("nvim-tree.api").tree.open()
  end
end

vim.api.nvim_create_autocmd("VimEnter", {
  callback = open_nvim_tree,
})

vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    local api = require("nvim-tree.api")

    if not require("nvim-tree.view").is_visible() then
      return
    end

    local buf = vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    if file == "" then return end

    api.tree.find_file({
      open = true,
      focus = false,
    })
  end,
})
