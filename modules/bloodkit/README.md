# bloodkit

Nushell wrapper commands for [BloodKit](https://github.com/z99wE/BloodKit) — the CLI/GitHub Action that packages Blood code as WebAssembly npm modules with JS/TS bindings, ABI compatibility checks, and CI release validation (npm: `@viktosou/bloodkit`, MIT).

Load it in your Nushell config with:

```nu
use modules/bloodkit/mod.nu *
```

External dependency: the commands call `npx -y @viktosou/bloodkit ...`, so no separate install is needed — `npx` fetches the package on first use (Node.js required).
