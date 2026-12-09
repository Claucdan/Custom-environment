local function cycle(offset)
  local windows = {}
  for _, window in ipairs(hl.get_windows()) do
    local workspace = window.workspace
    if window.accepts_input and not window.hidden and workspace and (not workspace.special or workspace.visible) then
      windows[#windows + 1] = window
    end
  end
  if #windows == 0 then
    return
  end

  table.sort(windows, function(left, right) return left.stable_id < right.stable_id end)
  local active = hl.get_active_window()
  local target = offset > 0 and windows[1] or windows[#windows]
  for index, window in ipairs(windows) do
    if active and window.stable_id == active.stable_id then
      target = windows[(index - 1 + offset) % #windows + 1]
      break
    end
  end
  if not active or target.stable_id ~= active.stable_id then
    hl.dispatch(hl.dsp.focus({ window = target }))
  end
end

return function(mainMod)
  hl.bind(mainMod .. " + Tab", function() cycle(1) end, { description = "Focus next window across workspaces" })
  hl.bind(mainMod .. " + SHIFT + Tab", function() cycle(-1) end,
    { description = "Focus previous window across workspaces" })
end
