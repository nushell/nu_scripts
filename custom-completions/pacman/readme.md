# Pacman completions

Native Nushell completions for [pacman](https://archlinux.org/pacman/),
the package manager used by Arch Linux and related distributions.

## Requirements

- Nushell 0.117.0 or later (tested with 0.117.0).
- `pacman` available on `PATH`.

Pacman is included with Arch Linux. For documentation and source downloads,
see the [official pacman website](https://archlinux.org/pacman/).
On other distributions, consult your distribution's package repositories
for availability.

## Usage

Add this import to your Nushell `config.nu`, adjusting the repository path:

```nu
use <yourpath>/nu_scripts/custom-completions/pacman/pacman-completions.nu *
```

Open a new Nushell session, or run the import in your current session.
Then press Tab after any of these examples:

```text
pacman -
pacman -Q -
pacman -Qi 
pacman -Syu 
pacman -Rns 
pacman -S --ignore 
```

The module offers every operation's options with descriptions, and once an
operation is given (`-Q`, `-S`, `--remove`, …, alone or in a cluster such as
`-Syu`) only that operation's options. Package names complete from the local
database (`-Q`, `-R`, `-D`, `-T`, honouring `--dbpath`) or the sync databases
(`-S`, with their repository and version).

## How it works

The module is written in Nushell's completion language: each operation is a
reading of `extern pacman` with its own options, so short options cluster with
the operation as pacman expects. Installed packages are read from
`<dbpath>/local`; sync packages and groups come from `pacman -Sl` and
`pacman -Sg`, refreshed when `/var/lib/pacman/sync` changes.

## Limitations

- Before an operation is typed, `pacman -` offers the options of every
  operation.
- Typing a cluster such as `pacman -Q` does not offer its continuations
  (`-Qi`, `-Ql`); type a space or `-` to see the operation's options.
