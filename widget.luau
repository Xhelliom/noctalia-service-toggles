--!nonstrict
local common = require("./common.luau")
barWidget.setGlyph("settings-automation")
barWidget.setTooltip(noctalia.tr("widget.tooltip"))
function onClick()
  noctalia.togglePanel(common.PANEL_ID)
end
