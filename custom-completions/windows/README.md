# windows completions

Completions for [Windows](https://www.microsoft.com/en-gb/windows)

## Usage

```nushell
use  windows-completions.nu *
```

Afterwards, when you enter `win` and then press tab, the available commands will be displayed.

If you don't want to have all commands under the `win` prefix you could use the following instead.
```nushell
use windows-completions win *
```

The completions for Sysinternals `procdump` and `sigcheck` live outside the `win` module, so `use windows-completions.nu *`
brings them in; `use windows-completions win *` does not.

