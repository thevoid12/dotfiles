-- packer still calls vim.tbl_islist, which Neovim 0.13 removed
vim.tbl_islist = vim.tbl_islist or vim.islist

-- auto install packer if not installed
local ensure_packer = function()
  local fn = vim.fn
  local install_path = fn.stdpath("data") .. "/site/pack/packer/start/packer.nvim"
  if fn.empty(fn.glob(install_path)) > 0 then
    fn.system({ "git", "clone", "--depth", "1", "https://github.com/wbthomason/packer.nvim", install_path })
    vim.cmd([[packadd packer.nvim]])
    return true
  end
  return false
end
local packer_bootstrap = ensure_packer() -- true if packer was just installed

-- autocommand that reloads neovim and installs/updates/removes plugins
-- when file is saved
vim.cmd([[
  augroup packer_user_config
    autocmd!
    autocmd BufWritePost plugins-setup.lua source <afile> | PackerSync
  augroup end
]])

-- import packer safely
local status, packer = pcall(require, "packer")
if not status then
  return
end

-- add list of plugins to install
return packer.startup(function(use)
  -- editor config
  -- packer can manage itself
  use("wbthomason/packer.nvim")

  use("nvim-lua/plenary.nvim") -- lua functions that many plugins use

  -- ColorSchemes
  use("neanias/everforest-nvim")
  -- ColorSchemes

  use("christoomey/vim-tmux-navigator") -- tmux & split window navigation

  -- Toggle term
  use({
    "akinsho/toggleterm.nvim",
    tag = "*",
    config = function()
      require("toggleterm").setup()
    end,
  })

  -- Trouble detector
  use({
    "folke/trouble.nvim",
    config = function()
      require("trouble").setup({
        icones = false,
      })
    end,
  })

  -- essential plugins
  use("tpope/vim-surround") -- add, delete, change surroundings (it's awesome)

  -- commenting with gc
  use {
    "echasnovski/mini.comment",
    config = function()
      require("mini.comment").setup()
    end
  }


  -- file explorer
  use("nvim-tree/nvim-tree.lua")

  use("nvim-tree/nvim-web-devicons")

  -- fuzzy finding w/ telescope
  use({ "nvim-telescope/telescope-fzf-native.nvim", run = "make" }) -- dependency for better sorting performance
  use({ "nvim-telescope/telescope.nvim", branch = "master" }) -- fuzzy finder

  -- Telescope search
  use({ "nvim-telescope/telescope-live-grep-args.nvim" })

  -- Telescope directory specific search
  use({
    "princejoogie/dir-telescope.nvim",
    requires = { "nvim-telescope/telescope.nvim" },
    config = function()
      require("dir-telescope").setup({
        hidden = true,
        no_ignore = false,
        show_preview = true,
      })
    end,
  })

  -- autocompletion
  use("hrsh7th/nvim-cmp") -- completion plugin
  use("hrsh7th/cmp-buffer") -- source for text in buffer
  use("hrsh7th/cmp-path") -- source for file system paths

  -- snippets
  use("L3MON4D3/LuaSnip") -- snippet engine
  use("saadparwaiz1/cmp_luasnip") -- for autocompletion
  use("rafamadriz/friendly-snippets") -- useful snippets

  use("hrsh7th/cmp-nvim-lsp") -- for autocompletion
  use("onsails/lspkind.nvim") -- vs-code like icons for autocompletion

  -- formatting & linting
  use("stevearc/conform.nvim")

  -- treesitter configuration
  use({
    "nvim-treesitter/nvim-treesitter",
    run = function()
      local ts_update = require("nvim-treesitter.install").update({ with_sync = true })
      ts_update()
    end,
  })

  -- auto closing
  use("windwp/nvim-autopairs") -- autoclose parens, brackets, quotes, etc...
  use("windwp/nvim-ts-autotag") -- autoclose tags

  -- git integration
  use("lewis6991/gitsigns.nvim") -- show line modifications on left hand side

  -- primeagen vimbegood game(helpful to get used to vim keystrokes)
  use("ThePrimeagen/vim-be-good")

  -- Git plugin
  use("tpope/vim-fugitive")

  -- side-by-side diff of all changed files
  use({ "sindrets/diffview.nvim", requires = "nvim-lua/plenary.nvim" })

  -- VS Code style diff (character-level highlights)
  use({ "esmuellert/codediff.nvim", cmd = "CodeDiff" })

  -- Function fold
  use("kevinhwang91/promise-async")
  use({ "kevinhwang91/nvim-ufo", requires = "kevinhwang91/promise-async" })
  -- install without yarn or npm
  use({
    "iamcco/markdown-preview.nvim",
    run = function()
      vim.fn["mkdp#util#install"]()
    end,
  })

  -- image preview
  use("adelarsq/image_preview.nvim")

  -- undotree
  use("mbbill/undotree")

  use({
    "~/.config/nvim/custom-plugin/worktree",
    config = function()
      require("worktree").setup()
    end,
  })
  use("nvim-pack/nvim-spectre")


  if packer_bootstrap then
    require("packer").sync()
  end
end)

