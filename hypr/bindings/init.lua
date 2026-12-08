return function(workspaces)
  local mainMod = "SUPER"

  require("bindings.general")(mainMod)
  require("bindings.workspaces")(mainMod, workspaces)
  require("bindings.media")
end
