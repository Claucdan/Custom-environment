-- nwg-displays manages the geometry in hypr/monitors.lua.
-- hypr/scripts/tablet-monitor.sh creates the output on demand.
hl.workspace_rule({
    workspace = "name:tablet",
    monitor = "TAB-S10",
    default = true,
})
