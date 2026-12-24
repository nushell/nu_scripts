# Completions for `espanso` (privacy-first, cross-platform text expander),
# written in the completion language.
#
# Installed packages, config and match files, and match triggers complete from the espanso
# configuration directory.
# Load with `use espanso-completions.nu *`.

const ESPANSO_STATS_PERIODS = {
    today: "Expansions recorded since the start of today"
    week: "Expansions recorded in the last 7 days"
    month: "Expansions recorded in the last 30 days"
    year: "Expansions recorded in the last 365 days"
    all: "All recorded expansions"
}

const ESPANSO_WORKER_START_REASONS = {
    manual_restart: "Worker restarted manually"
    config_changed: "Worker restarted after configuration file change"
    keyboard_layout_changed: "Worker restarted after keyboard layout change"
}

const ESPANSO_STDIN_INPUT = {
    "-": "Read configuration payload from standard input"
}

# `name=value` expansion variable passed to `espanso match exec --arg`.
type espanso-match-arg = [name: string "=" (value: text)?]

# Shared options for `espanso package install` and top-level alias `espanso install`.
type espanso-package-install-flags = (
    --external(-e)              # Allow installing packages from non-verified external repositories
    --version: string           # Force installing a specific package version instead of latest
    --git: string               # Git repository URL from which espanso should install the package
    --git-branch: string        # Search for the package on a specific git branch
    --force                     # Overwrite the package if already installed
    --refresh-index             # Request a fresh copy of the Espanso Hub package index
    --use-native-git            # Use the `git` command instead of direct archive downloads
    --help(-h)                  # Print help information
)

# The active espanso configuration directory, searched in espanso's order.
def espanso-resolve-config-dir [override?: directory]: nothing -> string {
    if ($override | is-not-empty) {
        return ($override | path expand)
    }
    if ($env.ESPANSO_CONFIG_DIR? | is-not-empty) {
        return ($env.ESPANSO_CONFIG_DIR | path expand)
    }
    mut candidates = [
        ($nu.home-dir | path join ".espanso")
        ($nu.home-dir | path join ".config" "espanso")
    ]
    if ($env.XDG_CONFIG_HOME? | is-not-empty) {
        $candidates = ($candidates | append ($env.XDG_CONFIG_HOME | path expand | path join "espanso"))
    }
    $candidates = ($candidates | append [
        ($nu.home-dir | path join "Library" "Application Support" "espanso")
        ($nu.home-dir | path join "Library" "Preferences" "espanso")
    ])
    if ($env.APPDATA? | is-not-empty) {
        $candidates = ($candidates | append ($env.APPDATA | path expand | path join "espanso"))
    }
    $candidates | where ($it | path exists) | first | default ""
}

# The active espanso packages directory, searched in espanso's order.
def espanso-resolve-packages-dir [config_dir?: directory, package_dir?: directory]: nothing -> string {
    if ($package_dir | is-not-empty) {
        return ($package_dir | path expand)
    }
    if ($env.ESPANSO_PACKAGE_DIR? | is-not-empty) {
        return ($env.ESPANSO_PACKAGE_DIR | path expand)
    }
    let cfg = (espanso-resolve-config-dir $config_dir)
    mut candidates = []
    if ($cfg | is-not-empty) {
        $candidates = ($candidates | append [
            ($cfg | path join "match" "packages")
            ($cfg | path join "packages")
        ])
    }
    if ($env.XDG_DATA_HOME? | is-not-empty) {
        $candidates = ($candidates | append ($env.XDG_DATA_HOME | path expand | path join "espanso" "packages"))
    }
    $candidates = ($candidates | append [
        ($nu.home-dir | path join ".local" "share" "espanso" "packages")
        ($nu.home-dir | path join "Library" "Application Support" "espanso" "packages")
    ])
    if ($env.LOCALAPPDATA? | is-not-empty) {
        $candidates = ($candidates | append ($env.LOCALAPPDATA | path expand | path join "espanso" "packages"))
    }
    $candidates | where ($it | path exists) | first | default ""
}

# List installed espanso packages from `match/packages` (or legacy `packages`).
@refresh 5sec
def espanso-installed-packages [
    config_dir?: directory
    package_dir?: directory
]: nothing -> table<value: string, description: string> {
    let pkg_dir = (espanso-resolve-packages-dir $config_dir $package_dir)
    if ($pkg_dir | is-empty) or (not ($pkg_dir | path exists)) {
        return []
    }
    try { %ls $pkg_dir } catch { [] }
    | where type == dir
    | each {|entry|
        let dir_name = ($entry.name | path basename)
        if ($dir_name | str starts-with ".") or ($dir_name | str ends-with ".old") {
            null
        } else {
            let manifest_path = ($entry.name | path join "_manifest.yml")
            if ($manifest_path | path exists) {
                let m = (try { open $manifest_path } catch { null })
                let pkg_name = ($m.name? | default $dir_name | into string)
                let ver = ($m.version? | default "" | into string)
                let summary = ($m.title? | default ($m.description? | default "") | into string)
                let desc = if ($ver | is-not-empty) and ($summary | is-not-empty) {
                    $"v($ver) — ($summary)"
                } else if ($ver | is-not-empty) {
                    $"Installed package v($ver)"
                } else if ($summary | is-not-empty) {
                    $summary
                } else {
                    "Installed package"
                }
                { value: $pkg_name, description: $desc }
            } else {
                { value: $dir_name, description: "Installed legacy package" }
            }
        }
    }
    | compact
    | uniq-by value
}

# List `all` plus installed espanso packages for `espanso package update`.
@refresh 5sec
def espanso-updatable-packages [
    config_dir?: directory
    package_dir?: directory
]: nothing -> table<value: string, description: string> {
    [{ value: "all", description: "Update all installed packages" }]
    | append (espanso-installed-packages $config_dir $package_dir)
    | uniq-by value
}

# List `espanso edit` shortcuts (`base`, `default`, match stems) and relative YAML files.
@refresh 5sec
def espanso-edit-targets [
    config_dir?: directory
]: nothing -> table<value: string, description: string> {
    mut items = [
        { value: "base", description: "Default match file (match/base.yml)" }
        { value: "default", description: "Default configuration file (config/default.yml)" }
    ]
    let cfg = (espanso-resolve-config-dir $config_dir)
    if ($cfg | is-empty) or (not ($cfg | path exists)) {
        return $items
    }
    let match_dir = ($cfg | path join "match")
    if ($match_dir | path exists) {
        let match_files = (
            try { %ls $match_dir } catch { [] }
            | where type == file
            | where {|f|
                let ext = (($f.name | path parse).extension | default "" | str lowercase)
                ($ext == "yml" or $ext == "yaml") and (not (($f.name | path basename) | str starts-with "."))
            }
        )
        for f in $match_files {
            let base = ($f.name | path basename)
            let stem = ($f.name | path parse).stem
            if $stem != "base" and $stem != "default" {
                $items = ($items | append {
                    value: $stem
                    description: $"Shortcut for match/($base)"
                })
            }
            $items = ($items | append {
                value: $"match/($base)"
                description: "Match configuration file"
            })
        }
    }
    let sub_cfg_dir = ($cfg | path join "config")
    if ($sub_cfg_dir | path exists) {
        let cfg_files = (
            try { %ls $sub_cfg_dir } catch { [] }
            | where type == file
            | where {|f|
                let ext = (($f.name | path parse).extension | default "" | str lowercase)
                ($ext == "yml" or $ext == "yaml") and (not (($f.name | path basename) | str starts-with "."))
            }
        )
        for f in $cfg_files {
            let base = ($f.name | path basename)
            $items = ($items | append {
                value: $"config/($base)"
                description: "App or global configuration file"
            })
        }
    }
    $items | uniq-by value
}

# List configured match triggers (plus built-in diagnostic triggers) for `espanso match exec`.
@refresh 5sec
def espanso-triggers [
    config_dir?: directory
]: nothing -> table<value: string, description: string> {
    mut out = [
        { value: "#acfg#", description: "Built-in: show active config information" }
        { value: "#detect#", description: "Built-in: show active application information" }
        { value: "#log#", description: "Built-in: show Espanso logs" }
        { value: "#pacfg#", description: "Built-in: paste active config information" }
        { value: "#pdetect#", description: "Built-in: paste active application information" }
    ]
    let cfg = (espanso-resolve-config-dir $config_dir)
    if ($cfg | is-empty) or (not ($cfg | path exists)) {
        return $out
    }
    let match_dir = ($cfg | path join "match")
    if not ($match_dir | path exists) {
        return $out
    }
    let yml_files = (
        try { glob ($match_dir | path join "**" "*.{yml,yaml}") } catch { [] }
        | where {|p|
            let base = ($p | path basename)
            (not ($base | str starts-with ".")) and ($base != "_manifest.yml") and ($base != "_pkgsource.yml")
        }
    )
    for file in $yml_files {
        let doc = (try { open $file } catch { null })
        if ($doc | is-not-empty) {
            let entries = ($doc.matches? | default [])
            for m in $entries {
                # The label only: a match's replacement text may hold private snippets.
                let desc = ($m.label? | default "Configured match" | into string)
                if ($m.trigger? | is-not-empty) {
                    $out = ($out | append { value: ($m.trigger | into string), description: $desc })
                }
                for t in ($m.triggers? | default []) {
                    $out = ($out | append { value: ($t | into string), description: $desc })
                }
            }
        }
    }
    $out | uniq-by value
}

# A privacy-first, cross-platform text expander.
@global
export extern espanso [
    -v*                                 # Increase logging verbosity (-v, -vv, -vvv)
    --config_dir: directory             # Custom directory from which espanso reads configuration
    --package_dir: directory            # Custom directory for espanso packages
    --runtime_dir: directory            # Custom directory for espanso runtime files
]

# Print help or version information for espanso.
export extern espanso [
    --help(-h)                          # Print help information
    --version(-V)                       # Print version information
]

# Send a control command to the running espanso daemon.
export extern "espanso cmd" [
    --help(-h)                          # Print help information
]

# Enable text expansions in the running daemon.
export extern "espanso cmd enable" [
    --help(-h)                          # Print help information
]

# Disable text expansions in the running daemon.
export extern "espanso cmd disable" [
    --help(-h)                          # Print help information
]

# Toggle text expansions on or off in the running daemon.
export extern "espanso cmd toggle" [
    --help(-h)                          # Print help information
]

# Open the Espanso interactive search bar.
export extern "espanso cmd search" [
    --help(-h)                          # Print help information
]

# Inspect active espanso configuration settings.
export extern "espanso config" [
    --help(-h)                          # Print help information
]

# Start the espanso daemon in the foreground without spawning a new process.
export extern "espanso daemon" [
    --help(-h)                          # Print help information
]

# Open the default text editor to edit config or match files.
@example "Edit the configuration" "espanso edit config"
export extern "espanso edit" [
    --help(-h)                          # Print help information
    target_file?: string@espanso-edit-targets.value # Target shortcut (`base`, `default`, stem) or relative YAML path
]

# Add or remove the `espanso` command from `PATH`.
@global [--prompt]
export extern "espanso env-path" [
    --prompt                            # macOS only: prompt for elevated permissions if required
    --help(-h)                          # Print help information
]

# Add the `espanso` command to `PATH`.
export extern "espanso env-path register" [
    --help(-h)                          # Print help information
]

# Remove the `espanso` command from `PATH`.
export extern "espanso env-path unregister" [
    --help(-h)                          # Print help information
]

# Launch the Espanso first-run setup wizard or daemon.
export extern "espanso launcher" [
    --help(-h)                          # Print help information
]

# Print the espanso daemon logs.
export extern "espanso log" [
    --help(-h)                          # Print help information
]

# List and execute espanso matches from the command line.
export extern "espanso match" [
    --help(-h)                          # Print help information
]

# Print configured matches to standard output.
export extern "espanso match list" [
    --json(-j)                          # Output matches in JSON format
    --only-triggers(-t)                 # Print only triggers without replacements
    --preserve-newlines(-n)             # Preserve newlines when printing replacements
    --class: string                     # Only return matches active for the given window class
    --title: string                     # Only return matches active for the given window title
    --exec: string                      # Only return matches active for the given executable
    --help(-h)                          # Print help information
]

# Trigger the expansion of a match via the running worker.
export extern "espanso match exec" [
    --trigger(-t): string@espanso-triggers.value # Trigger of the match to expand
    --arg*: espanso-match-arg           # Expansion argument in `name=value` format
    --help(-h)                          # Print help information
]

# Launch Espanso Modulo GUI dialogs (forms, search, text view, troubleshooting).
export extern "espanso modulo" [
    --help(-h)                          # Print help information
]

# Display a customizable Modulo form dialog.
export extern "espanso modulo form" [
    -i: string@$ESPANSO_STDIN_INPUT | path # Input form config file, or `-` for stdin
    -j                                  # Interpret input configuration data as JSON
    --help(-h)                          # Print help information
]

# Display a Modulo interactive search dialog.
export extern "espanso modulo search" [
    -i: string@$ESPANSO_STDIN_INPUT | path # Input search config file, or `-` for stdin
    -j                                  # Interpret input configuration data as JSON
    --help(-h)                          # Print help information
]

# Display a Modulo read-only text view window.
export extern "espanso modulo textview" [
    -i: string@$ESPANSO_STDIN_INPUT | path # Input text file, or `-` for stdin
    --title: string                     # Window title to display
    --help(-h)                          # Print help information
]

# Display the Modulo configuration troubleshooting GUI.
export extern "espanso modulo troubleshoot" [
    --help(-h)                          # Print help information
]

# Display the Modulo welcome window.
export extern "espanso modulo welcome" [
    --already-running                   # Show the already-running warning notice
    --help(-h)                          # Print help information
]

# Manage installed espanso packages.
export extern "espanso package" [
    --help(-h)                          # Print help information
]

# Install an espanso package from Espanso Hub or a git repository.
@requires [--git-branch --use-native-git] [--git]
export extern "espanso package install" [
    ...espanso-package-install-flags
    package_name: string                # Name of the package to install
]

# Install an espanso package (top-level alias for `espanso package install`).
@requires [--git-branch --use-native-git] [--git]
@example "Install a package from the hub store (<https://hub.espanso.org/>)" "espanso install <package>"
export extern "espanso install" [
    ...espanso-package-install-flags
    package_name: string                # Name of the package to install
]

# Remove an installed espanso package.
export extern "espanso package uninstall" [
    --help(-h)                          # Print help information
    package_name: string@espanso-installed-packages.value # Installed package name to remove
]

# Remove an installed espanso package (top-level alias for `espanso package uninstall`).
export extern "espanso uninstall" [
    --help(-h)                          # Print help information
    package_name: string@espanso-installed-packages.value # Installed package name to remove
]

# Update an installed package, or `all` installed packages.
export extern "espanso package update" [
    --help(-h)                          # Print help information
    package_name: string@espanso-updatable-packages.value # Installed package name to update, or `all`
]

# List all installed espanso packages.
export extern "espanso package list" [
    --help(-h)                          # Print help information
]

# Print espanso directory and configuration file paths.
export extern "espanso path" [
    --help(-h)                          # Print help information
]

# Print the current espanso configuration directory path.
export extern "espanso path config" [
    --help(-h)                          # Print help information
]

# Print the current espanso packages directory path.
export extern "espanso path packages" [
    --help(-h)                          # Print help information
]

# Print the legacy espanso data directory path.
export extern "espanso path data" [
    --help(-h)                          # Print help information
]

# Print the current espanso runtime directory path.
export extern "espanso path runtime" [
    --help(-h)                          # Print help information
]

# Print the default configuration file path (`config/default.yml`).
export extern "espanso path default" [
    --help(-h)                          # Print help information
]

# Print the default match file path (`match/base.yml`).
export extern "espanso path base" [
    --help(-h)                          # Print help information
]

# Manage the espanso system service and daemon lifecycle.
export extern "espanso service" [
    --help(-h)                          # Print help information
]

# Register espanso as a user system service (systemd, LaunchAgent, or Startup).
export extern "espanso service register" [
    --help(-h)                          # Print help information
]

# Unregister espanso from user system services.
export extern "espanso service unregister" [
    --help(-h)                          # Print help information
]

# Check whether espanso is registered as a system service.
export extern "espanso service check" [
    --help(-h)                          # Print help information
]

# Start espanso as a service.
export extern "espanso service start" [
    --unmanaged                         # Run espanso as an unmanaged background process
    --help(-h)                          # Print help information
]

# Start espanso as a service (top-level alias for `espanso service start`).
export extern "espanso start" [
    --unmanaged                         # Run espanso as an unmanaged background process
    --help(-h)                          # Print help information
]

# Restart the espanso service.
export extern "espanso service restart" [
    --unmanaged                         # Run espanso as an unmanaged background process
    --help(-h)                          # Print help information
]

# Restart the espanso service (top-level alias for `espanso service restart`).
export extern "espanso restart" [
    --unmanaged                         # Run espanso as an unmanaged background process
    --help(-h)                          # Print help information
]

# Stop the running espanso service.
export extern "espanso service stop" [
    --help(-h)                          # Print help information
]

# Stop the running espanso service (top-level alias for `espanso service stop`).
export extern "espanso stop" [
    --help(-h)                          # Print help information
]

# Check whether the espanso daemon is currently running.
export extern "espanso service status" [
    --help(-h)                          # Print help information
]

# Check whether the espanso daemon is currently running (top-level alias for `espanso service status`).
export extern "espanso status" [
    --help(-h)                          # Print help information
]

# Show trigger expansion usage statistics.
export extern "espanso stats" [
    --period: string@$ESPANSO_STATS_PERIODS # Time window to aggregate
    --count: int                        # Number of top triggers to display (default 10)
    --json                              # Output statistics in JSON format
    --grep: string                      # Filter triggers by SQL LIKE pattern (e.g. `:td%`)
    --help(-h)                          # Print help information
]

# Clear the expansion statistics database.
export extern "espanso stats clear" [
    --help(-h)                          # Print help information
]

# Delete statistics records older than N days.
export extern "espanso stats prune" [
    --days: int                         # Number of days of history to keep (default 180)
    --help(-h)                          # Print help information
]

# Apply platform-specific workarounds for common issues.
export extern "espanso workaround" [
    --help(-h)                          # Print help information
]

# Attempt to release macOS Secure Input by automating common recovery steps.
export extern "espanso workaround secure-input" [
    --help(-h)                          # Print help information
]

# Apply VirtualBox keyboard capture workaround.
export extern "espanso workaround virtualbox" [
    --help(-h)                          # Print help information
]

# Run the internal espanso worker process.
export extern "espanso worker" [
    --start-reason: string@$ESPANSO_WORKER_START_REASONS | string # Reason why the worker was started or restarted
    --monitor-daemon                    # Monitor daemon lock and terminate if daemon exits
    --help(-h)                          # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
