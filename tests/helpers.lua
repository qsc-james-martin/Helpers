local Helpers = dofile("init.lua")

local queue = {}
local now = 0
Timer = {
  CallAfter = function(callback, delay)
    queue[#queue + 1] = { at = now + delay, callback = callback }
  end
}

local function advanceTo(time)
  while true do
    local nextIndex
    for i, timer in ipairs(queue) do
      if timer.at <= time and (not nextIndex or timer.at < queue[nextIndex].at) then
        nextIndex = i
      end
    end
    if not nextIndex then break end
    local timer = table.remove(queue, nextIndex)
    now = timer.at
    timer.callback()
  end
  now = time
end

local calls = {}
local run = Helpers.Debounce(2, function(...)
  calls[#calls + 1] = table.pack(...)
end)
run("old")
advanceTo(1)
run("latest", nil, 42, nil)
advanceTo(2)
assert(#calls == 0)
advanceTo(3)
assert(#calls == 1 and calls[1].n == 4 and calls[1][1] == "latest" and calls[1][3] == 42)
run("new burst")
advanceTo(5)
assert(#calls == 2 and calls[2][1] == "new burst")

local a, b = {}, {}
Helpers.Pulse(a, 2)
advanceTo(6)
Helpers.Pulse(a, 3)
Helpers.Pulse(b, 2)
advanceTo(7)
assert(a.Boolean and b.Boolean)
advanceTo(8)
assert(a.Boolean and not b.Boolean)
advanceTo(9)
assert(not a.Boolean)

local function expectError(fn, message)
  local ok, err = pcall(fn)
  assert(not ok and err:find(message, 1, true), tostring(err))
end

expectError(function() Helpers.Debounce(math.huge, function() end) end, "delay must be positive")
expectError(function() Helpers.Pulse(a, -1) end, "duration must be positive")

local originalPrint = print
local lines = {}
print = function(line) lines[#lines + 1] = line end
local shared = { value = true }
local root = { a = shared, b = shared }
shared.parent = root
Helpers.TablePrint(root)
print = originalPrint
local values, cycles = 0, 0
for _, line in ipairs(lines) do
  if line == "  value: true" then values = values + 1 end
  if line == "  parent: <circular reference>" then cycles = cycles + 1 end
end
assert(values == 2 and cycles == 2)

local originalOpen = io.open
local row, closed
io.open = function(path, mode)
  assert(path == "media/events.csv" and mode == "a")
  return {
    write = function(_, text) row = text; return true end,
    close = function() closed = true; return true end
  }
end
Helpers.AddCsvRow("events.csv", { 8, "Lobby, East", 'say "hi"', "line\r\nbreak", "" })
assert(row == '8,"Lobby, East","say ""hi""","line\r\nbreak",\n' and closed)

io.open = function() return nil, "missing directory" end
expectError(function() Helpers.AddCsvRow("Logs/events.csv", {}) end, "Cannot open media/Logs/events.csv")

closed = false
io.open = function()
  return {
    write = function() return nil, "disk full" end,
    close = function() closed = true; return true end
  }
end
expectError(function() Helpers.AddCsvRow("events.csv", { 8 }) end, "Cannot write media/events.csv: disk full")
assert(closed)

io.open = function()
  return {
    write = function() return true end,
    close = function() return nil, "disk full" end
  }
end
expectError(function() Helpers.AddCsvRow("events.csv", { 8 }) end, "Cannot close media/events.csv: disk full")
io.open = originalOpen

print("Helpers tests passed")
