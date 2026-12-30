noctalia.setUpdateInterval(1000)

function update()
  barWidget.setGlyph(noctalia.getConfig("glyph"))
  barWidget.setText(noctalia.formatTime(noctalia.getConfig("format")))
  barWidget.setTooltip(noctalia.formatTime(noctalia.getConfig("tooltip_format")))
end
