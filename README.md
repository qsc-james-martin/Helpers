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
