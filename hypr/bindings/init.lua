return function(workspaces)
  local mainMod = "SUPER"

  require("bindings.general")(mainMod)
  require("bindings.window-cycle")(mainMod)
  require("bindings.workspaces")(mainMod, workspaces)
  require("bindings.overview")
  require("bindings.media")
end
