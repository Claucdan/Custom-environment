-- nwg-displays writes the monitor geometry to monitors.lua.
require("monitors")
require("workspaces.tablet")

require("session.autostart")
require("session.environment")

require("appearance.style")
require("appearance.animations")

require("workspaces.rules")
local monitors = require("monitors.roles")
local workspaces = require("workspaces.dynamic")(monitors.primary)

require("windows.smart-gaps")
require("windows.layouts")
require("appearance.fallback-wallpaper")

require("input.settings")
require("input.gestures")
require("input.devices")

require("bindings")(workspaces)
require("windows.rules")
