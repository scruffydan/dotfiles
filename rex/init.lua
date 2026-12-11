local function bind(key, ...)
  rex.bind("ctrl+a>" .. key, ...)
end

-- Forward the prefix to remote tmux or another terminal program.
bind("ctrl+a", "pane.send_key", { key = "ctrl+a" })
bind("r", "client.config.reload")

-- Tabs correspond to tmux windows.
bind("c", "client.tab.new")
bind("n", "client.tab.next")
bind("shift+n", "client.tab.previous")
bind(",", "client.tab.rename")
-- Tabs count from 1, matching tmux's base-index 1.
for index = 1, 9 do
  bind(tostring(index), "client.tab.goto", { index = index })
end
-- A titled action appears in the Ctrl-q palette.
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

-- Resize once on entry, then keep resizing without repeating the prefix.
-- Escape exits the mode and restores normal terminal input.
rex.mode("resize", { exclusive = true })
for _, binding in ipairs({
  { "h", "left" },
  { "j", "down" },
  { "k", "up" },
  { "l", "right" },
}) do
  local key, direction = binding[1], binding[2]
  bind("ctrl+" .. key, "pane.move." .. direction)
  local action = "dotfiles_resize_" .. direction
  rex.action({
    name = action,
    title = "Start pane resize " .. direction,
    run = function()
      rex.client.queue("pane.resize", { direction = direction })
      rex.client.queue("client.mode.enter", { name = "resize" })
    end,
  })
  bind("shift+" .. key, action)
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = direction })
end

bind(".", "session.rename")
bind("ctrl+s", "session.switch")
bind("ctrl+q", "client.palette.toggle")
bind("escape", "pane.copy_mode.enter")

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
  title = "Ensure main is the first session",
  run = function() dofile(main_script) end,
})
-- Finder may launch Rex without its bundled CLI on PATH.
local bundled_cli_dir = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS"
assert(rex.exec.start({ "rex", "--autostart=false", "do", "--all", main_script, "watch=true" }, {
  detach = true,
  env = { PATH = (os.getenv("PATH") or "/usr/bin:/bin") .. ":" .. bundled_cli_dir },
}))
