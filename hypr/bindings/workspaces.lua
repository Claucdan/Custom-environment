return function(mainMod, workspaces)
  -- Step through workspaces on the primary monitor.
  hl.bind("ALT + H", function() workspaces.step(-1) end)
  hl.bind("ALT + L", function() workspaces.step(1) end)

  -- Select a visible workspace number, or move the active window to it.
  for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, function() workspaces.select(i) end)
    hl.bind(mainMod .. " + SHIFT + " .. key, function() workspaces.select(i, true) end)
  end

  -- Example special workspace (scratchpad)
  hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
  hl.bind(mainMod .. " + SHIFT + ALT + S", hl.dsp.window.move({ workspace = "special:magic" }))

  -- Scroll through the same list with mainMod + scroll.
  hl.bind(mainMod .. " + mouse_down", function() workspaces.step(1) end)
  hl.bind(mainMod .. " + mouse_up", function() workspaces.step(-1) end)
end
