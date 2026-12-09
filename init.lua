Functions = {}

-- Print contents of `tbl`, with indentation.
-- `indent` sets the initial level of indentation.
function Functions.TablePrint (tbl, indent)
    if not indent then indent = 0 end
    for k, v in pairs(tbl) do
      local formatting = string.rep("  ", indent) .. tostring(k) .. ": "
      if type(v) == "table" then
        print(formatting)
        Functions.TablePrint(v, indent+1)
      elseif type(v) == 'boolean' then
        print(formatting .. tostring(v))
      else
        print(formatting .. tostring(v))
      end
    end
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

function Functions.GetNicOptions() --this function looks through the Cores network interfaces - if a Core has a valid IP address then it will return that NIC as an option to be used in a dropdown list
  local availablePort = {}
  for subtbl,item in pairs(Network.Interfaces()) do
    if subtbl then --checks valid IP of Cores NICs
      table.insert(availablePort, item.Interface) --inserts the interface into the table for using in a dropdown box
    end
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
  -- Open the CSV file in append mode
  local file = io.open('media/'.. filePath, "a")

  -- Convert the data table to a string and append it to the file
  file:write(table.concat(data, ",") .. "\n")

  -- Close the file
  file:close()
end

--eg AddCsvRow('Audio/test.csv', {7,8,9,0})

return Functions