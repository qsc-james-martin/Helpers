# Helpers

A collection of Lua helpers for Q-SYS Designer.

## Included

- Print nested tables
- Make and set exclusive control arrays
- Find values in tables
- Write to sockets with optional EOL
- Hide controls by index
- Get available Core network interfaces and IP addresses
- Append rows to CSV files

## Requirements

Q-SYS Designer 9.5 or later.

## Installation

Download or clone this repository into your Q-SYS Lua modules directory. Add it to a design as `Helpers`, then load it with:

```lua
local Helpers = require("Helpers")
```

## Example usage

### TablePrint

Print a table and its nested values:

```lua
Helpers.TablePrint({
  name = "Conference Room",
  inputs = { "HDMI", "USB-C" }
})
```

### MakeExclusive

Make a control array behave like a mutually exclusive set:

```lua
Helpers.MakeExclusive(Controls.PresetButtons, {
  allowoff = true,
  EventHandler = function(control, index)
    print("Selected preset:", index)
  end
})
```

### SetExclusive

Change the active control from code:

```lua
Helpers.SetExclusive(Controls.PresetButtons, 2)
```

### GetIndex

Find the key or array index for a value:

```lua
local index = Helpers.GetIndex({ "HDMI", "USB-C", "Network" }, "USB-C")
-- 2
```

### Write

Write to a socket and append an end-of-line sequence:

```lua
Helpers.Write(TcpSocket, "Hello", "\r\n")
```

If `EOL` is omitted, no end-of-line sequence is added.

### Hide

Hide controls at indexes greater than a specified value:

```lua
Helpers.Hide(Controls.OutputButtons, 4)
```

### GetNicOptions

Return the names of Core network interfaces with valid addresses:

```lua
Controls.NetworkInterface.Choices = Helpers.GetNicOptions()
```

### GetIP

Get the IP address for a selected network interface:

```lua
local ipAddress = Helpers.GetIP(Controls.NetworkInterface.String)
```

### AddCsvRow

Append a row to a CSV file under the media directory:

```lua
Helpers.AddCsvRow("Logs/events.csv", {8, 9, "Started"})
```
