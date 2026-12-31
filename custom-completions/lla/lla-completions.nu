# Completions for lla (triyanox/lla), in the completion language.

const LLA_SORT_KEYS = {
    name: "Sort alphabetically by file name"
    size: "Sort by file size"
    date: "Sort by modification timestamp"
}

const LLA_PERMISSION_FORMATS = {
    symbolic: "Traditional Unix rwx string (-rw-r--r--)"
    octal: "Prefixed octal permissions (d755, -644)"
    binary: "9-bit binary permissions (110100100)"
    verbose: "Labeled owner/group/others breakdown"
    compact: "Compact 3-digit octal mode (644)"
}

const LLA_HYPERLINK_WHEN = {
    always: "Always emit OSC 8 file hyperlinks"
    auto: "Emit hyperlinks on interactive terminals"
    automatic: "Alias for auto"
    never: "Never emit OSC 8 hyperlinks"
}

const LLA_PLUGIN_OUTPUT = {
    human: "Human-readable formatted output (default)"
    json: "Single JSON value"
    ndjson: "Newline-delimited JSON objects"
    csv: "Comma-separated values"
}

const LLA_JUMP_SHELLS = {
    bash: "Bash shell integration"
    zsh: "Zsh shell integration"
    fish: "Fish shell integration"
}

const LLA_SHELL_INIT_SHELLS = {
    bash: "Bash j and lcd functions"
    zsh: "Zsh j and lcd functions"
    fish: "Fish j and lcd functions"
    powershell: "PowerShell j and lcd functions"
}

const LLA_COMPLETION_SHELLS = {
    bash: "Bash completion script"
    fish: "Fish completion script"
    zsh: "Zsh completion script"
    powershell: "PowerShell completion script"
    elvish: "Elvish completion script"
}

const LLA_CONFIG_KEYS = {
    plugins_dir: "Primary directory where plugins are stored"
    plugin_dirs: "JSON array of extra plugin search directories"
    exclude_paths: "Path or JSON array of paths excluded from listings"
    default_sort: "Default sort field (name, size, date)"
    default_format: "Default view (default, long, tree, grid, git, timeline, sizemap, table, fuzzy)"
    show_icons: "Show icons by default (true, false)"
    include_dirs: "Compute recursive directory sizes (true, false)"
    default_depth: "Default traversal depth integer or null"
    "sort.dirs_first": "List directories before files (true, false)"
    "sort.case_sensitive": "Case-sensitive sorting (true, false)"
    "sort.natural": "Natural numeric sorting (true, false)"
    "filter.case_sensitive": "Case-sensitive filtering (true, false)"
    "filter.no_dotfiles": "Hide dotfiles by default (true, false)"
    "filter.respect_gitignore": "Respect .gitignore by default (true, false)"
    "formatters.tree.max_lines": "Max lines in tree view (0..=100000)"
    "formatters.long.columns": "JSON array of long-view column names"
    "formatters.long.date_format": "Chrono strftime format for long view"
    "formatters.table.columns": "JSON array of table-view column names"
    "listers.recursive.max_entries": "Max entries in recursive lister (0..=100000)"
    theme: "Active color theme name"
    permission_format: "Permission display format (symbolic, octal, binary, verbose, compact)"
}

const LLA_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    B: "Bytes"
    K: "KiB (1024 B)"
    KB: "KiB (1024 B)"
    KiB: "KiB (1024 B)"
    M: "MiB (1024^2 B)"
    MB: "MiB (1024^2 B)"
    MiB: "MiB (1024^2 B)"
    G: "GiB (1024^3 B)"
    GB: "GiB (1024^3 B)"
    GiB: "GiB (1024^3 B)"
    T: "TiB (1024^4 B)"
    TB: "TiB (1024^4 B)"
    TiB: "TiB (1024^4 B)"
    P: "PiB (1024^5 B)"
    PB: "PiB (1024^5 B)"
    PiB: "PiB (1024^5 B)"
    Ki: "KiB (1024 B)"
    Mi: "MiB (1024^2 B)"
    Gi: "GiB (1024^3 B)"
    Ti: "TiB (1024^4 B)"
    Pi: "PiB (1024^5 B)"
}}

const LLA_TIME_UNITS = {
    s: "Seconds"
    sec: "Seconds"
    secs: "Seconds"
    second: "Seconds"
    seconds: "Seconds"
    m: "Minutes"
    min: "Minutes"
    mins: "Minutes"
    minute: "Minutes"
    minutes: "Minutes"
    h: "Hours"
    hr: "Hours"
    hrs: "Hours"
    hour: "Hours"
    hours: "Hours"
    d: "Days"
    day: "Days"
    days: "Days"
    w: "Weeks"
    wk: "Weeks"
    wks: "Weeks"
    week: "Weeks"
    weeks: "Weeks"
    mo: "Months (30d)"
    month: "Months (30d)"
    months: "Months (30d)"
    y: "Years (365d)"
    yr: "Years (365d)"
    yrs: "Years (365d)"
    year: "Years (365d)"
    years: "Years (365d)"
}

# Discover installed lla plugins and configured plugin aliases.
def lla-plugins [--plugins-dir: directory]: nothing -> table<name: string, description: string> {
    let cfg_path = ("~/.config/lla/config.toml" | path expand)
    let global_cfg = if ($cfg_path | path exists) { try { open $cfg_path } catch { {} } } else { {} }
    let local_cfg = if (".lla.toml" | path exists) { try { open ".lla.toml" } catch { {} } } else { {} }

    let primary_dir = if ($plugins_dir | is-not-empty) {
        $plugins_dir | path expand
    } else if (($local_cfg | get -o plugins_dir) != null) {
        $local_cfg.plugins_dir | path expand
    } else if (($global_cfg | get -o plugins_dir) != null) {
        $global_cfg.plugins_dir | path expand
    } else {
        "~/.config/lla/plugins" | path expand
    }

    let extra_dirs = (
        ($local_cfg | get -o plugin_dirs | default [])
        | append ($global_cfg | get -o plugin_dirs | default [])
        | each {|d| $d | path expand }
        | append ["/usr/local/lib/lla/plugins" "/usr/lib/lla/plugins" "/opt/homebrew/lib/lla/plugins"]
    )
    let search_dirs = ([$primary_dir] | append $extra_dirs | uniq)

    let from_fs = ($search_dirs | each {|dir|
        if not ($dir | path exists) { return [] }
        let entries = try { %ls $dir } catch { return [] }
        $entries | each {|entry|
            let base = ($entry.name | path basename)
            if $entry.type == dir {
                let manifest = ($entry.name | path join "plugin.toml")
                if ($manifest | path exists) {
                    let meta = try { open $manifest } catch { {} }
                    let desc = ($meta | get -o description | default $"Plugin package in ($dir)")
                    {name: $base, description: $desc}
                } else {
                    null
                }
            } else if ($base | str ends-with ".so") or ($base | str ends-with ".dylib") or ($base | str ends-with ".dll") {
                let stem = ($base | path parse | get stem | str replace --regex '^lib' '')
                {name: $stem, description: $"Installed plugin in ($dir)"}
            } else {
                null
            }
        } | compact
    } | flatten)

    let aliases = (
        ($global_cfg | get -o plugin_aliases | default {} | transpose name target)
        | append ($local_cfg | get -o plugin_aliases | default {} | transpose name target)
        | each {|a| {name: $a.name, description: $"Alias for ($a.target)"} }
    )

    $from_fs | append $aliases | uniq-by name
}

# Discover named filter presets from global config and .lla.toml.
@refresh --watch [~/.config/lla/config.toml .lla.toml]
def lla-presets []: nothing -> table<name: string, description: string> {
    let cfg_path = ("~/.config/lla/config.toml" | path expand)
    let global_presets = if ($cfg_path | path exists) {
        try { open $cfg_path | get -o filter.presets | default {} } catch { {} }
    } else { {} }
    let local_presets = if (".lla.toml" | path exists) {
        try { open ".lla.toml" | get -o filter.presets | default {} } catch { {} }
    } else { {} }

    ($global_presets | merge $local_presets)
    | transpose name spec
    | each {|row| {name: $row.name, description: ($row.spec | get -o description | default "Filter preset")} }
}

# Discover configured shortcuts from global config and .lla.toml.
@refresh --watch [~/.config/lla/config.toml .lla.toml]
def lla-shortcuts []: nothing -> table<name: string, description: string> {
    let cfg_path = ("~/.config/lla/config.toml" | path expand)
    let global_sc = if ($cfg_path | path exists) {
        try { open $cfg_path | get -o shortcuts | default {} } catch { {} }
    } else { {} }
    let local_sc = if (".lla.toml" | path exists) {
        try { open ".lla.toml" | get -o shortcuts | default {} } catch { {} }
    } else { {} }

    ($global_sc | merge $local_sc)
    | transpose name spec
    | each {|row|
        let fallback = $"($row.spec | get -o plugin_name | default ''):($row.spec | get -o action | default '')"
        {name: $row.name, description: ($row.spec | get -o description | default $fallback)}
    }
}

# Discover installed lla color themes.
@refresh --watch [~/.config/lla/themes]
def lla-themes []: nothing -> table<name: string, description: string> {
    let themes_dir = ("~/.config/lla/themes" | path expand)
    let custom = if ($themes_dir | path exists) {
        try {
            %ls $themes_dir
            | where ($it.name | str ends-with ".toml")
            | each {|f| {name: ($f.name | path parse | get stem), description: "Installed theme"} }
        } catch { [] }
    } else { [] }
    [{name: "default", description: "Built-in default theme"}] | append $custom | uniq-by name
}

# Size value accepted by lla --size (optional binary/SI suffix).
type lla-size-val = [
    (n: int | f: float)
    (unit: string@$LLA_SIZE_UNITS)?
]

# Size range expression: >10M, <=500K, 5K..2G, ..100M, or exact size.
type lla-size-range = [
    (">" | ">=" | "<" | "<=" | "=" | "==") val: lla-size-val
] | [
    lo: lla-size-val ".." (hi: lla-size-val)?
] | [
    ".." hi: lla-size-val
] | lla-size-val

# Relative duration or ISO date/datetime point for --modified and --created.
type lla-time-point = [
    (n: int | f: float) unit: string@$LLA_TIME_UNITS
] | [
    year: int "-" month: int "-" day: int ((" " | "T") clock: text)?
]

# Time range expression: <7d, >=2026-01-01, 2026-01-01..2026-12-31, or point.
type lla-time-range = [
    (">" | ">=" | "<" | "<=") pt: lla-time-point
] | [
    lo: lla-time-point ".." (hi: lla-time-point)?
] | [
    ".." hi: lla-time-point
] | lla-time-point

# Search pipeline specification: plugin:action[:arg...].
type lla-search-pipe = [plugin: string@lla-plugins.name ":" action: text]

# High-performance directory lister with plugins, views, and disk scanning.
@at-most-one [--json --ndjson --csv]
@at-most-one [--dirs --contents]
@at-most-one [--show-symlinks --no-symlinks]
@at-most-one [--respect-gitignore --no-gitignore]
export extern lla [
    ...directory: path                                  # Files or directories to list
    --depth(-d): int                                    # Maximum depth for tree/recursive listing
    --long(-l)                                          # Detailed long listing view
    --tree(-t)                                          # Hierarchical tree listing view
    --table(-T)                                         # Structured table listing view
    --grid(-g)                                          # Compact multi-column grid view
    --grid-ignore                                       # Grid view ignoring terminal width
    --sizemap(-S)                                       # Visual proportional size-map view
    --timeline                                          # Group entries by modification time period
    --git(-G)                                           # Git status and repository-aware view
    --fuzzy(-F)                                         # Interactive fuzzy finder view
    --dirs                                              # Open fuzzy finder on folders (implies -F)
    --contents                                          # Open fuzzy finder on file text (implies -F)
    --recursive(-R)                                     # Recursive directory listing view
    --icons                                             # Show file and directory icons
    --no-icons                                          # Hide file and directory icons
    --hyperlink?: string@$LLA_HYPERLINK_WHEN            # Emit OSC 8 file hyperlinks
    --no-color                                          # Disable all ANSI colors
    --sort(-s): string@$LLA_SORT_KEYS                   # Sort entries by name, size, or date
    --sort-reverse(-r)                                  # Reverse sort order
    (
        --sort-dirs-first                               # List directories before files
        | --no-sort-dirs-first                          # Mix directories and files in sort order
    )*
    (
        --sort-case-sensitive                           # Sort case-sensitively
        | --no-sort-case-sensitive                      # Sort case-insensitively
    )*
    (
        --sort-natural                                  # Use natural numeric sorting
        | --no-sort-natural                             # Use lexical sorting
    )*
    --filter(-f): string                                # Filter entries by name, regex:, or glob:
    --preset*: string@lla-presets.name                  # Apply named filter preset from config
    --size: lla-size-range                              # Filter by file size (e.g. >10M, 5K..2G)
    --modified: lla-time-range                          # Filter by modified time (e.g. <7d, A..B)
    --created: lla-time-range                           # Filter by creation time (e.g. <30d, A..B)
    (
        --case-sensitive(-c)                            # Enable case-sensitive filtering
        | --ignore-case                                 # Match filters case-insensitively
    )*
    --refine*: string                                   # Additional refinement filter expression
    --search: string                                    # Search file contents with ripgrep pattern
    --search-context: int                               # Context lines around --search matches
    --search-pipe*: lla-search-pipe                     # Run plugin:action[:arg...] on search hits
    --enable-plugin*: string@lla-plugins.name           # Enable specific plugin for this run
    --disable-plugin*: string@lla-plugins.name          # Disable specific plugin for this run
    --plugins-dir: directory                            # Override plugins directory
    --include-dirs                                      # Compute recursive directory sizes
    --dirs-only                                         # Show only directories
    --files-only                                        # Show only regular files
    --symlinks-only                                     # Show only symbolic links
    --show-symlinks                                     # Include symlinks matching type filters
    --no-dirs                                           # Hide directories
    --no-files                                          # Hide regular files
    --no-symlinks                                       # Hide symbolic links
    --dereference(-X)                                   # Show metadata of symlink targets
    --no-symlink-target                                 # Hide -> target suffix on symlinks
    --no-dotfiles                                       # Hide entries starting with a dot
    --all(-a)                                           # Show all entries including dotfiles
    --almost-all(-A)                                    # Show dotfiles except . and ..
    --dotfiles-only                                     # Show only entries starting with a dot
    --respect-gitignore                                 # Hide entries matching .gitignore rules
    --no-gitignore                                      # Disable .gitignore filtering
    --permission-format: string@$LLA_PERMISSION_FORMATS # Permission display style
    (
        --hide-group                                    # Hide group column in long view
        | --show-group                                  # Show group column in long view
    )*
    (
        --relative-dates                                # Show relative timestamps in long view
        | --absolute-dates                              # Show absolute timestamps in long view
    )*
    --date-format: string                               # Chrono strftime format for long view
    --inode(-i)                                         # Show inode numbers in long view
    --links(-H)                                         # Show hard-link counts in long view
    --allocated-size(--blocksize)                       # Show allocated disk blocks in long view
    --extended(-@)                                      # Show extended attributes in long view
    --context(-Z)                                       # Show ACL/SELinux context in long view
    --mounts(-M)                                        # Show mount details in long view
    --json                                              # Output single JSON array
    --ndjson                                            # Output newline-delimited JSON objects
    --csv                                               # Output CSV with header row
    --pretty                                            # Pretty-print --json output
]

# Print the MIT license, help, or version.
export extern lla [
    (
        --license                                       # Print the MIT license
        | --help(-h)                                    # Print help information
        | --version(-V)                                 # Print version information
    )
]

# Compare two directories side by side.
export extern "lla diff" [
    left: directory                                     # Base directory to compare
    right: directory                                    # Target directory to compare against
]

# Compare a directory against a git revision.
export extern "lla diff" [
    left: directory                                     # Directory inside a git repository
    (--git)                                             # Compare against git state instead of dir
    --git-ref: string                                   # Git revision to compare against (default HEAD)
]

# Jump to a bookmarked or recent directory.
export extern "lla jump" [
    --add: directory                                    # Bookmark a directory
    --remove: directory                                 # Remove a directory from bookmarks
    --list                                              # List bookmarks and jump history
    --clear-history                                     # Clear directory jump history
    --setup                                             # Configure shell integration for jumping
    --shell: string@$LLA_JUMP_SHELLS                    # Shell target for --setup
]

# Analyze disk usage, categories, and cleanable items.
@at-most-one [--report --json]
export extern "lla scan" [
    path?: directory                                    # Folder to scan (defaults to home)
    --report                                            # Print text summary instead of TUI
    --json                                              # Print scan results as JSON
    --top: int                                          # Max items per summary section
    --no-duplicates                                     # Skip duplicate-file pass after scan
]

# Install lla plugins from prebuilt bundle, GitHub, or local directory.
@at-most-one [--prebuilt --git --dir]
export extern "lla install" [
    --prebuilt                                          # Install from latest prebuilt release
    --git: string                                       # Install plugin from GitHub repository URL
    --dir: directory                                    # Install plugin from local directory
]

# List all discovered plugins and their status.
export extern "lla list-plugins" []

# Open interactive TUI plugin manager.
export extern "lla use" []

# Initialize lla configuration and default theme.
export extern "lla init" [
    --default                                           # Write default config without interactive wizard
]

# Clean up invalid or broken plugins from plugins_dir.
export extern "lla clean" []

# Update one or all installed plugins.
export extern "lla update" [
    name?: string@lla-plugins.name                      # Specific plugin to update (all if omitted)
]

# Upgrade the lla CLI binary to a newer release.
export extern "lla upgrade" [
    --version(-v): string                               # Target release tag (latest if omitted)
    --path: path                                        # Destination path for upgraded binary
]

# View or modify lla configuration values.
export extern "lla config" [
    --set: (key: string@$LLA_CONFIG_KEYS, value: string) # Update a configuration key and value
]

# Show merged global config and nearest .lla.toml profile.
export extern "lla config show-effective" []

# Compare active configuration overrides against built-in defaults.
export extern "lla config diff" [
    (--default)                                         # Diff active configuration against defaults
]

# Inspect or invoke an lla plugin action.
export extern "lla plugin" [
    plugin_name?: string@lla-plugins.name               # Plugin name (or doctor/info/permissions)
    plugin_action?: string                              # Plugin action name
    ...plugin_args: string                              # Arguments passed to plugin action
    --name(-n): string@lla-plugins.name                 # Plugin name (flag alternative)
    --action(-a): string                                # Action name (flag alternative)
    --args(-r)*: string                                 # Action arguments (flag alternative)
]

# Run a typed Plugin Platform v3 action.
export extern "lla plugin run" [
    plugin: string@lla-plugins.name                     # Installed plugin name
    action: string                                      # Typed plugin action name
    --output: string@$LLA_PLUGIN_OUTPUT                 # Output encoding format
    --
    ...action_arguments: string                         # Action arguments after --
]

# Migrate official v1/v2 plugins to Plugin Platform v3.
export extern "lla plugin migrate" [
    (--prebuilt)                                        # Migrate using official prebuilt bundle
]

# Manage plugin command shortcuts.
export extern "lla shortcut" []

# Add a new plugin command shortcut.
export extern "lla shortcut add" [
    name: string                                        # Shortcut command name
    plugin: string@lla-plugins.name                     # Target plugin name
    action: string                                      # Target plugin action
    --description(-d): string                           # Optional shortcut description
]

# Interactively create a plugin command shortcut.
export extern "lla shortcut create" []

# Remove an existing shortcut.
export extern "lla shortcut remove" [
    name: string@lla-shortcuts.name                     # Shortcut name to remove
]

# Export shortcuts to a file or stdout.
export extern "lla shortcut export" [
    output?: path                                       # Output file path
]

# Import shortcuts from a file.
export extern "lla shortcut import" [
    file: path                                          # Shortcuts file to import
    --merge                                             # Merge without overwriting existing shortcuts
]

# List all configured shortcuts.
export extern "lla shortcut list" []

# Generate shell completion scripts.
export extern "lla completion" [
    shell: string@$LLA_COMPLETION_SHELLS                # Target shell
    --path(-p): path                                    # Custom installation path
    --output(-o): path                                  # Output script file path
]

# Print j and lcd shell integration functions.
export extern "lla shell-init" [
    shell: string@$LLA_SHELL_INIT_SHELLS                # Target shell
]

# Open interactive theme manager.
export extern "lla theme" []

# Pull themes from the official repository.
export extern "lla theme pull" []

# Install a theme file or directory of themes.
export extern "lla theme install" [
    path: path                                          # Theme .toml file or directory
]

# Preview an installed theme with sample output.
export extern "lla theme preview" [
    name: string@lla-themes.name                        # Theme name to preview
]
