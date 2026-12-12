-- LSP configuration for Neovim 0.13
-- Default configs come from nvim-lspconfig, with local overrides in nvim/lsp/*.lua
-- Mason-installed servers are auto-enabled by mason-lspconfig

vim.g.lsp_enabled = true
vim.g.diagnostic_virtual_text_enabled = false
vim.g.harper_enabled = true

-- Snapshot of enabled LSP configs, used to restore after toggle off/on.
local enabled_configs = {}

local function set_lsp_enabled(enabled)
  vim.g.lsp_enabled = enabled

  if not enabled then
    -- Unfiltered get_configs() evaluates every server on the runtime path.
    enabled_configs = vim.tbl_map(function(config)
      return config.name
    end, vim.lsp.get_configs({ enabled = true }))
  end

  vim.lsp.enable(enabled_configs, enabled)
  vim.diagnostic.enable(enabled)
  if not enabled then
    vim.diagnostic.reset()
  end
end

-- Diagnostics configuration
vim.diagnostic.config({
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "E",
      [vim.diagnostic.severity.WARN] = "W",
      [vim.diagnostic.severity.HINT] = "H",
      [vim.diagnostic.severity.INFO] = "I",
    },
  },
  underline = true,
  update_in_insert = false, -- Only update diagnostics after leaving insert mode
  severity_sort = true,
  float = {
    source = true,
  },
})

-- Custom LSP keymaps (beyond Neovim 0.11+ defaults)
-- Built-in defaults: K (hover), gra (code action), grn (rename), grr (references),
--                    gri (implementation), grt (type def), grx (codelens), gO (symbols), <C-s> (signature)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(ev)
    local opts = { buf = ev.buf }
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
    end

    -- Traditional navigation keymaps (in addition to defaults)
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")

    -- Diagnostics
    map("n", "<leader>ld", vim.diagnostic.open_float, "Show diagnostics")
  end,
})

vim.keymap.set("n", "<leader>lc", function()
  local buf = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = buf })
  if #clients == 0 then
    vim.notify("No LSP clients attached to this buffer", vim.log.levels.INFO)
    return
  end

  vim.ui.select(clients, {
    prompt = "Detach LSP client",
    format_item = function(client) return client.name end,
  }, function(client)
    if not client or not vim.lsp.buf_is_attached(buf, client.id) then return end
    vim.lsp.buf_detach_client(buf, client.id)
    vim.notify("Detached LSP: " .. client.name, vim.log.levels.INFO)
  end)
end, { desc = "Detach LSP client" })

-- Toggle LSP globally
vim.keymap.set("n", "<leader>tl", function()
  set_lsp_enabled(not vim.g.lsp_enabled)
  vim.notify("LSP " .. (vim.g.lsp_enabled and "enabled" or "disabled") .. " globally", vim.log.levels.INFO)
end, { desc = "Toggle LSP" })

-- Toggle diagnostic virtual text
vim.keymap.set("n", "<leader>td", function()
  vim.g.diagnostic_virtual_text_enabled = not vim.g.diagnostic_virtual_text_enabled
  vim.diagnostic.config({
    virtual_text = vim.g.diagnostic_virtual_text_enabled and {
      spacing = 4,
      prefix = "●",
    } or false,
  })
  vim.notify("Diagnostic virtual text " .. (vim.g.diagnostic_virtual_text_enabled and "enabled" or "disabled"), vim.log.levels.INFO)
end, { desc = "Toggle diagnostic virtual text" })

-- Toggle Harper grammar checker
vim.keymap.set("n", "<leader>th", function()
  vim.g.harper_enabled = not vim.g.harper_enabled
  vim.lsp.enable("harper_ls", vim.g.lsp_enabled and vim.g.harper_enabled)
  vim.notify("Harper " .. (vim.g.harper_enabled and "enabled" or "disabled"), vim.log.levels.INFO)
end, { desc = "Toggle Harper grammar checker" })

-- Toggle codelens (0.12+ built-in, run with grx)
vim.keymap.set("n", "<leader>tL", function()
  local enabled = not vim.lsp.codelens.is_enabled({ bufnr = 0 })
  vim.lsp.codelens.enable(enabled, { bufnr = 0 })
  vim.notify("Codelens " .. (enabled and "enabled" or "disabled") .. " (buffer)", vim.log.levels.INFO)
end, { desc = "Toggle codelens (buffer)" })
