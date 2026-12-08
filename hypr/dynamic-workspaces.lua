return function(primaryMonitor)
  local spareId
  local pending = false

  local function primaryWorkspaces()
    local workspaces = {}
    for _, workspace in ipairs(hl.get_workspaces()) do
      local monitor = workspace.monitor
      if workspace.id > 0 and monitor and monitor.name == primaryMonitor then
        workspaces[#workspaces + 1] = workspace
      end
    end
    table.sort(workspaces, function(left, right) return left.id < right.id end)
    return workspaces
  end

  local function focus(id)
    hl.dispatch(hl.dsp.focus({ workspace = id }))
  end

  local function availableWorkspaces(workspaces, activeId)
    local available = {}
    for _, workspace in ipairs(workspaces) do
      if workspace.windows > 0 or workspace.id == spareId or workspace.id == activeId then
        available[#available + 1] = workspace
      end
    end
    return available
  end

  local function update()
    if not hl.get_monitor(primaryMonitor) then
      return
    end

    local workspaces = primaryWorkspaces()
    local active = hl.get_active_workspace(primaryMonitor)
    local lastOccupied = 0
    for _, workspace in ipairs(workspaces) do
      if workspace.windows > 0 then
        lastOccupied = workspace.id
      end
    end

    -- Reuse the active workspace as the spare when it is already at the end.
    local spare
    if active and active.id > lastOccupied and active.windows == 0 then
      spare = active.id
    else
      for _, workspace in ipairs(workspaces) do
        if workspace.id > lastOccupied then
          spare = workspace.id
          break
        end
      end
    end
    if not spare then
      spare = lastOccupied + 1
      while hl.get_workspace(spare) do
        spare = spare + 1
      end
    end

    if spareId ~= spare then
      if spareId then
        hl.workspace_rule({ workspace = tostring(spareId), persistent = false })
      end
      hl.workspace_rule({ workspace = tostring(spare), monitor = primaryMonitor, persistent = true })
      spareId = spare
    end

    local activeId = active and active.id
    local focused = hl.get_active_monitor()
    if activeId and activeId > 0 and activeId ~= spare and active.windows == 0
        and focused and focused.name == primaryMonitor
        and not hl.get_active_special_workspace(primaryMonitor) then
      for _, workspace in ipairs(workspaces) do
        if workspace.id > activeId and workspace.windows > 0 then
          focus(workspace.id)
          activeId = workspace.id
          break
        end
      end
    end

    -- Hyprland 0.55 can rename a workspace while keeping its ID and layout.
    -- The displayed number is its position in the list of available workspaces.
    for position, workspace in ipairs(availableWorkspaces(workspaces, activeId)) do
      local name = tostring(position)
      if workspace.name ~= name then
        hl.dispatch(hl.dsp.workspace.rename({ workspace = workspace.id, name = name }))
      end
    end
  end

  local function scheduleUpdate()
    if pending or not hl.get_monitor(primaryMonitor) then
      return
    end
    pending = true
    -- Read window counts after Hyprland finishes processing the event.
    hl.timer(function()
      pending = false
      update()
    end, { timeout = 1, type = "oneshot" })
  end

  for _, event in ipairs({
    "hyprland.start", "config.reloaded", "monitor.added", "monitor.focused",
    "workspace.active", "workspace.created", "workspace.move_to_monitor",
    "window.active", "window.open", "window.close", "window.move_to_workspace",
  }) do
    hl.on(event, scheduleUpdate)
  end

  return {
    step = function(offset)
      local active = hl.get_active_workspace(primaryMonitor)
      if not active then
        return
      end
      local available = availableWorkspaces(primaryWorkspaces(), active.id)
      for position, workspace in ipairs(available) do
        if workspace.id == active.id then
          local target = available[position + offset]
          if target then
            focus(target.id)
          end
          return
        end
      end
    end,
    select = function(position, moveWindow)
      local active = hl.get_active_workspace(primaryMonitor)
      local target = availableWorkspaces(primaryWorkspaces(), active and active.id)[position]
      if target then
        if moveWindow then
          hl.dispatch(hl.dsp.window.move({ workspace = target.id }))
        else
          focus(target.id)
        end
      end
    end,
  }
end
