------------------------------------------------------------
-- BASIC SETTINGS (HACKER UX)
------------------------------------------------------------
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.termguicolors = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"

vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.updatetime = 50

------------------------------------------------------------
-- BOOTSTRAP lazy.nvim
------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

------------------------------------------------------------
-- PLUGINS
------------------------------------------------------------
require("lazy").setup({

  -- 💜 THEME
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
  },

  -- 📁 FILE TREE
  { "nvim-tree/nvim-tree.lua" },
  { "nvim-tree/nvim-web-devicons" },

  -- 🔍 FUZZY FINDER
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" }
  },

  -- 📑 TABS
  {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" }
  },

  -- 🖥 TERMINAL
  {
    "akinsho/toggleterm.nvim",
    version = "*"
  },

  -- 🌌 SMOOTH CURSOR (FIXED PROPERLY)
  {
    "gen740/SmoothCursor.nvim",
    config = function()
      require("smoothcursor").setup({
        type = "default",
        fancy = {
          enable = true,
        }
      })
    end,
  },

  -- 🧠 LSP
  { "neovim/nvim-lspconfig" },

  -- ⚡ AUTOCOMPLETE
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    }
  },

  { "L3MON4D3/LuaSnip" },
})

------------------------------------------------------------
-- 💜 THEME (HACKER PURPLE)
------------------------------------------------------------
require("catppuccin").setup({
  flavour = "mocha",
  transparent_background = true,

  custom_highlights = function(colors)
    return {
      CursorLine = { bg = colors.surface0 },
      Visual = { bg = colors.surface1 },

      RainbowDelimiterRed = { fg = "#ff5555" },
      RainbowDelimiterYellow = { fg = "#f1fa8c" },
      RainbowDelimiterBlue = { fg = "#8be9fd" },
      RainbowDelimiterOrange = { fg = "#ffb86c" },
      RainbowDelimiterGreen = { fg = "#50fa7b" },
      RainbowDelimiterViolet = { fg = "#bd93f9" },
    }
  end,
})

vim.cmd.colorscheme("catppuccin")

------------------------------------------------------------
-- 📁 FILE TREE
------------------------------------------------------------
require("nvim-tree").setup()

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    require("nvim-tree.api").tree.open()
  end,
})

------------------------------------------------------------
-- 🔍 TELESCOPE (Ctrl+P)
------------------------------------------------------------
local telescope = require("telescope")
telescope.setup()

vim.keymap.set("n", "<C-p>", "<cmd>Telescope find_files<CR>")
vim.keymap.set("n", "<C-f>", "<cmd>Telescope live_grep<CR>")

------------------------------------------------------------
-- 📑 BUFFERLINE (VS CODE TABS)
------------------------------------------------------------
require("bufferline").setup({
  options = {
    mode = "buffers",
    separator_style = "slant",
    diagnostics = "nvim_lsp",
  }
})

------------------------------------------------------------
-- 🖥 FLOATING TERMINAL
------------------------------------------------------------
require("toggleterm").setup({
  size = 20,
  open_mapping = [[<C-\>]],
  direction = "float",
  float_opts = {
    border = "curved",
  },
})

------------------------------------------------------------
-- 🧠 LSP (MODERN NEOVIM 0.11+)
------------------------------------------------------------
vim.lsp.config("pyright", {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", ".git" },
})

vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = {
    "javascript",
    "typescript",
    "javascriptreact",
    "typescriptreact"
  },
  root_markers = { "package.json", ".git" },
})

vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".git" },
})

vim.lsp.enable({
  "pyright",
  "ts_ls",
  "lua_ls",
})

------------------------------------------------------------
-- ⚡ AUTOCOMPLETE
------------------------------------------------------------
local cmp = require("cmp")

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping.confirm({ select = true }),
  }),
  sources = {
    { name = "nvim_lsp" },
    { name = "buffer" },
    { name = "path" },
  }
})

------------------------------------------------------------
-- ⌨️ KEYMAPS (SAFE + WORKING)
------------------------------------------------------------
vim.keymap.set("n", "<C-s>", ":w<CR>")
vim.keymap.set("i", "<C-s>", "<Esc>:w<CR>a")

vim.keymap.set("n", "<C-q>", ":qa<CR>")
vim.keymap.set("i", "<C-q>", "<Esc>:qa<CR>")

vim.keymap.set("n", "<C-t>", ":NvimTreeToggle<CR>")

