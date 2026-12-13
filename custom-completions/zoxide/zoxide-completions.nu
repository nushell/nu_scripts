# Completions for zoxide, written in the completion language.
#
# zoxide (0.10) is a smarter cd. `query` and `remove` complete the directories of its database,
# best first, described by their frecency score. `zoxide-dirs` stays a user-facing command.

# The directories zoxide knows, best first: `path` and its frecency `score`. Reads only.
@refresh 5sec
@example "The five highest-ranked directories" { zoxide-dirs | first 5 | get path }
@example "Directories with a score above 100" { zoxide-dirs | where score > 100 }
export def zoxide-dirs []: nothing -> table<score: float, path: string> {
    let out = try { ^zoxide query --list --score | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout
    | lines
    | parse --regex '^\s*(?<score>[\d.]+)\s+(?<path>.+)$'
    | update score { into float }
}

# The database's directories, described by their score.
@refresh 5sec
def zoxide-paths []: nothing -> table<value: string, description: string> {
    zoxide-dirs | each {|d| {value: $d.path, description: $"score ($d.score)"} }
}

# The applications zoxide imports from.
const zoxide_sources = {
    atuin: "Import from atuin"
    autojump: "Import from autojump"
    fasd: "Import from fasd"
    z: "Import from z"
    "z.lua": "Import from z.lua"
    zsh-z: "Import from zsh-z"
}

# A smarter cd command.
export extern zoxide [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )?
]

# Add directories to the database, or increment their rank.
@example "Add a directory or increment its rank" "zoxide add <path_to_directory>"
export extern "zoxide add" [
    --score(-s): number  # Rank to increment by, or to start with
    ...paths: directory  # Directories to add
]

# Edit the database.
export extern "zoxide edit" []

# Import entries from another application's database.
export extern "zoxide import" [
    source: string@$zoxide_sources  # The application to import from
    --merge  # Merge into the existing database
]

# Generate the shell configuration.
@example "Generate shell configuration for command aliases (`z`, `zi`)" "zoxide init <bash_elvish_fish_nushell_posix_powershell_tcsh_xonsh_zsh>"
export extern "zoxide init" [
    (
        --no-cmd                      # Don't define the `z` and `zi` commands
        | --cmd: string          # Prefix of the `z` and `zi` commands (default z)
    )?
    --hook: string@[none prompt pwd]  # When to increment a directory's score (default pwd)
    shell: string@[bash elvish fish nushell posix powershell tcsh xonsh zsh]  # Shell to configure
]

# Search for a directory in the database.
@example "Go to the highest-ranked directory that contains `string` in the name" "zoxide query string"
@example "Go to the highest-ranked directory that contains `string1` and then `string2`" "zoxide query string1 string2"
@example "Start an interactive directory search (requires `fzf`)" "zoxide query -i"
export extern "zoxide query" [
    --all(-a)                         # Show unavailable directories too
    (
        --interactive(-i)             # Choose interactively
        | --list(-l)                  # List every matching directory
    )?
    --score(-s)                       # Print the score with each result
    --exclude: directory              # Leave this directory out
    --base-dir: directory             # Only search within this directory
    ...keywords: string@zoxide-paths  # Keywords to match
]

# Remove directories from the database.
@example "Remove a directory from `zoxide`'s database" "zoxide remove <path_to_directory>"
export extern "zoxide remove" [
    ...paths: string@zoxide-paths  # Directories to remove
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
