-- Programs started once when Hyprland launches

function autostart()
  hl.exec_cmd("hyprpm reload") -- loads hyprpm plugins (Big Mouse)
  hl.exec_cmd("awww-daemon")
  hl.exec_cmd("qs -n")
end

hl.on("hyprland.start", autostart)
