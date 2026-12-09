--!nonstrict
local common = require("./common.luau")
local states = {} -- "scope:unit" -> ActiveState
local resolved = {}
local busy = {}   -- "scope:unit" -> true while an action runs

local function key(u)
  return u.scope .. ":" .. u.unit
end

local render

local function act(u, verb)
  busy[key(u)] = true
  render()
  noctalia.state.set("command", { verb = verb, unit = u.unit, scope = u.scope, seq = noctalia.nowMs() })
end

render = function()
  local rows = {}
  for _, u in resolved do
    local st = states[key(u)] or "unknown"
    local running = common.isRunning(st)
    local isBusy = busy[key(u)] == true
    local glyph, color = "circle", "on_surface_variant"
    if running then
      glyph, color = "circle-filled", "primary"
    elseif st == "failed" or st == "not-found" then
      glyph, color = "circle-x", "error"
    end
    table.insert(rows, ui.row({ gap = 8, align = "center" }, {
      ui.glyph({ name = glyph, color = color }),
      ui.column({ gap = 0, flexGrow = 1 }, {
        ui.label({ text = common.shortName(u.unit), fontSize = 13, maxLines = 1 }),
        ui.label({ text = u.scope .. " · " .. (if isBusy then "…" else st), fontSize = 10, color = "on_surface_variant" }),
      }),
      ui.button({
        text = noctalia.tr(if running then "panel.stop" else "panel.start"),
        glyph = if running then "player-stop" else "player-play",
        variant = if running then "destructive" else "primary",
        enabled = not isBusy and st ~= "not-found" and st ~= "unknown",
        onClick = function()
          act(u, if running then "stop" else "start")
        end,
      }),
    }))
  end
  if #rows == 0 then
    table.insert(rows, ui.label({ text = noctalia.tr("panel.empty"), color = "on_surface_variant" }))
  end
  panel.render(ui.scroll({ gap = 10, flexGrow = 1 }, rows))
end

local function refresh()
  common.resolve(function(list)
    resolved = list
    render()
    for _, u in list do
      common.query(u.scope, u.unit, function(st)
        states[key(u)] = st
        render()
      end)
    end
  end)
end

function onOpen(_ctx)
  busy = {}
  render()
  refresh()
end

noctalia.state.watch("result", function(r)
  if type(r) == "table" then
    for k in busy do
      if string.sub(k, -#r.unit) == r.unit then
        busy[k] = nil
      end
    end
    refresh()
  end
end)
