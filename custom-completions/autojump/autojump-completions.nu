# Completions for autojump, in the completion language. Directories complete from autojump's
# database (`autojump.txt`), heaviest first, without running autojump.

# Read autojump's database entries (`weight<TAB>path`) sorted by weight descending.
def autojump-dirs []: nothing -> table<value: string, description: string> {
    let data_home = if ($nu.os-info.name == "macos") {
        [$nu.home-dir "Library"] | path join
    } else if ($nu.os-info.name == "windows") {
        $env.APPDATA? | default ([$nu.home-dir "AppData" "Roaming"] | path join)
    } else {
        $env.XDG_DATA_HOME? | default ([$nu.home-dir ".local" "share"] | path join)
    }
    let db = [$data_home "autojump" "autojump.txt"] | path join
    if not ($db | path exists) {
        return []
    }
    try {
        open --raw $db
        | lines
        | where $it != ""
        | parse "{weight}\t{path}"
        | update weight {|r| try { $r.weight | into float } catch { 0.0 } }
        | sort-by weight --reverse
        | each {|r| {value: $r.path, description: $"weight ($r.weight)"} }
    } catch {
        []
    }
}

# Automatically jump to a directory matched by frecency weight.
@at-most-one [--add --increase --decrease --complete --purge --stat --version]
export extern autojump [
    --add(-a): directory                 # Add a directory path to the database
    --increase(-i)?: int                 # Increase current directory weight (default 10)
    --decrease(-d)?: int                 # Decrease current directory weight (default 15)
    --complete                           # Output tab-completion menu entries
    --purge                              # Remove non-existent paths from the database
    --stat(-s)                           # Show database entries and their key weights
    --version(-v)                        # Show version information
    --help(-h)                           # Show help message and exit
    ...directory: string@autojump-dirs   # Directory query fragments to jump to
]
