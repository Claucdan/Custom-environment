local monitors = require("monitors.roles")

hl.config({
  input = {
    kb_layout    = "us,ru",
    kb_variant   = "",
    kb_model     = "",
    kb_options   = "grp:ctrl_space_toggle",
    kb_rules     = "",

    follow_mouse = 1,

    sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.

    touchpad     = {
      natural_scroll = false,
    },

    tablet       = {
      output = monitors.primary,
    },
  },
})
