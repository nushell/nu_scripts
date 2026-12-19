# Bun completions

Import the module in Nushell from the root of `nu_scripts`.

```nu
use custom-completions/bun/bun-completions.nu *
```

In a project directory, type `bun run ` and press Tab to see the scripts from
the current `package.json` and their commands. Completion reads the manifest
without running Bun or any project scripts.
