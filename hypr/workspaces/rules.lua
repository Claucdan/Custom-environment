local monitors = require("monitors.roles")

-- Keep all regular workspaces on the primary monitor. Hyprland requires each
-- enabled monitor to have an active workspace, so the secondary monitor gets
-- a dedicated named workspace.
hl.workspace_rule({
  workspace = "1",
  monitor = monitors.primary,
  default = true,
})

hl.workspace_rule({
  workspace = "name:secondary",
  monitor = monitors.secondary,
  persistent = true,
  default = true,
})
