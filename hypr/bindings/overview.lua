local pluginPath = "/etc/hypr/plugins/libhyprspace.so"
local library = io.open(pluginPath, "rb")
if not library then
  return
end
library:close()

hl.plugin.load(pluginPath)

-- Hyprland reloads the config after registering the plugin's options.
if hl.plugin.overview then
  hl.config({
    plugin = {
      overview = {
        -- Overlay the previews without resizing the active workspace.
        affectStrut = 0,
        -- The dynamic workspaces module already provides a real empty workspace.
        showNewWorkspace = 0,
        showEmptyWorkspace = 0,
      },
    },
  })
end

local monitors = require("monitors.roles")
hl.bind("SUPER + U", function()
  local monitor = hl.get_monitor_at_cursor()
  if monitor and monitor.name == monitors.primary and hl.plugin.overview then
    hl.plugin.overview.toggle()
  end
end, { release = true, description = "Toggle workspace overview" })
