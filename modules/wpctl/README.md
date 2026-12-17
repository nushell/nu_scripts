# Wpctl

[Wpctl](https://pipewire.pages.freedesktop.org/wireplumber)

Wpctl's wrapper including completions, documentation,
and makes some subcommands output structured Nushell data.

wpctl is a command-line control tool for WirePlumber, the PipeWire session manager.
It provides an interface to inspect, control, and configure audio 
and video devices, nodes, and their properties within a PipeWire media server.

WirePlumber manages audio and video routing, device configuration, and session policies.
wpctl allows users to interact with these components, change volume levels,
set default devices, inspect object properties, and modify settings.

## Usage

```nu
use modules/wpctl

wpctl list
```
