function tui_toggle(name, cmd)
  if #hl.get_windows({ class = "tui." .. name }) > 0 then
    hl.dispatch(hl.dsp.workspace.toggle_special(name))
  else
    hl.exec_cmd("ghostty --class=tui." .. name .. " -e " .. cmd, { workspace = "special:" .. name })
  end
end

-- Hide whichever special workspace is showing.
hl.bind("SUPER + Escape", function()
  local ws = hl.get_active_special_workspace()
  if ws then
    hl.dispatch(hl.dsp.workspace.toggle_special((ws.name:gsub("^special:", ""))))
  end
end)
