# Generated completions

`generator/` holds `generate completions`, which writes `extern` definitions, with completions,
for an external command from what other tools already know about it: a carapace spec, a fish or
zsh completion script, a man page, or the command's own `--help` text.

```nushell
use custom-completions/auto-generate/generator *

# Every source it finds, merged, for git.
generate completions git --source all | save git-completions.nu

# One subcommand, from its own --help.
generate completions 'cargo build' --source help

# Help text piped in, for a tool that isn't installed here.
^tool --help | generate completions tool --source help
```

`help generate completions` says how each source is read, which subcommands the help source runs,
and how the module it writes is loaded. Save it in a directory of
`$env.config.completions.modules` to have it loaded the first time a line names the command.

What it writes is for your own machine, and a start for writing a module: nothing generated is
checked in here, and no module here uses one. Examples are another matter: `toolkit examples
update` keeps those of tldr, cheat.sh and navi in the modules.

Its tests run with `nu custom-completions/auto-generate/generator/tests.nu`.
