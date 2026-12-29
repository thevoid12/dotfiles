-- set leader key to space
vim.g.mapleader = " "

local keymap = vim.keymap -- for conciseness
local opts = { noremap = true, silent = true }

-- use g- and g+ for undo and redo
-- keymap.set("n", "u", "g-")
-- keymap.set("n", "r", "g+")

-- use jk to exit insert mode
keymap.set("i", "jk", "<ESC>")

-- move any lines when selected
keymap.set("v", "J", ":m '>+1<CR>gv=gv")
keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- keymap.set copy and paste selected text
keymap.set("x", "<leader>p", '\"_dP')

-- keymap.set navigations in insert mode
keymap.set("i", "<C-k>", "<Up>")
keymap.set("i", "<C-j>", "<Down>")
keymap.set("i", "<C-l>", "<Right>")
keymap.set("i", "<C-h>", "<Left>")

-- keymap.set search word and replace
keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])

-- keymap.set redo
keymap.set("n", "r", "<C-r>")

-- clear search highlights
keymap.set("n", "<Esc>", ":nohl<CR>")

-- delete single character without copying into register
keymap.set("n", "x", '"_x')

-- increment/decrement numbers
keymap.set("n", "<leader>+", "<C-a>") -- increment
keymap.set("n", "<leader>-", "<C-x>") -- decrement

-- window management
keymap.set("n", "<leader>sv", "<C-w>v") -- split window vertically
keymap.set("n", "<leader>sh", "<C-w>s") -- split window horizontally
keymap.set("n", "<leader>se", "<C-w>=") -- make split windows equal width & height
keymap.set("n", "<leader>sx", ":close<CR>") -- close current split window

keymap.set("n", "<leader>to", ":tabnew<CR>") -- open new tab
keymap.set("n", "<leader>tx", ":tabclose<CR>") -- close current tab
keymap.set("n", "<leader>tn", ":tabn<CR>") --  go to next tab
keymap.set("n", "<leader>tp", ":tabp<CR>") --  go to previous tab

----------------------
-- Plugin Keybinds
----------------------

-- nvim-tree
keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>") -- toggle file explorer

-- diagnostic keymaps
keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Go to Previous [D]iagnostic message" })
keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Go to Next [D]iagnostic message" })
keymap.set("n", "<leader>E", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })

-- telescope
keymap.set("n", "<leader><leader>", "<cmd>Telescope find_files<cr>") -- find files within current working directory, respects .gitignore
keymap.set("n", "<leader>fs", "<cmd>Telescope live_grep<cr>") -- find string in current working directory as you type
keymap.set("n", "<leader>fd", "<cmd>Telescope dir live_grep<CR>", { noremap = true, silent = true })
keymap.set("n", "<leader>pd", "<cmd>Telescope dir find_files<CR>", { noremap = true, silent = true })
keymap.set("n", "<leader>fg", "<cmd>Telescope git_files<cr>") -- find string in current working directory as you type
keymap.set("n", "<leader>fc", "<cmd>Telescope grep_string<cr>") -- find string under cursor in current working directory
keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>") -- list open buffers in current neovim instance
keymap.set("n", "<leader>sd", "<cmd>Telescope diagnostics<CR>")
keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>") -- list available help tags
keymap.set("n", "gr", "<Cmd>Telescope lsp_references<CR>")
keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>")
keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>")
keymap.set("n", "<leader>fr", function()
  local api = require("nvim-tree.api")
  local file = vim.api.nvim_buf_get_name(0)

  if not require("nvim-tree.view").is_visible() then
    api.tree.open()
  end

  if file ~= "" then
    api.tree.change_root(vim.fn.fnamemodify(file, ":p:h"))
  end
end)

keymap.set("n", "<leader>pr", function()
  local api = require("nvim-tree.api")
  local root = vim.g.nvim_startup_root

  if not root or root == "" then
    return
  end

  if not require("nvim-tree.view").is_visible() then
    api.tree.open()
  end

  api.tree.change_root(root)
end)

-- telescope git commands (not on youtube nvim video)
keymap.set("n", "<leader>gc", "<cmd>Telescope git_commits<cr>") -- list all git commits (use <cr> to checkout) ["gc" for git commits]
keymap.set("n", "<leader>gfc", "<cmd>Telescope git_bcommits<cr>") -- list git commits for current file/buffer (use <cr> to checkout) ["gfc" for git file commits]
keymap.set("n", "<leader>gb", "<cmd>Telescope git_branches<cr>") -- list git branches (use <cr> to checkout) ["gb" for git branch]
keymap.set("n", "<leader>gs", "<cmd>Telescope git_status<cr>") -- list current changes per file with diff preview ["gs" for git status]
keymap.set("n", "<leader>gf", "<cmd>Gvdiff :0<cr>")

-- line travel keymap
keymap.set("n", "`", "0")
keymap.set({ "n", "o" }, "-", "$") -- end of line (also works with d-, c-, y-)
keymap.set("x", "-", "g_") -- visual: end of line, without the newline
keymap.set("n", "de", "d$")
keymap.set("n", "ce", "c$")

keymap.set("n", "<leader>rs", ":LspRestart<CR>") -- mapping to restart lsp if necessary

-- keymap.set("n", "<c-s>", ":lua vim.lsp.buf.format()<cr>")
-- format + save (normal and insert mode)
local function format_and_save()
  require("conform").format({ lsp_format = "fallback" }, function()
    vim.cmd("silent! update")
  end)
end
keymap.set({ "n", "i" }, "<C-s>", function()
  vim.cmd("stopinsert")
  format_and_save()
end, { desc = "Format and save" })

-- Trouble
keymap.set("n", "<leader>xx", "<Cmd>Trouble<CR>")

-- terminal at current file's dir (like VS Code)
local function term_here(split_cmd)
  return function()
    local dir = vim.fn.expand("%:p:h")
    if dir == "" or vim.fn.isdirectory(dir) == 0 then
      dir = vim.fn.getcwd()
    end
    vim.cmd("lcd " .. vim.fn.fnameescape(dir))
    vim.cmd(split_cmd)
    vim.cmd("terminal")
    vim.cmd("startinsert")
  end
end
keymap.set("n", "<leader>tt", term_here("botright 15split"), { desc = "Terminal below" })
keymap.set("n", "<leader>tv", term_here("vsplit"), { desc = "Terminal right" })
keymap.set("n", "<leader>tT", term_here("tabnew"), { desc = "Terminal in new tab" })

-- for fuzzyfinder

-- some actions on lsp current buffer
keymap.set("n", "<leader>ca", function () vim.lsp.buf.code_action() end, opts)
keymap.set("n", "<leader>rn", function () vim.lsp.buf.rename() end, opts)

-- undotree
keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)

-- git-worktree remap
keymap.set("n", "<leader>gw", function()
  vim.cmd("Worktrees")
end)

keymap.set("n", "<leader>gwd", function()
  vim.cmd("WorktreesDelete")
end)

keymap.set("n", "<leader>gwf", function()
  vim.cmd("WorktreesFetch")
end)

keymap.set("n", "<C-b>", "<cmd>normal! 10<C-y><CR>", { desc = "Scroll up 10 lines" })
keymap.set("n", "<C-n>", "<cmd>normal! 10<C-e><CR>", { desc = "Scroll down 10 lines" })

vim.filetype.add({
  pattern = {
    ["Jenkinsfile.*"] = "groovy",
  },
})

vim.keymap.set('n', '<leader>S', '<cmd>lua require("spectre").toggle()<CR>', {
    desc = "Toggle Spectre"
})
vim.keymap.set('n', '<leader>sw', '<cmd>lua require("spectre").open_visual({select_word=true})<CR>', {
    desc = "Search current word"
})
vim.keymap.set('v', '<leader>sw', '<esc><cmd>lua require("spectre").open_visual()<CR>', {
    desc = "Search current word"
})
vim.keymap.set('n', '<leader>sp', '<cmd>lua require("spectre").open_file_search({select_word=true})<CR>', {
    desc = "Search on current file"
})


-- call hierarchy: who calls this function / what does it call
keymap.set("n", "<leader>ci", "<cmd>Telescope lsp_incoming_calls<cr>", { desc = "Incoming calls (callers)" })
keymap.set("n", "<leader>co", "<cmd>Telescope lsp_outgoing_calls<cr>", { desc = "Outgoing calls" })


-- codediff (VS Code style) for all changes; diffview kept for file history
keymap.set("n", "<leader>gd", "<cmd>CodeDiff<cr>", { desc = "CodeDiff: all changes" })
keymap.set("n", "<leader>gq", "<cmd>tabclose<cr>", { desc = "Close diff tab" })
keymap.set("n", "<leader>gl", "<cmd>CodeDiff history<cr>", { desc = "CodeDiff: commit history" })
keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Diffview: current file history" })

-- gitsigns: jump between changes in the current file
keymap.set("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next change" })
keymap.set("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Previous change" })
keymap.set("n", "<leader>hp", function() require("gitsigns").preview_hunk() end, { desc = "Preview change" })

-- fugitive status window (stage / commit / push)
keymap.set("n", "<leader>gg", "<cmd>Git<cr>", { desc = "Git status" })

-- markdown preview in browser (like VS Code ctrl+shift+v)
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    -- open only (not toggle): toggling off stops the shared server and closes every preview.
    -- Close a preview by closing its browser tab.
    keymap.set("n", "<leader>md", "<Cmd>MarkdownPreview<CR>", { buffer = true, desc = "Markdown preview" })
  end,
})

-- print the preview URL so it can be opened by hand if the browser doesn't launch
vim.g.mkdp_echo_preview_url = 1

-- keep previews open when switching buffers, so several md pages can be open at once
vim.g.mkdp_auto_close = 0
-- 0 = re-render on every text change / cursor move, no need to save
vim.g.mkdp_refresh_slow = 0

-- pick up on-disk edits (e.g. from Claude Code) and refresh the preview
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  callback = function()
    if vim.fn.mode() ~= "c" then vim.cmd("silent! checktime") end
  end,
})
-- background poll so open previews update even while nvim is idle/unfocused
local mkdp_timer = vim.uv.new_timer()
mkdp_timer:start(1000, 1000, vim.schedule_wrap(function()
  if vim.fn.mode() ~= "c" then vim.cmd("silent! checktime") end
end))
-- after buffer reloads from disk, tell markdown-preview to re-render
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  pattern = "*.md",
  callback = function()
    vim.cmd("silent! doautocmd <nomodeline> TextChanged")
  end,
})

-- Ctrl+/ toggles comment, like VS Code (terminals send <C-_> for Ctrl+/ unless kitty keyboard protocol is active)
keymap.set("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment" })
keymap.set("x", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })
keymap.set("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment" })
keymap.set("x", "<C-_>", "gc", { remap = true, desc = "Toggle comment" })

-- Ctrl+z: undo instead of suspending nvim; Ctrl+Shift+z / Ctrl+y: redo
keymap.set({ "n", "x" }, "<C-z>", "u", { desc = "Undo" })
keymap.set("i", "<C-z>", "<C-o>u", { desc = "Undo" })
keymap.set({ "n", "x" }, "<C-S-z>", "<C-r>", { desc = "Redo" })
keymap.set("i", "<C-S-z>", "<C-o><C-r>", { desc = "Redo" })
keymap.set("n", "<C-y>", "<C-r>", { desc = "Redo" })

-- resize panes with Ctrl+arrows
keymap.set("n", "<C-Left>", "<cmd>vertical resize -5<cr>", { desc = "Pane narrower" })
keymap.set("n", "<C-Right>", "<cmd>vertical resize +5<cr>", { desc = "Pane wider" })
keymap.set("n", "<C-Up>", "<cmd>resize +3<cr>", { desc = "Pane taller" })
keymap.set("n", "<C-Down>", "<cmd>resize -3<cr>", { desc = "Pane shorter" })
