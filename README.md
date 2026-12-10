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
- Debounce rapid changes and pulse Boolean controls

## Requirements

Q-SYS Designer 9.5 or later.

## Installation

Download or clone this repository into your Q-SYS Lua modules directory. Add it to a design as `Helpers`, then load it with:

```lua
local Helpers = require("Helpers")
```

## Example usage

### TablePrint

Print a table and its nested values. Circular references are marked and skipped.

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

Return the interface names reported by the Core without filtering by IP address:

```lua
Controls.NetworkInterface.Choices = Helpers.GetNicOptions()
```

### GetIP

Get the IP address for a selected network interface:

```lua
local ipAddress = Helpers.GetIP(Controls.NetworkInterface.String)
```

### AddCsvRow

Append strings and numbers to a CSV file under `media/`. Fields with commas,
quotes, or line breaks are escaped automatically. The parent directory must exist.

```lua
Helpers.AddCsvRow("Logs/events.csv", {8, 9, "Lobby, East"})
```

### Debounce

Run a callback with the latest arguments after changes settle. The delay is in seconds.

```lua
local applySearch = Helpers.Debounce(0.3, function(text)
  print("Search:", text)
end)

Controls.Search.EventHandler = function(control)
  applySearch(control.String)
end
```

### Pulse

Set a Boolean control on for a duration in seconds. Calling `Pulse` again on
the same control restarts the countdown.

```lua
Helpers.Pulse(Controls.FeedbackLed, 0.5)
```
