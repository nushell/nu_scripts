# Custom completions

This directory provides custom completions. Import a tool's exported commands with:

```nushell
use path/to/<command>/<command>-completions.nu *
# or
source path/to/<command>/<command>-completions.nu
# without the `*` at the end
```

With `path/to/<command>` being either the relative path of the file to your current working directory or its absolute path.

If you `use <path> *`, don't name a command the same as the file:

```nu
# file: rustup.nu

export extern rustup [
    ...args
]
```
`use ./rustup.nu *` won't work here.

## For packagers

Preferred layout per tool:

```text
custom-completions/<tool>/
  readme.md
  <tool>-completions.nu
```

Pin a git revision and path into that folder (or the whole tree). Prefer stable directory names; renames break links and package ids. This repo does not host release zip/tar assets for these trees.

## Writing completions: the completion language

A completion file describes a command with `export extern`, plus `type`, `def` and `const`.
There are no special keywords. You declare what the command line looks like, and the engine
reads the whole line (text right of the cursor too), keeps the readings that still fit, and
offers what can come next. The same declaration also drives highlighting, `debug complete` and
the LSP.

### Externs: spell flags the way the program does

```nu
# Search files for lines matching a Perl regular expression.
export extern ack [
    pattern?: string                       # Perl regular expression to search for
    ...files: path                              # Files or directories to search
    --[no-]smart-case(-S)                       # A --x/--no-x pair: the last one wins
    --context(-C)[=]: int                  # The value is optional and only `=`-attached
    --type(-t)*: string@ack-type-filters        # `*`: may be given again
    --color-match: list<string@$ACK_COLORS>     # a,b,c: a comma-separated list
]
```

- `--long(-s)`, `-s`, single-dash long `-name`, `+x`, `/X` and quoted spellings are all allowed.
- A value attached after `=` ends the spelling with it, as the man page writes `--seed=N`:
  `--seed=: int`. Quoted, a `:` works the same, `"--target:": string@[exe library]` (fsharpc).
  A value glued with nothing between is a man-page hole in the spelling: `-I<dir>: directory`.
  A hole with its own type is part of the name, and the value is the next word:
  `"-c:<stream: string@[v a s d]>": string@codecs.codec` (ffmpeg's `-c:v libx264`).
- A `--` among a flag's words ends the options: `--args?: (--, ...args: string)` gives R's
  `--args` every word after it.
- `export extern --strict` checks every call. Its body is the whole signature, as a `def`'s is: a
  command that takes words the body doesn't name says so, `...args: any`.
- A type says what is offered when it names no source: `path` and `glob` offer files, `directory`
  directories, `bool` `true`/`false`. `string`, `int` and the other value types are free text and
  offer nothing (unless the extern has a completer of its own, `@complete`). A parameter with no
  type offers files.
- A constant record is a table of values and what each means: `const COLORS = {always: "Always
  color", never: "Never color"}` with `string@$COLORS`.
- `...command: string@command` makes the rest of the line a command of its own (`elan run`,
  `sudo`). `string@(command --until [";" "+"])` stops at a terminator (find's `-exec`).
- Every flag and positional gets a `# description`. It shows in the menu.

### Subcommands, readings and sections

```nu
export extern "bmc run" [ source: string@bmc-client-actions ]   # a subcommand route

# Help or version instead of a search: a second extern of the same name is another reading.
export extern ack [ ( --help | --help-types | --man | --version ) ]

export extern "croc help(h)" [ command?: string@[send relay help] ]   # `croc h` too
```

- `export extern "tool sub"` declares a subcommand, and its other names go in parentheses after
  its word, `"croc help(h)"`. `@prefix` lets unique prefixes of subcommands and long options bind.
- Two externs with the same name are two *readings*. Both stay live until the line rules one
  out, which is how to model modes (ps BSD vs UNIX, an info-only `--version` form). For a
  command's root, declare an info-only reading before the main one: the reading declared last is
  the one Nushell calls, and its attributes (`@expand`) are the ones that apply, so put `@expand`
  on each reading. For a subcommand that has subcommands of its own (`"cargo nextest"`), declare
  the main reading first, so that its options can come before the next subcommand.
- `export extern "iptables -m state" [ … ]` is a *section*: its flags apply once `-m state` is
  on the line (the flag must be declared on the parent).
- `@expand PROVIDER` expands alias systems such as git aliases before routing.

### Layout

Every file in this directory is laid out the same way, so they read alike:

1. A header: `# Completions for <tool>, …, in the completion language.` and
   ``# Load with `use <tool>-completions.nu *`.``
2. `# --- Sources ---`: helpers, `const` tables, providers (each with a doc comment and
   `@refresh`), then `type`s.
3. `# --- <tool> ---`: the info-only reading (`( --help | --version )`), then the main reading
   (main first on a subcommand that has subcommands).
4. The subcommands, in the tool's own order, with a `# --- <tool> <group> ---` line per group in
   large files.

Inside an extern: positionals first, then flags, `--help` last; four-space indent, and each
`# description` two spaces after its code.

### Rules are cardinality

| Intent | Write |
|---|---|
| exactly one | `( --a \| --b )` |
| at most one | `( --a \| --b: string )?` |
| at least one | `( -e: string \| -f: path )+` |
| last one wins | `--[no-]x`, or `( --a \| --b )*` |
| overlapping conflicts | `@at-most-one [--a --b]` above the extern |
| a flag that needs another | `@requires [--key] [--cert]` above the extern |

```nu
export extern as [
    (
        --32  # Generate 32-bit code
        | --64  # Generate 64-bit code
        | --x32  # Generate x32 code
    )?
]
```

A source goes on the type whose values it lists: `int | string@[auto max]`, and
`string@$LEVELS | string` to take any other word too.

### Types: structured values

`type` names a *sequence*. In brackets, `type x = [ … ]`, it is the shape of one word: literals
in quotes, `name: TYPE` holes, `( … )?`, `( … )*`, `( … )+`, `|` for alternatives, `text`, and
other types (recursion is allowed); a rest of it, `...x: T`, reads each word so. In parentheses,
`type x = ( … )`, it lists parameters, flags among them: an extern spreads them, `...x`, to
share flags, and a hole of it reads whole words, as find's expression does.

```nu
# bat: `N:M`, `N:`, `:M`, `N:+K`
type bat-range = [(from: int)? (":" ("+")? (to: int)?)?]

# bat --style: each component may be prefixed with + or -
type bat-style = [("+" | "-")? component: string@$BAT_STYLE]
export extern bat [ --style: list<bat-style>, --line-range(-r)*: bat-range ]

# croc: host, then an optional port
type croc-addr = [host: string@hosts (":" port: int@[9009])?]

# btm: 500ms, 1s, 10m: type the number, then the unit is offered
type btm-time = [amount: int (unit: string@[ms s m h d])?]

# elan: an installed toolchain, a channel, or origin:version
type elan-any-toolchain = string@elan-installed | elan-toolchain
```

`list<T>` reads `a,b,c`. Words of `key=value` are a choice of sequences,
`["if=" if: path | "of=" of: path]`.
Highlighting colours the parts of these values on your command line.

### Sources are tables

After `@` comes a list `[a b]`, a `const` table `$TBL`, a builtin (`hosts users groups signals
processes env cwd command remote`), or a *provider*: a `def` whose pipeline ends in a list
or table.

```nu
# The installed toolchains, the default one described as such.
@refresh --watch [~/.elan/toolchains ~/.elan/settings.toml]
def elan-installed []: nothing -> table<value: string, description: string> {
    let out = try { ^elan toolchain list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != "no installed toolchains" and $it != ""
    | parse --regex '^(?<value>\S+)\s*(?:\((?<description>[^)]*)\))?$'
}

const BEND_WARNINGS = {
    unused-definition: "A definition that's never used"
    recursion-cycle: "A recursion cycle that may not terminate"
}
export extern "bend check" [ --warn(-W)*: string@$BEND_WARNINGS ]
```

- Parse the tool's machine-readable output (`--format json`, `--porcelain`, `-o json`) with
  `from json`, `parse` or `split column`. Return a value column plus a `description`, and other
  columns if they're useful.
- `@src.column` offers that column. `@src` alone means the only column, else the column named
  like the hole, else `value`. Declare the output type (`-> table<name: string, …>`) so the
  parser and the LSP can check and complete `.column`.
- **Rows narrow themselves.** A column named like another hole or flag of the same declaration
  filters the rows to that hole's value, wherever it is on the line:
  `type kube-ref = [kind: string@res.kind "/" name: string@res.name]` offers only the names of
  the kind you typed. `@src.column(k: v)` fixes a column: `@git-refs.name(kind: branch)`. This
  also means a column that happens to share a flag's name filters by it. Name columns so they
  don't collide unless you want the join.
- Provider *parameters* bind by name (long or short, `-` and `_` alike) to the flags and holes of
  the extern and its parent routes. `def clusters [--profile: string]` receives the value of
  `databricks --profile x …`.
- Providers must be quiet and fast, and must never prompt. Wrap external calls
  (`try { … | complete } catch { [] }`) so a failure gives an empty table.

### `@refresh`: when a provider's rows go stale

Put `@refresh` on every provider, chosen for its data:

| Data | Write |
|---|---|
| fixed for the session (subcommands, codecs, help text) | `@refresh once` |
| comes from files (repo state, config) | `@refresh --watch [.git/HEAD Cargo.toml]` |
| remote or cloud state | `@refresh 30sec` (a time-to-live; stale rows show while it refreshes) |
| changes all the time (process lists) | `@refresh live` |

Files a provider reads with `open`, `ls` or `glob` are traced and invalidate its rows by
themselves. A provider that runs an external command defaults to a 2 s time-to-live. Rows are
cached per working directory and per bound parameter.

### Checking your work

```nu
use custom-completions/ack/ack-completions.nu *
debug complete "ack --type nop" | get declared.sections   # which slot the cursor is in, joins, rules, the source's state
debug complete "bat --style +gr" | get declared.offers    # the offers, each with the completed line
debug complete "croc --relay host:"                       # the whole trace: sources, what was dropped, what is shown
debug complete "ack --type " | get kept                   # the sources completion keeps, and how fresh they are
"bat --style=numbers,+grid -r 10:+5 x.rs" | nu-highlight
```

### Value completions

Nushell completes values from your own pipelines too: `ls | where name == ⌶` offers real file
names, and `open data.json | get ⌶` offers its keys. It evaluates the line ahead of time only
when every command in it is a read-only builtin, including those inside custom commands. A
command such as `git-branches`, which calls `^git`, is not run for this.

### `@interactive`: a completer that owns the terminal

A completer that drives a picker (`fzf`, `input list`) needs stdin and the TTY, so it must run on
the line-editor thread rather than on the completion worker. Say so with `@interactive`, and take
the `token` record the engine passes:

```nu
@interactive
def pick-file [token: record] {
  ls | get name | to text | ^fzf --query $token.text | lines
}

def open-file [path: string@pick-file] { open $path }
```

An interactive completer is never run in the background or cached. Use it only where a picker
really is the better answer. `commandline complete --input` shows the record a completer is
given at the cursor; `debug complete` shows which completer produced each candidate and how it
ranked.

### `@example`: help where it is typed

`@example` works on `def` and on `extern`. For an extern give the code as a string with
`<placeholders>` for the words to replace. Completion ranks the examples by how well they fit
the line and puts the chosen one on the command line, ready to have its first placeholder
completed. `--for` ties an example to the flags or parameters it is about, so it is shown where
they are typed:

```nu
@example "Run an example of a package" "cargo run --example <example> -- <args>" --for [--example]
@example "Build with optimizations" "cargo build --release"
export extern "cargo run" [ ... ]
```
