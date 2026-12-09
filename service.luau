--!nonstrict
-- Runs the start/stop commands written by the panel, once, then publishes "result".
local common = require("./common.luau")
local current = noctalia.state.get("command")
local lastSeq = if type(current) == "table" and type(current.seq) == "number" then current.seq else 0

noctalia.state.watch("command", function(cmd)
  if type(cmd) ~= "table" or type(cmd.seq) ~= "number" or cmd.seq <= lastSeq then
    return
  end
  lastSeq = cmd.seq
  if (cmd.verb ~= "start" and cmd.verb ~= "stop") or (cmd.scope ~= "user" and cmd.scope ~= "system") then
    return
  end
  if type(cmd.unit) ~= "string" or cmd.unit == "" then
    return
  end
  local ok = noctalia.runAsync(common.argv(cmd.scope, cmd.verb, cmd.unit), function(r)
    if r.exitCode ~= 0 then
      noctalia.notifyError(noctalia.tr("notify.failed", { verb = cmd.verb, unit = cmd.unit }), noctalia.string.trim(r.stderr))
    end
    noctalia.state.set("result", { unit = cmd.unit, ok = r.exitCode == 0, seq = noctalia.nowMs() })
  end)
  if not ok then
    noctalia.notifyError(noctalia.tr("notify.launch-failed"))
    noctalia.state.set("result", { unit = cmd.unit, ok = false, seq = noctalia.nowMs() })
  end
end)
