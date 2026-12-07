-- Zellij-style Ctrl+A controls. Other Rex shortcuts remain available outside
-- these modes. Escape cancels the current mode.
for _, mode in ipairs({ "normal", "pane", "tab", "resize", "move" }) do
  rex.mode(mode, { exclusive = true })
  rex.bind(mode .. "/enter", "client.mode.exit_all")
  rex.bind(mode .. "/ctrl+g", "client.mode.exit_all")
  rex.bind(mode .. "/escape", "client.mode.exit_all")
end
rex.bind("ctrl+a", "client.mode.enter", { name = "normal" })
rex.bind("alt+x", "pane.close")
rex.bind("alt+/", "pane.split", { direction = "right" })
rex.bind("alt+-", "pane.split", { direction = "down" })
rex.bind("alt+up", "client.prompt.previous")
rex.bind("alt+down", "client.prompt.next")

-- Exit command mode before actions that return Zellij to its locked mode.
local function finish(name, title, action, args)
  rex.action {
    name = name, title = title,
    run = function()
      rex.client.queue("client.mode.exit_all")
      rex.client.queue(action, args or {})
    end,
  }
end
for name, spec in pairs({
  split_down = { "Split pane down", "pane.split", { direction = "down" } },
  split_right = { "Split pane right", "pane.split", { direction = "right" } },
  split_auto = { "Split pane automatically", "pane.split", { direction = "auto" } },
  close_pane = { "Close pane", "pane.close" },
  zoom_pane = { "Zoom pane", "pane.zoom" },
  float_pane = { "Toggle floating pane", "pane.float" },
  rename_pane = { "Rename pane", "pane.rename" },
  new_tab = { "New tab", "client.tab.new" },
  close_tab = { "Close tab", "client.tab.close" },
  rename_tab = { "Rename tab", "client.tab.rename" },
  pane_to_tab = { "Move pane to new tab", "pane.move_to_new_tab" },
  choose_tab = { "Move pane to tab", "pane.move_to_tab" },
  switch_session = { "Switch session", "session.switch" },
  copy_mode = { "Enter copy mode", "pane.copy_mode.enter" },
  undo_close = { "Undo close", "session.undo_close" },
  toggle_activity = { "Toggle activity", "client.sidebar.activity.toggle" },
  go_to_anything = { "Go to anything", "pane.go_to" },
}) do finish(name, spec[1], spec[2], spec[3]) end

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  finish("focus_" .. direction, "Focus pane " .. direction, "pane.focus", { direction = direction, wrap = false })
  rex.bind("normal/" .. key, "focus_" .. direction)
  rex.bind("alt+" .. key, "pane.focus", { direction = direction, wrap = false })
  rex.bind("alt+shift+" .. key, "pane.move", { direction = direction })
  for _, binding in ipairs({ key, direction }) do
    rex.bind("pane/" .. binding, "pane.focus", { direction = direction, wrap = false })
    rex.bind("move/" .. binding, "pane.move", { direction = direction })
    rex.bind("resize/" .. binding, "pane.resize", { direction = direction })
  end
end
for i = 1, 9 do
  finish("tab_" .. i, "Go to tab " .. i, "client.tab.goto", { index = i })
  rex.bind("tab/" .. i, "tab_" .. i)
  rex.bind("alt+" .. i, "client.tab.goto", { index = i })
end
for key, mode in pairs({ p = "pane", t = "tab", r = "resize", m = "move" }) do
  rex.bind("normal/" .. key, "client.mode.enter", { name = mode })
end
for _, mode in ipairs({ "normal", "pane" }) do
  rex.bind(mode .. "/-", "split_down")
  rex.bind(mode .. "/\\", "split_right")
  rex.bind(mode .. "/x", "close_pane")
end
rex.bind("pane/d", "split_down")
rex.bind("pane/n", "split_auto")
rex.bind("pane/f", "zoom_pane")
rex.bind("pane/e", "float_pane")
rex.bind("pane/c", "rename_pane")
rex.bind("pane/r", "rename_pane")
rex.bind("pane/tab", "pane.focus_next")
rex.bind("pane/t", "choose_tab")
rex.bind("tab/n", "new_tab")
rex.bind("tab/x", "close_tab")
rex.bind("tab/r", "rename_tab")
rex.bind("tab/b", "pane_to_tab")
for _, key in ipairs({ "h", "k", "left", "up" }) do rex.bind("tab/" .. key, "client.tab.previous") end
for _, key in ipairs({ "j", "l", "right", "down" }) do rex.bind("tab/" .. key, "client.tab.next") end
rex.bind("normal/w", "switch_session")
rex.bind("normal/s", "copy_mode")
rex.bind("normal/u", "undo_close")
rex.bind("normal/a", "toggle_activity")
rex.bind("normal/g", "go_to_anything")
