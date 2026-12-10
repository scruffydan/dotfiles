-- Automatic bullet point continuation for Markdown
local filetypes = { "markdown" }

return {
  "bullets-vim/bullets.vim",
  ft = filetypes,
  init = function()
    vim.g.bullets_enabled_file_types = filetypes
    vim.g.bullets_set_mappings = 0
    vim.g.bullets_custom_mappings = {
      { "imap", "<CR>", "<Plug>(dotfiles-bullets-enter)" },
      { "nmap", "o", "<Plug>(bullets-newline)" },
      { "vmap", "gN", "<Plug>(bullets-renumber)" },
      { "nmap", "gN", "<Plug>(bullets-renumber)" },
      { "nmap", "<leader>x", "<Plug>(bullets-toggle-checkbox)" },
      { "imap", "<C-t>", "<Plug>(bullets-demote)" },
      { "nmap", ">>", "<Plug>(bullets-demote)" },
      { "vmap", ">", "<Plug>(bullets-demote)" },
      { "imap", "<C-d>", "<Plug>(bullets-promote)" },
      { "nmap", "<<", "<Plug>(bullets-promote)" },
      { "vmap", "<", "<Plug>(bullets-promote)" },
    }
  end,
  config = function()
    vim.keymap.set("i", "<Plug>(dotfiles-bullets-enter)", function()
      local blink_ok, blink = pcall(require, "blink.cmp")
      if blink_ok and blink.accept() then
        return ""
      end

      -- The buffer-local mapping can outlive a manual filetype change.
      if vim.list_contains(filetypes, vim.bo.filetype) then
        return "<Plug>(bullets-newline)"
      end
      return "<CR>"
    end, { expr = true, desc = "Accept completion or continue bullet" })
  end,
}
