# Completions for `cheat` (create and view interactive cheatsheets on the command line),
# written in the completion language.
#
# Cheatpaths come from conf.yml and an ancestor `.cheat` directory; `--path` narrows the sheets.
# Load with `use cheat-completions.nu *`.

const CHEAT_SHELLS = {
    bash: "Generate Bash completion script"
    zsh: "Generate Zsh completion script"
    fish: "Generate Fish completion script"
    powershell: "Generate PowerShell completion script"
}

# The active `conf.yml`, searched in cheat's order.
def cheat-conf-file []: nothing -> string {
    if ($env.CHEAT_CONFIG_PATH? | is-not-empty) {
        return ($env.CHEAT_CONFIG_PATH | path expand)
    }
    mut candidates = []
    if $nu.os-info.name == "windows" {
        if ($env.APPDATA? | is-not-empty) {
            $candidates = ($candidates | append ($env.APPDATA | path join "cheat" "conf.yml"))
        }
        if ($env.PROGRAMDATA? | is-not-empty) {
            $candidates = ($candidates | append ($env.PROGRAMDATA | path join "cheat" "conf.yml"))
        }
    } else {
        if ($env.XDG_CONFIG_HOME? | is-not-empty) {
            $candidates = ($candidates | append ($env.XDG_CONFIG_HOME | path expand | path join "cheat" "conf.yml"))
        }
        $candidates = ($candidates | append [
            ($nu.home-dir | path join ".config" "cheat" "conf.yml")
            ($nu.home-dir | path join ".cheat" "conf.yml")
            "/etc/cheat/conf.yml"
        ])
    }
    $candidates | where ($it | path exists) | first | default ""
}

# The nearest `.cheat` directory above `$env.PWD`.
def cheat-local-dir []: nothing -> string {
    mut cur = ($env.PWD | path expand)
    loop {
        let cand = ($cur | path join ".cheat")
        if (($cand | path exists) and (($cand | path type) == "dir")) {
            return $cand
        }
        let parent = ($cur | path dirname)
        if $parent == $cur {
            return ""
        }
        $cur = $parent
    }
    ""
}

# Configured cheatpaths from `conf.yml` plus any local `.cheat` ancestor directory.
@refresh 5sec
export def cheat-paths []: nothing -> table<path: string, dir: string, readonly: bool, tags: list<string>, description: string> {
    let conf_file = (cheat-conf-file)
    let from_conf = if ($conf_file | is-not-empty) {
        try {
            open $conf_file
            | get -o cheatpaths
            | default []
            | each {|cp|
                let name = ($cp.name? | default "" | into string)
                let dir = ($cp.path? | default "" | into string | path expand)
                let ro = ($cp.readonly? | default false)
                let tags = ($cp.tags? | default [] | each {|t| $t | into string })
                let ro_label = if $ro { "read-only" } else { "writable" }
                {path: $name, dir: $dir, readonly: $ro, tags: $tags, description: $"($dir) \(($ro_label)\)"}
            }
            | where path != "" and dir != ""
        } catch { [] }
    } else { [] }
    let local_dir = (cheat-local-dir)
    let local_row = if ($local_dir | is-not-empty) {
        [{path: "cwd", dir: $local_dir, readonly: false, tags: [], description: $"($local_dir) \(local .cheat\)"}]
    } else { [] }
    $from_conf ++ $local_row
}

# Tags declared across configured cheatpaths in `conf.yml`.
@refresh 5sec
export def cheat-tags []: nothing -> table<tag: string, description: string> {
    cheat-paths
    | each {|cp|
        $cp.tags | each {|t| {tag: $t, description: $"Cheatpath: ($cp.path)"} }
    }
    | flatten
    | uniq-by tag
}

# Cheatsheets discovered across configured cheatpaths (narrows automatically when `--path(-p)` is given).
@refresh 5sec
export def cheat-sheets []: nothing -> table<sheet: string, path: string, description: string> {
    cheat-paths
    | each {|cp|
        if ($cp.dir | path exists) {
            try {
                glob ($cp.dir | path join "**" "*")
                | where (($it | path type) == "file")
                | each {|f|
                    let rel = ($f | path relative-to $cp.dir | str replace --all '\' '/')
                    $rel
                }
                | where not ($it | str starts-with ".") and not ($it | str contains "/.")
                | each {|rel|
                    {sheet: $rel, path: $cp.path, description: $"Cheatsheet in ($cp.path)"}
                }
            } catch { [] }
        } else { [] }
    }
    | flatten
}

# Create and view interactive cheatsheets on the command line.
@at-most-one [--init --version --conf --directories --tags --update --completion --rm --edit]
@requires [--regex] [--search]
@example "Show example usage of a command" "cheat <command>"
@example "Edit the cheat sheet for a command" "cheat -e <command>"
@example "List the available cheat sheets" "cheat -l"
@example "Search available the cheat sheets for a specified command name" "cheat -s <command>"
@example "Display version" "cheat -v"
export extern cheat [
    --help(-h)                                      # Display help message and exit
    --all(-a)                                       # Display or search matching cheatsheets across all cheatpaths
    --brief(-b)                                     # List cheatsheets without full file paths
    --colorize(-c)                                  # Force ANSI syntax colorization of output
    --conf                                          # Print the active conf.yml file path
    --completion: string@$CHEAT_SHELLS              # Generate shell completion script
    --directories(-d)                               # List configured cheatpath names and directories
    --edit(-e): string@cheat-sheets.sheet           # Edit an existing cheatsheet or create a new one
    --init                                          # Write a default conf.yml template to stdout
    --list(-l)                                      # List available cheatsheets
    --path(-p): string@cheat-paths.path             # Restrict lookup or creation to the named cheatpath
    --regex(-r)                                     # Treat `--search` phrase as a regular expression
    --rm: string@cheat-sheets.sheet                 # Delete a writable cheatsheet
    --search(-s): string                            # Search cheatsheet contents for a phrase or regex
    --tag(-t): list<string@cheat-tags.tag>          # Filter cheatsheets by comma-separated tag names
    --tags(-T)                                      # List all tags currently in use across cheatpaths
    --update(-u)                                    # Pull latest commits in all git-backed cheatpaths
    --version(-v)                                   # Print the cheat version number
    cheatsheet?: string@cheat-sheets.sheet          # Cheatsheet title (or regex filter with `--list`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
