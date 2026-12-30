noctalia.setUpdateInterval(500)

local shown = nil

function update()
  local player = noctalia.mediaPlayer()
  local playing = player ~= nil and player.status == "Playing" and player.title ~= ""
  barWidget.setVisible(playing)
  if not playing then
    shown = nil
    return
  end

  local artist = table.concat(player.artists, ", ")
  local track = artist .. "\n" .. player.title
  if track == shown then
    return
  end
  shown = track

  local children = { ui.glyph({ name = noctalia.getConfig("glyph") }) }
  if artist ~= "" then
    table.insert(children, ui.label({ text = artist .. " -", maxWidth = 250, maxLines = 1 }))
  end
  -- An alias from config/fontconfig, as labels have no italic option
  table.insert(children, ui.label({ text = player.title, fontFamily = "Noto Sans Mono Italic", maxWidth = 450, maxLines = 1 }))

  barWidget.render(ui.row({ gap = 5, align = "center" }, children))
  barWidget.setTooltip(player.album)
end
