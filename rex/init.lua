local function bind(key, ...)
  rex.bind("ctrl+a>" .. key, ...)
end

-- Forward the prefix to remote tmux or another terminal program.
bind("ctrl+a", "pane.send_key", { key = "ctrl+a" })
bind("r", "client.config.reload")

-- Tabs correspond to tmux windows.
bind("c", "client.tab.new")
bind(",", "client.tab.rename")
-- Tabs count from 1, matching tmux's base-index 1.
for index = 1, 9 do
  bind(tostring(index), "client.tab.goto", { index = index })
end
-- A titled action appears in the Cmd-Shift-P command palette.
rex.action({
  name = "dotfiles_close_other_tabs",
  title = "Close all other tabs",
  run = function() rex.client.queue("client.tab.close_others") end,
})

-- Rex registers this action's binding as a global shortcut, replacing Ghostty's cmd+`.
rex.bind("cmd+`", "client.quick_terminal.toggle")

-- Leave bare Ctrl-h/j/k/l available to terminal applications and SSH.
bind("\\", "pane.split", { direction = "right" })
bind("shift+\\", "pane.split", { direction = "right" })
bind("-", "pane.split", { direction = "down" })
bind("h", "pane.focus.left")
bind("j", "pane.focus.down")
bind("k", "pane.focus.up")
bind("l", "pane.focus.right")
bind("z", "pane.zoom")

-- Rex has no tmux bind -r, so repeatable keys run once on entry and then
-- enter the nav mode, where the same keys keep working without the prefix.
-- Escape exits the mode and restores normal terminal input. Focus stays out
-- of the mode so plain h/j/k/l always reach the terminal after one move.
rex.mode("nav", { exclusive = true })
local function repeatable(key, title, action, args)
  local name = "dotfiles_nav_" .. key:gsub("%+", "_")
  rex.action({
    name = name,
    title = title .. " (Repeat)",
    run = function()
      rex.client.queue(action, args)
      rex.client.queue("client.mode.enter", { name = "nav" })
    end,
  })
  bind(key, name)
  rex.bind("nav/" .. key, action, args)
end

for _, binding in ipairs({
  { "h", "left" },
  { "j", "down" },
  { "k", "up" },
  { "l", "right" },
}) do
  local key, direction = binding[1], binding[2]
  local label = direction:gsub("^%l", string.upper)
  repeatable("ctrl+" .. key, "Move Pane " .. label, "pane.move." .. direction)
  repeatable("shift+" .. key, "Resize Pane " .. label, "pane.resize", { direction = direction })
end
repeatable("n", "Next Tab", "client.tab.next")
repeatable("shift+n", "Previous Tab", "client.tab.previous")

bind(".", "session.rename")
bind("ctrl+s", "session.switch")
bind("escape", "pane.copy_mode.enter")
bind("p", "pane.paste")
-- Jump between shell prompts in scrollback. This needs the shell to mark its
-- prompts with OSC 133.
bind("[", "client.prompt.previous")
bind("]", "client.prompt.next")

-- Replaces tmux's monitor-activity and visual-activity. Rex tracks the
-- statuses programs report, such as working, blocked, failed and done.
bind("a", "client.sidebar.activity.toggle")
bind("shift+a", "pane.view_activity")

-- Replaces tmux's C-q display-menu with a short list of window-management
-- actions. Rex's palette can't be filtered, so this is a separate picker; the
-- full palette stays on Cmd-Shift-P. Titles match Rex's own action titles,
-- except the tab-style toggle: Rex calls it "Toggle Toolbar Layout", which
-- doesn't say that it moves the tabs between the top and the left sidebar.
local menu_items = {
  { id = "session.new", title = "New Session" },
  { id = "session.rename", title = "Rename Session" },
  { id = "session.close", title = "Close Session" },
  { id = "session.undo_close", title = "Undo Close" },
  { id = "client.tab.rename", title = "Rename Tab" },
  { id = "client.tab.close", title = "Close Tab" },
  { id = "client.tab.move.forward", title = "Move Tab Forward" },
  { id = "client.tab.move.backward", title = "Move Tab Backward" },
  { id = "client.tab.move_to_next_session", title = "Move Tab to Next Session" },
  { id = "client.tab.move_to_previous_session", title = "Move Tab to Previous Session" },
  { id = "client.tab_style.toggle", title = "Toggle Tabs Top/Left" },
  { id = "pane.move_to_new_tab", title = "Move Pane to New Tab" },
  { id = "pane.move_to_tab", title = "Move Pane to Tab…" },
  { id = "pane.close", title = "Close Pane" },
  { id = "pane.balance", title = "Balance Splits" },
}
-- Queued renames start after the picker closes, which dismisses their inline
-- editors, so the menu asks for the new name in the palette instead.
local renames = {
  ["session.rename"] = function(view)
    return "Rename Session", view.label, "session.set_label", {}
  end,
  ["client.tab.rename"] = function(view)
    for _, window in ipairs(view.windows) do
      if window.window_id == view.active_window_id then
        return "Rename Tab", window.label, "session.set_window_label", { window_id = window.window_id }
      end
    end
  end,
}
rex.action({
  name = "dotfiles_menu",
  title = "Dotfiles menu",
  run = function(ctx)
    local choice = rex.ui.pick({ title = "Menu", items = menu_items })
    if not renames[choice] then
      if choice then rex.client.queue(choice) end
      return
    end
    local view = rex.call("session.view", { session_id = ctx.session_id })
    local title, current, method, args = renames[choice](view)
    if not method then return end
    local name = rex.ui.input({ title = title, value = current })
    if name and name ~= "" then
      args.session_id = ctx.session_id
      args.label = name
      rex.call(method, args)
    end
  end,
})
bind("ctrl+q", "dotfiles_menu")

-- Backtick opens a floating pane, then hides and shows it. Tilde floats the
-- focused pane.
rex.action({
  name = "dotfiles_toggle_floating",
  title = "Toggle floating panes",
  run = function(ctx)
    local view = rex.call("session.view", { session_id = ctx.session_id })
    for _, window in ipairs(view.windows) do
      if window.window_id == view.active_window_id then
        -- The first layer is the tiled layout. Any others are floating panes.
        -- Rex's minimize action also restores them when they're hidden.
        local has_floating = #window.layers > 1
        rex.client.queue(has_floating and "pane.minimize_all_floating" or "pane.new_floating")
      end
    end
  end,
})
bind("`", "dotfiles_toggle_floating")
bind("shift+`", "pane.float")

-- rex.set can't change app appearance, so apply the macOS preferences on each
-- load instead of relying on rex-install.sh. Rex reads them when it launches.
local osascript = io.open("/usr/bin/osascript", "r")
if osascript then
  osascript:close()
  local preferences_script = os.getenv("HOME") .. "/dotfiles/rex/macos-preferences.js"
  assert(rex.exec.start({ "/usr/bin/osascript", "-l", "JavaScript", preferences_script }, { detach = true }))
end

local main_script = os.getenv("HOME") .. "/dotfiles/rex/ensure-main.lua"
rex.action({
  name = "dotfiles_ensure_main",
  title = "Put this host's main session first",
  run = function() dofile(main_script) end,
})
-- Finder may launch Rex without its bundled CLI on PATH.
local bundled_cli_dir = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS"
assert(rex.exec.start({ "rex", "--autostart=false", "do", "--all", main_script, "watch=true" }, {
  detach = true,
  env = { PATH = (os.getenv("PATH") or "/usr/bin:/bin") .. ":" .. bundled_cli_dir },
}))
