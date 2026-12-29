# bloodvessel

Nushell wrapper commands for [BloodVessel](https://github.com/z99wE/BloodVessel) — the native container engine written in Blood that verifies, stores and assembles container images (npm: `bloodvessel`, MIT).

Load it in your Nushell config with:

```nu
use modules/bloodvessel/mod.nu *
```

External dependency: the commands call the `bloodvessel` binary, so install it first (`npm install -g bloodvessel`).
