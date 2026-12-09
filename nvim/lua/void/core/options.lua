local opt = vim.opt
local api = vim.api

opt.relativenumber = true
opt.nu = true
opt.wrap = false

opt.swapfile = false
opt.backup = false
opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
opt.undofile = true
opt.hlsearch = true

opt.incsearch = true
opt.scrolloff = 999
opt.isfname:append("@-@")
opt.updatetime = 50
opt.colorcolumn = ""
opt.laststatus = 4
opt.statusline = "%f %m %l:%c"

api.nvim_set_hl(0, "StatusLine", { bg = "none" })
api.nvim_set_hl(0, "StatusLineNC", { bg = "none" })

opt.ignorecase = true
opt.smartcase = true

opt.termguicolors = true
opt.background = "dark"
opt.signcolumn = "yes"

opt.backspace = "indent,eol,start"

opt.clipboard:append("unnamedplus")

opt.splitright = true
opt.splitbelow = true

opt.iskeyword:append("-")

opt.encoding = "utf-8"
opt.expandtab = true

opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2

opt.fileformat = 'unix'

-- markdown: wrap long lines at word boundaries, move by visual line
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    local map = function(lhs, rhs) vim.keymap.set("n", lhs, rhs, { buffer = true }) end
    map("j", "gj")
    map("k", "gk")
  end,
})

-- reload files changed on disk by other programs (e.g. Claude Code in another kitty window)
opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  callback = function()
    if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then
      vim.cmd("silent! checktime")
    end
  end,
})

-- poll for external changes so open buffers update without focus/cursor events
local autoread_timer = vim.uv.new_timer()
autoread_timer:start(1000, 1000, vim.schedule_wrap(function()
  if vim.fn.mode() ~= "c" then
    vim.cmd("silent! checktime")
  end
end))

-- terminal/window title: "nvim - <folder>" so multiple instances are distinguishable
opt.title = true
local function set_title()
  local root = vim.g.nvim_startup_root or vim.fn.getcwd(-1, -1)
  local name = vim.fn.fnamemodify(root, ":p:h:t")
  vim.opt.titlestring = "nvim - " .. name
end
set_title()
vim.api.nvim_create_autocmd("DirChanged", { callback = set_title })
