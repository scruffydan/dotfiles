-- Leader key
vim.g.mapleader = " "
vim.g.maplocalleader = "\\" -- Backslash (escaped in Lua string)

-- Centralized dotfiles path
vim.g.dotfiles_nvim = vim.fn.expand('~/dotfiles/nvim')

-- Add dotfiles nvim directory to runtime path and package path
-- This allows nvim to find plugins and config files in ~/dotfiles/nvim
-- even when nvim is started from a different directory
vim.opt.rtp:prepend(vim.g.dotfiles_nvim)
package.path = package.path .. ';' .. vim.g.dotfiles_nvim .. '/lua/?.lua'

-- UI Settings
vim.opt.number = true -- Add line numbers
vim.opt.relativenumber = true -- Show relative line numbers
vim.opt.spell = true -- Enable spell checking by default
vim.opt.spellfile = vim.g.dotfiles_nvim .. '/spell/en.utf-8.add'
vim.opt.spelllang = "en_us" -- Set spellcheck language

vim.opt.guicursor = ""  -- Prevent cursor from changing when switching modes
vim.opt.conceallevel = 0  -- Don't conceal characters
vim.opt.cursorline = true  -- Highlight current line
vim.opt.scrolloff = 8  -- Keep 8 lines visible above/below cursor
vim.opt.sidescrolloff = 8  -- Keep 8 columns visible left/right
vim.opt.signcolumn = "yes"  -- Always show signcolumn
vim.opt.winborder = "rounded"  -- Rounded border on floating windows
vim.opt.pumborder = "rounded"  -- Rounded border on completion popup

-- Show notifications in one temporary float and keep progress on the command line.
vim.opt.messagesopt:append({ timeout = 3000 })
require("vim._core.ui2").enable({
  msg = {
    targets = { default = "msg", progress = "cmd" },
    msg = { height = 0.25 },
  },
})

-- GUI font for Neovide (and other GUI clients)
vim.opt.guifont = "SauceCodePro NFM:h16"

-- Split behavior
vim.opt.splitright = true  -- Open vertical splits to the right
vim.opt.splitbelow = true  -- Open horizontal splits below

-- Tab settings (2 spaces)
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

-- Text wrapping behavior
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true

-- Whitespace display modes (toggle with <leader>tw)
-- 1 = default (lead/trail/tab/eol), 2 = all spaces, 3 = off
require("util").set_whitespace_mode(1)

-- Performance settings
vim.opt.updatetime = 250  -- Faster completion and git signs
vim.opt.timeoutlen = 300  -- Faster key sequence completion

-- Search settings
vim.opt.ignorecase = true  -- Case insensitive search
vim.opt.smartcase = true   -- Unless uppercase used
vim.opt.incsearch = true   -- Incremental search
vim.opt.hlsearch = true    -- Highlight matches

-- Folding with treesitter
vim.opt.foldmethod = "expr"
vim.o.foldexpr = vim.treesitter.foldexpr
vim.opt.foldlevel = 99  -- Start with all folds open
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
vim.opt.foldtext = ""  -- Show first line of fold as-is

-- Load keymaps and commands
require('keymaps')

-- Load Neovide configuration
require('neovide')

-- Forward Neovim progress updates through tmux so Ghostty can show a native progress bar.
do
  local in_tmux = vim.env.TMUX ~= nil
  local ui = vim.api.nvim_list_uis()[1]
  -- tmux passthrough only works when Neovim is attached to a tty-backed UI.
  local can_tmux_passthrough = in_tmux and ui and ui.stdout_tty

  if can_tmux_passthrough then
    local function tmux_progress_send(sequence)
      -- Wrap OSC 9;4 in tmux's DCS passthrough so Ghostty can see it outside tmux.
      vim.api.nvim_ui_send("\027Ptmux;\027\027]" .. sequence .. "\007\027\\")
    end

    vim.api.nvim_create_autocmd("Progress", {
      group = vim.api.nvim_create_augroup("TmuxGhosttyProgress", { clear = true }),
      desc = "Forward Neovim progress to the outer terminal through tmux",
      callback = function(ev)
        local status = ev.data.status

        -- Match Neovim's builtin OSC 9;4 behavior, but send it through tmux.
        if status == nil and ev.data.percent == nil then
          return
        end

        if status == nil or status == "running" then
          tmux_progress_send(string.format("9;4;1;%d", ev.data.percent or 0))
        else
          tmux_progress_send("9;4;0;0")
        end
      end,
    })
  end
end

-- Load plugins
require('lazy-setup')

-- Load LSP configuration
require('lsp')
