return function(mainMod)
  local terminal = "kitty"
  local appsmenu = "wofi --show drun"

  -- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
  hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
  hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(appsmenu))
  hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("pgrep -x hyprlock >/dev/null || hyprlock"))
  hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
  local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
  -- closeWindowBind:set_enabled(false)
  hl.bind(mainMod .. " + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
  hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
  hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
  hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

  -- Move focus with mainMod + arrow keys
  hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
  hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
  hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
  hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

  -- Move/resize windows with mainMod + LMB/RMB and dragging
  hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
  hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
end
