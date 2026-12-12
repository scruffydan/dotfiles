return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local lualine = require("lualine")
    -- Start tracking native progress before Lualine's first queued draw.
    vim.ui.progress_status()

    -- Tokens are unique within a client. Reports can omit the title or percentage.
    local work = {}
    local function update_work(data)
      local id, params = data.client_id, data.params
      local token, value = params.token, params.value
      if type(value) ~= "table" then return end

      local tasks = work[id] or {}
      if value.kind == "begin" and type(value.title) == "string" then
        tasks[token] = { title = value.title, percentage = value.percentage }
      elseif value.kind == "report" and tasks[token] then
        tasks[token].percentage = value.percentage or tasks[token].percentage
      elseif value.kind == "end" then
        tasks[token] = nil
      end
      work[id] = next(tasks) and tasks or nil
    end

    local function progress()
      local parts = {}
      for id, tasks in pairs(work) do
        local client = vim.lsp.get_client_by_id(id)
        -- A server may disconnect without sending an end event.
        if not client or client:is_stopped() or not next(client.attached_buffers) then
          work[id] = nil
        else
          for _, task in pairs(tasks) do
            local percent = type(task.percentage) == "number" and (" " .. task.percentage .. "%") or ""
            parts[#parts + 1] = client.name .. " " .. task.title .. percent
          end
        end
      end
      table.sort(parts)
      local native = vim.ui.progress_status()
      if native ~= "" then table.insert(parts, 1, native) end
      -- Lualine passes component text through Neovim's statusline formatter.
      return (table.concat(parts, " | "):gsub("%c", " "):gsub("%%", "%%%%"))
    end

    -- Hide native mode display (lualine handles it)
    vim.opt.showmode = false

    lualine.setup({
      options = {
        theme = "submonokai",
        component_separators = { left = "|", right = "|" },
        section_separators = { left = "", right = "" },
        globalstatus = true,
      },
      sections = {
        lualine_a = {
          "mode",
          {
            function()
              local reg = vim.fn.reg_recording()
              return reg ~= "" and "recording @" .. reg or ""
            end,
          },
        },
        lualine_b = {
          {
            "filename",
            symbols = { modified = "● ", readonly = "", unnamed = "[No Name]" },
          },
          {
            function()
              return vim.bo.readonly and "[RO]" or ""
            end,
            color = { fg = "#ff9500", gui = "bold" },
            padding = 0,
          },
        },
        lualine_c = {
          {
            "searchcount",
            timeout = 500,
            cond = function()
              return vim.v.hlsearch ~= 0
            end,
          },
          {
            "branch",
            cond = function()
              return vim.v.hlsearch == 0
            end,
          },
          {
            "diff",
            symbols = { added = "● ", modified = "● ", removed = "● " },
            cond = function()
              return vim.v.hlsearch == 0
            end,
          },
          "diagnostics",
          progress,
        },
        lualine_x = {
          -- Sidekick CLI session status
          {
            function()
              local status = require("sidekick.status").cli()
              return " " .. (#status > 1 and #status or "")
            end,
            cond = function()
              return #require("sidekick.status").cli() > 0
            end,
            color = "Special",
          },
          {
            function()
              return vim.fn.fnamemodify(vim.fn.getcwd(), ':t')
            end,
            icon = '',
          },
          "encoding",
          "fileformat",
          "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    })

    vim.api.nvim_create_autocmd({ "Progress", "LspProgress", "LspDetach" }, {
      group = vim.api.nvim_create_augroup("LualineProgressRefresh", { clear = true }),
      callback = function(ev)
        if ev.event == "LspProgress" then update_work(ev.data) end
        lualine.refresh({ place = { "statusline" } })
      end,
    })
  end,
}
