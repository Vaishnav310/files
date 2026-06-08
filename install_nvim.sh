#!/usr/bin/env bash
set -e

NVIM_VERSION="v0.12.2"
NVIM_TARBALL="nvim-linux-x86_64.tar.gz"
NVIM_DIR="nvim-linux-x86_64"
INSTALL_PREFIX="$HOME/.local"

echo "============================================"
echo " Neovim $NVIM_VERSION Installer"
echo "============================================"

# ── 1. Dependencies ──────────────────────────────────────────────────────────
echo "[1/6] Checking dependencies..."
MISSING=()
for cmd in wget tar git; do
  command -v "$cmd" &>/dev/null || MISSING+=("$cmd")
done
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "  Installing missing packages: ${MISSING[*]}"
  sudo apt-get update -qq && sudo apt-get install -y "${MISSING[@]}"
fi

# ── 2. Download ───────────────────────────────────────────────────────────────
echo "[2/6] Downloading Neovim $NVIM_VERSION..."
TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"

wget -q --show-progress \
  "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/${NVIM_TARBALL}" \
  -O "$NVIM_TARBALL"

# ── 3. Extract & Install ──────────────────────────────────────────────────────
echo "[3/6] Extracting and installing to $INSTALL_PREFIX ..."
tar xzf "$NVIM_TARBALL"
mkdir -p "$INSTALL_PREFIX"
# Copy bin, lib, share into ~/.local (merges cleanly)
cp -r "${NVIM_DIR}/bin"  "$INSTALL_PREFIX/"
cp -r "${NVIM_DIR}/lib"  "$INSTALL_PREFIX/" 2>/dev/null || true
cp -r "${NVIM_DIR}/share" "$INSTALL_PREFIX/"
cd ~
rm -rf "$TMP_DIR"

# ── 4. PATH setup ─────────────────────────────────────────────────────────────
echo "[4/6] Ensuring ~/.local/bin is in PATH..."
PROFILE="$HOME/.bashrc"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'
if ! grep -qF "$PATH_LINE" "$PROFILE"; then
  echo "" >> "$PROFILE"
  echo "# Neovim / local binaries" >> "$PROFILE"
  echo "$PATH_LINE" >> "$PROFILE"
fi
export PATH="$HOME/.local/bin:$PATH"

# Verify
NVIM_BIN="$HOME/.local/bin/nvim"
if [ ! -x "$NVIM_BIN" ]; then
  echo "ERROR: nvim binary not found at $NVIM_BIN — aborting."
  exit 1
fi
echo "  nvim installed: $($NVIM_BIN --version | head -1)"

# ── 5. Write init.lua ─────────────────────────────────────────────────────────
echo "[5/6] Writing Neovim configuration..."
CONFIG_DIR="$HOME/.config/nvim"
mkdir -p "$CONFIG_DIR"

cat > "$CONFIG_DIR/init.lua" << 'LUA'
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

  -- 🌌 SMOOTH CURSOR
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

      RainbowDelimiterRed    = { fg = "#ff5555" },
      RainbowDelimiterYellow = { fg = "#f1fa8c" },
      RainbowDelimiterBlue   = { fg = "#8be9fd" },
      RainbowDelimiterOrange = { fg = "#ffb86c" },
      RainbowDelimiterGreen  = { fg = "#50fa7b" },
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
-- ⌨️ KEYMAPS
------------------------------------------------------------
vim.keymap.set("n", "<C-s>", ":w<CR>")
vim.keymap.set("i", "<C-s>", "<Esc>:w<CR>a")

vim.keymap.set("n", "<C-q>", ":qa<CR>")
vim.keymap.set("i", "<C-q>", "<Esc>:qa<CR>")

vim.keymap.set("n", "<C-t>", ":NvimTreeToggle<CR>")
LUA

echo "  init.lua written to $CONFIG_DIR/init.lua"

# ── 6. Alias setup ────────────────────────────────────────────────────────────
echo "[6/6] Setting up alias 'e' → nvim in ~/.bashrc ..."
ALIAS_LINE="alias e='nvim'"
if ! grep -qF "$ALIAS_LINE" "$HOME/.bashrc"; then
  echo "" >> "$HOME/.bashrc"
  echo "# Quick editor alias" >> "$HOME/.bashrc"
  echo "$ALIAS_LINE" >> "$HOME/.bashrc"
  echo "  Alias added."
else
  echo "  Alias already present, skipping."
fi

# Apply alias to current session
# shellcheck disable=SC1091
source "$HOME/.bashrc" 2>/dev/null || true

echo ""
echo "============================================"
echo " ✅ Installation complete!"
echo "============================================"
echo ""
echo "  Binary : $NVIM_BIN"
echo "  Config : $CONFIG_DIR/init.lua"
echo "  Alias  : 'e' opens nvim"
echo ""
echo "  Run ONE of the following to start:"
echo "    nvim          (after opening a new terminal)"
echo "    e             (alias, after: source ~/.bashrc)"
echo "    $NVIM_BIN     (full path, works right now)"
echo ""
echo "  On first launch lazy.nvim will auto-install all"
echo "  plugins. Wait for it to finish, then restart nvim."
echo ""
