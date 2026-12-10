Functions = {}

-- Print contents of `tbl`, with indentation.
-- `indent` sets the initial level of indentation.
local function printTable(tbl, indent, ancestors)
  ancestors[tbl] = true
  for k, v in pairs(tbl) do
    local formatting = string.rep("  ", indent) .. tostring(k) .. ": "
    if type(v) == "table" then
      if ancestors[v] then
        print(formatting .. "<circular reference>")
      else
        print(formatting)
        printTable(v, indent + 1, ancestors)
      end
    else
      print(formatting .. tostring(v))
    end
  end
  ancestors[tbl] = nil
end

function Functions.TablePrint(tbl, indent)
  printTable(tbl, indent or 0, {})
end

-- makes an array of controls exclusive, so when one turns on the others turn off.
-- does not overwrite existing eventHandlers, but adds to them
function Functions.MakeExclusive(ArrayOfCtrls, optionsTable)
    for i , ctrl in pairs(ArrayOfCtrls) do
      local oldEH = ctrl.EventHandler
      ctrl.EventHandler = function()
        local offPress = not ctrl.Boolean

        -- set all control array off except control that was pressed
        for x,y in pairs(ArrayOfCtrls) do
          y.Boolean = x == i
        end

        if oldEH then oldEH(ctrl) end

        if not optionsTable then return end

        -- look in optionsTable to allow off presses
        if offPress and optionsTable.allowoff then
          ctrl.Boolean = false
        end

        -- run custom function
        if optionsTable.EventHandler then
          optionsTable.EventHandler(ctrl, i)
        end
      end
    end
end

function Functions.SetExclusive(ArrayOfCtrls, i)
  for x,y in pairs(ArrayOfCtrls) do
    y.Boolean = x == i
  end
end

-- will return the index of a given value if found in table t
function Functions.GetIndex(t,value)
    for i , v in pairs(t) do
        if v == value then return i end
    end
end

-- clean way to write to a socket, checking for connection first, and concatenating the EOL, and printing
function Functions.Write(socket, data, EOL)
  print('TX:', data)
  EOL = EOL or ""
  if not socket.IsConnected then print('ERROR - Not Connected') return end

  socket:Write(data..EOL)
end

function Functions.Hide(ctrls, n)
-- hides ctrls where index > variable number
  for i , ctrl in pairs(ctrls) do
    ctrl.IsInvisible = i > n
  end
end

-----------functions for finding available NICs on a Core and returning their IP address---------------------------

function Functions.GetNicOptions()
  local availablePort = {}
  for _, item in pairs(Network.Interfaces()) do
    table.insert(availablePort, item.Interface)
  end
  return availablePort
end

function Functions.GetIP(s) --returns the IP address of a selected Core interface. Example, if you select "LAN B" in your interface dropdown box - it will return you the IP of that NIC
  for index,value in pairs(Network.Interfaces()) do
    if value.Interface == s then
      return value.Address
    end
  end
end

--------------------------functions to write a CSV file---------------------
function Functions.AddCsvRow(filePath, data)
  local path = "media/" .. filePath
  local fields = {}
  for i = 1, #data do
    local value = data[i]
    if type(value) ~= "string" and type(value) ~= "number" then
      error(("Cannot append CSV to %s: field %d must be a string or number"):format(path, i), 2)
    end
    local field = tostring(value)
    if field:find('[,"\r\n]') then
      field = '"' .. field:gsub('"', '""') .. '"'
    end
    fields[i] = field
  end

  local file, openError = io.open(path, "a")
  if not file then
    error("Cannot open " .. path .. ": " .. openError, 2)
  end
  local written, writeError = file:write(table.concat(fields, ",") .. "\n")
  local closed, closeError = file:close()
  if not written then
    error("Cannot write " .. path .. ": " .. writeError, 2)
  end
  if not closed then
    error("Cannot close " .. path .. ": " .. closeError, 2)
  end
end

function Functions.Debounce(delay, callback)
  assert(type(delay) == "number" and delay > 0 and delay < math.huge, "delay must be positive and finite")
  assert(type(callback) == "function", "callback must be a function")
  local pending
  return function(...)
    local args = table.pack(...)
    pending = args
    Timer.CallAfter(function()
      if pending == args then
        pending = nil
        callback(table.unpack(args, 1, args.n))
      end
    end, delay)
  end
end

local pulses = {}

function Functions.Pulse(control, duration)
  assert(type(duration) == "number" and duration > 0 and duration < math.huge, "duration must be positive and finite")
  local pulse = {}
  control.Boolean = true
  pulses[control] = pulse
  Timer.CallAfter(function()
    if pulses[control] == pulse then
      pulses[control] = nil
      control.Boolean = false
    end
  end, duration)
end

return Functions