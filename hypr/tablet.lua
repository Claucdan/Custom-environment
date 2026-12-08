-- Monitor geometry is managed by nwg-displays in monitors.lua.
-- The output is created on demand by scripts/tablet-monitor.sh.
hl.workspace_rule({
    workspace = "name:tablet",
    monitor = "TAB-S10",
    default = true,
})
