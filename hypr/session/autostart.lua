-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user start udiskie.service")
  hl.exec_cmd("hyprpaper")
  hl.exec_cmd("pgrep -x waybar >/dev/null || waybar")
  hl.exec_cmd("hyprctl setcursor Adwaita 24")
end)
