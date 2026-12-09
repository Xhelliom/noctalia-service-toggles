--!nonstrict
local M = {}
M.PANEL_ID = "xhelliom/service-toggles:list"

-- "user:foo.service" / "system:foo.service" / "foo.service" -> { scope, unit }
function M.units()
  local out = {}
  local cfg = noctalia.getConfig("units")
  if type(cfg) ~= "table" then
    return out
  end
  for _, raw in cfg do
    local s = noctalia.string.trim(tostring(raw))
    local scope, unit = string.match(s, "^(%a+):(.+)$")
    if scope ~= "user" and scope ~= "system" then
      scope, unit = "system", s
    end
    if unit ~= "" then
      table.insert(out, { scope = scope, unit = unit })
    end
  end
  return out
end

-- Expands glob entries (e.g. "system:actions.runner.*") against installed unit files.
-- onDone(list) receives plain { scope, unit } entries, de-duplicated, order kept.
function M.resolve(onDone)
  local entries, out, seen, pending = M.units(), {}, {}, 0
  local slots = {}
  local function finish()
    for _, slot in slots do
      for _, u in slot do
        local k = u.scope .. ":" .. u.unit
        if not seen[k] then
          seen[k] = true
          table.insert(out, u)
        end
      end
    end
    onDone(out)
  end
  for i, e in entries do
    if string.find(e.unit, "[%*%?%[]") then
      pending += 1
      slots[i] = {}
      local argv = { "systemctl" }
      if e.scope == "user" then
        table.insert(argv, "--user")
      end
      for _, a in { "list-unit-files", "--no-legend", "--plain", "--type=service", e.unit } do
        table.insert(argv, a)
      end
      local ok = noctalia.runAsync(argv, function(r)
        for line in string.gmatch(r.stdout, "[^\n]+") do
          local name = string.match(line, "^(%S+)")
          if name then
            table.insert(slots[i], { scope = e.scope, unit = name })
          end
        end
        pending -= 1
        if pending == 0 then
          finish()
        end
      end, 5000)
      if not ok then
        pending -= 1
      end
    else
      slots[i] = { e }
    end
  end
  if pending == 0 then
    finish()
  end
end

function M.argv(scope, ...)
  local argv = {}
  if scope == "system" then
    local w = noctalia.getConfig("system_wrapper")
    if type(w) == "string" then
      for word in string.gmatch(w, "%S+") do
        table.insert(argv, word)
      end
    end
  end
  table.insert(argv, "systemctl")
  if scope == "user" then
    table.insert(argv, "--user")
  end
  for _, a in { ... } do
    table.insert(argv, a)
  end
  return argv
end

function M.isRunning(active)
  return active == "active" or active == "activating" or active == "reloading"
end

-- onResult(active) with the ActiveState string, "not-found" or "unknown"
function M.query(scope, unit, onResult)
  local argv = { "systemctl" }
  if scope == "user" then
    table.insert(argv, "--user")
  end
  for _, a in { "show", "--property=LoadState,ActiveState", "--", unit } do
    table.insert(argv, a)
  end
  return noctalia.runAsync(argv, function(r)
    if r.exitCode ~= 0 then
      onResult("unknown")
      return
    end
    local p = {}
    for k, v in string.gmatch(r.stdout, "(%w+)=([^\n]*)") do
      p[k] = v
    end
    onResult(if p.LoadState == "not-found" then "not-found" else (p.ActiveState or "unknown"))
  end, 5000)
end

function M.shortName(unit)
  return (string.gsub(unit, "%.service$", ""))
end

return M
