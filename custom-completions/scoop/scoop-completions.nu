# Completions for scoop, the Windows command-line installer, written in the completion language.
#
# Apps, buckets, shims and commands are read from scoop's directories ($env.SCOOP or root_path
# in ~/.config/scoop/config.json, else ~/scoop; $env.SCOOP_GLOBAL or global_path, else
# %ProgramData%\scoop): installed apps from apps/, manifests from buckets/*/bucket/, commands
# and their summaries from scoop's libexec, known buckets from its buckets.json. Aliases come
# from `scoop alias list`. `scoop list` and `scoop search` are commands that return tables.
# Originally by e2dk4r.

# scoop's configuration, or an empty record.
def scoop-config []: nothing -> record {
    try { open ('~/.config/scoop/config.json' | path expand) } catch { {} }
}

# Where scoop keeps the apps of the user.
def scoop-root []: nothing -> path {
    $env.SCOOP? | default (scoop-config | get -o root_path) | default ($env.USERPROFILE? | default $nu.home-dir | path join scoop)
}

# Where scoop keeps the apps installed with --global.
def scoop-global-root []: nothing -> path {
    $env.SCOOP_GLOBAL? | default (scoop-config | get -o global_path) | default ($env.ProgramData? | default 'C:\ProgramData' | path join scoop)
}

# The names of the entries of a directory, or none when it doesn't exist.
def entries-of [dir: path]: nothing -> list<string> {
    if not ($dir | path exists) { return [] }
    try { %ls $dir | get name | path basename } catch { [] }
}

# The installed apps, the global ones marked.
@refresh once
def scoop-installed []: nothing -> table<value: string, description: string> {
    let local = entries-of (scoop-root | path join apps) | where $it != scoop | each {|a| {value: $a, description: 'Installed'} }
    let global = entries-of (scoop-global-root | path join apps) | each {|a| {value: $a, description: 'Installed globally'} }
    $local ++ $global
}

# The installed apps, and `*` for all of them.
@refresh once
def scoop-installed-or-all []: nothing -> table<value: string, description: string> {
    [{value: '*', description: 'Every installed app'}] ++ (scoop-installed)
}

# Every app of the added buckets, with its bucket.
@refresh once
def scoop-manifests []: nothing -> table<value: string, description: string> {
    let buckets = scoop-root | path join buckets
    entries-of $buckets
    | each {|bucket|
        entries-of ($buckets | path join $bucket bucket)
        | where $it ends-with '.json'
        | each {|f| {value: ($f | str substring 0..<(-5)), description: $'From ($bucket)'} }
    }
    | flatten
    | uniq-by value
}

# The apps of the added buckets that are not installed.
@refresh once
def scoop-available []: nothing -> table<value: string, description: string> {
    let installed = scoop-installed | get value
    scoop-manifests | where value not-in $installed
}

# The shims, local and global.
@refresh once
def scoop-shims []: nothing -> table<value: string, description: string> {
    let local = entries-of (scoop-root | path join shims) | where $it ends-with '.shim' | each {|s| {value: ($s | str substring 0..<(-5)), description: 'Shim'} }
    let global = entries-of (scoop-global-root | path join shims) | where $it ends-with '.shim' | each {|s| {value: ($s | str substring 0..<(-5)), description: 'Global shim'} }
    $local ++ $global | uniq-by value | sort-by value
}

# The aliases, with the command each runs, as `scoop alias list` prints them.
@refresh --watch [~/.config/scoop/config.json]
def scoop-aliases []: nothing -> table<value: string, description: string> {
    let out = try { ^scoop alias list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | skip 2 | str trim | where $it != ''
    | parse --regex '^(?<value>\S+)\s+(?<description>.*)$'
}

# scoop's commands, from its libexec scripts with their summaries, and the aliases.
@refresh once
def scoop-commands []: nothing -> table<value: string, description: string> {
    let libexec = scoop-root | path join apps scoop current libexec
    let commands = entries-of $libexec
    | where $it =~ '^scoop-.*\.ps1$'
    | each {|f|
        let summary = try { open --raw ($libexec | path join $f) | lines | where $it starts-with '# Summary: ' | first | str substring 11.. } catch { '' }
        {value: ($f | str substring 6..<(-4)), description: $summary}
    }
    $commands ++ (scoop-aliases | update description {|a| $'Alias for ($a.description)' })
}

# The commands with an extern of their own below.
const scoop_routes = [
    alias bucket cache cat checkup cleanup config create depends download export help hold home import
    info install list prefix reset search shim status unhold uninstall update virustotal which
]

# The commands and aliases without an extern of their own.
@refresh once
def scoop-other-commands []: nothing -> table<value: string, description: string> {
    scoop-commands | where value not-in $scoop_routes
}

# The buckets scoop knows by name, from its buckets.json.
@refresh once
def scoop-known-buckets []: nothing -> table<value: string, description: string> {
    let file = scoop-root | path join apps scoop current buckets.json
    try {
        open $file | transpose value description
    } catch {
        [main extras versions nirsoft php nerd-fonts nonportable java games sysinternals] | each {|b| {value: $b, description: 'Known bucket'} }
    }
}

# The added buckets.
@refresh once
def scoop-buckets []: nothing -> table<value: string, description: string> {
    entries-of (scoop-root | path join buckets) | each {|b| {value: $b, description: 'Added bucket'} }
}

# The known buckets not added yet.
@refresh once
def scoop-addable-buckets []: nothing -> table<value: string, description: string> {
    let added = scoop-buckets | get value
    scoop-known-buckets | where value not-in $added
}

const scoop_arches = [32bit 64bit arm64]

const scoop_settings = {
    use_external_7zip: "Extract archives with an external 7zip from PATH"
    use_lessmsi: "Prefer lessmsi over msiexec"
    use_sqlite_cache: "Cache manifests in an SQLite database"
    no_junction: "Don't use the 'current' version alias"
    scoop_repo: "Git repository of scoop's source"
    scoop_branch: "Branch of scoop's repository to use"
    proxy: "Proxy: [username:password@]host:port"
    autostash_on_conflict: "Stash uncommitted changes when updating conflicts"
    default_architecture: "Architecture to install apps for"
    debug: "Show additional, detailed output"
    force_update: "Force updating apps to the bucket's version"
    show_update_log: "Show the changed commits on scoop update"
    show_manifest: "Show each manifest before installing and ask to proceed"
    shim: "The shim build to use"
    root_path: "Scoop's root directory"
    global_path: "Scoop's root directory for global apps"
    cache_path: "Directory for downloads"
    gh_token: "GitHub API token for authenticated requests"
    virustotal_api_key: "VirusTotal API key for uploads and scans"
    cat_style: "bat style of scoop cat"
    ignore_running_processes: "Don't warn about running processes on reset, uninstall or update"
    private_hosts: "Private hosts that need extra authentication"
    hold_update_until: "Hold scoop's self-updates until this date"
    update_nightly: "Update nightly versions after a day"
    use_isolated_path: "Keep apps' PATH entries in SCOOP_PATH"
    aria2-enabled: "Download with aria2c"
    aria2-warning-enabled: "Show aria2c's warning while downloading"
    aria2-retry-wait: "Seconds to wait between retries"
    aria2-split: "Connections per download"
    aria2-max-connection-per-server: "Most connections to one server per download"
    aria2-min-split-size: "Size each download is split by"
    aria2-options: "Additional aria2 options"
}

# Windows command-line installer.
@example "Search for a package" "scoop search <package>"
export extern scoop [
    command?: string@scoop-other-commands  # A command or alias
    ...command_arguments: string           # Arguments of the command
]

# Print help or the versions of scoop and the added buckets.
export extern scoop [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the versions of scoop and the added buckets
    )
]

# Manage aliases.
export extern "scoop alias" [
    --help(-h)  # Print help
]

# Add an alias.
export extern "scoop alias add" [
    --help(-h)                 # Print help
    name: string          # Name of the alias
    command: string       # The scoop command it runs
    description?: string  # Description of the alias
]

# List the aliases.
export extern "scoop alias list" [
    --verbose(-v)  # Show the descriptions and the table headers
    --help(-h)     # Print help
]

# Remove an alias.
export extern "scoop alias rm" [
    --help(-h)                      # Print help
    ...names: string@scoop-aliases  # Aliases to remove
]

# Manage buckets.
export extern "scoop bucket" [
    --help(-h)  # Print help
]

# Add a bucket.
@example "Add a known bucket by its name" "scoop bucket add <name>"
@example "Add an unknown bucket by its name and Git repository URL" "scoop bucket add <name> <https_example_com_repository_git>"
export extern "scoop bucket add" [
    --help(-h)                          # Print help
    name: string@scoop-addable-buckets  # A known bucket, or the name of a new one
    repo?: string                  # URL of its git repository (known buckets need none)
]

# List the added buckets.
export extern "scoop bucket list" [
    --help(-h)  # Print help
]

# List the known buckets.
export extern "scoop bucket known" [
    --help(-h)  # Print help
]

# Remove a bucket.
@example "Remove a bucket by its name" "scoop bucket rm <name>"
export extern "scoop bucket rm" [
    --help(-h)                  # Print help
    name: string@scoop-buckets  # The bucket
]

# Show the download cache.
export extern "scoop cache" [
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps whose cache to show
]

# Show the download cache.
export extern "scoop cache show" [
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps whose cache to show
]

# Clear the download cache.
export extern "scoop cache rm" [
    --all(-a)                               # Clear the cache of every app (like *)
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps whose cache to clear
]

# Print an app's manifest.
export extern "scoop cat" [
    --help(-h)                   # Print help
    app: string@scoop-manifests  # The app
]

# Look for problems that may affect scoop.
export extern "scoop checkup" [
    --help(-h)  # Print help
]

# Remove the old versions of installed apps.
@example "Remove old versions of all packages and clear the download cache" "scoop cleanup --cache --all"
export extern "scoop cleanup" [
    --all(-a)                               # Clean up every app (like *)
    --global(-g)                            # Clean up global apps (included with *)
    --cache(-k)                             # Remove outdated downloads, keeping the latest
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps to clean up
]

# Print, get or set configuration values.
export extern "scoop config" [
    --help(-h)            # Print help
    setting?: string  # A setting not listed below, to print
    value?: string   # Its new value
]

# Remove a configuration setting.
export extern "scoop config rm" [
    --help(-h)                    # Print help
    name: string@$scoop_settings  # The setting
]

# Extract archives with an external 7zip from PATH.
export extern "scoop config use_external_7zip" [value?: bool]

# Prefer lessmsi over msiexec.
export extern "scoop config use_lessmsi" [value?: bool]

# Cache manifests in an SQLite database.
export extern "scoop config use_sqlite_cache" [value?: bool]

# Don't use the 'current' version alias.
export extern "scoop config no_junction" [value?: bool]

# Git repository of scoop's source.
export extern "scoop config scoop_repo" [value?: string@[https://github.com/ScoopInstaller/Scoop]]

# Branch of scoop's repository to use.
export extern "scoop config scoop_branch" [value?: string@[master develop]]

# Proxy: [username:password@]host:port.
export extern "scoop config proxy" [value?: string]

# Stash uncommitted changes when updating conflicts.
export extern "scoop config autostash_on_conflict" [value?: bool]

# Architecture to install apps for (by default the system's).
export extern "scoop config default_architecture" [value?: string@$scoop_arches]

# Show additional, detailed output.
export extern "scoop config debug" [value?: bool]

# Force updating apps to the bucket's version.
export extern "scoop config force_update" [value?: bool]

# Show the changed commits on scoop update.
export extern "scoop config show_update_log" [value?: bool]

# Show each manifest before installing and ask to proceed.
export extern "scoop config show_manifest" [value?: bool]

# The shim build to use.
export extern "scoop config shim" [value?: string@[kiennq scoopcs 71]]

# Scoop's root directory.
export extern "scoop config root_path" [value?: directory]

# Scoop's root directory for global apps.
export extern "scoop config global_path" [value?: directory]

# Directory for downloads (default: cache in scoop's root).
export extern "scoop config cache_path" [value?: directory]

# GitHub API token for authenticated requests.
export extern "scoop config gh_token" [value?: string]

# VirusTotal API key for uploads and scans.
export extern "scoop config virustotal_api_key" [value?: string]

# bat style of scoop cat (needs bat).
export extern "scoop config cat_style" [value?: string@[default auto full plain changes header header-filename header-filesize grid rule numbers snip]]

# Don't warn about running processes on reset, uninstall or update.
export extern "scoop config ignore_running_processes" [value?: bool]

# Private hosts that need extra authentication.
export extern "scoop config private_hosts" [value?: string]

# Hold scoop's self-updates until this date.
export extern "scoop config hold_update_until" [value?: string]

# Update nightly versions after a day.
export extern "scoop config update_nightly" [value?: bool]

# Keep apps' PATH entries in SCOOP_PATH.
export extern "scoop config use_isolated_path" [value?: bool]

# Download with aria2c.
export extern "scoop config aria2-enabled" [value?: bool]

# Show aria2c's warning while downloading.
export extern "scoop config aria2-warning-enabled" [value?: bool]

# Seconds to wait between retries.
export extern "scoop config aria2-retry-wait" [value?: int]

# Connections per download.
export extern "scoop config aria2-split" [value?: int]

# Most connections to one server per download.
export extern "scoop config aria2-max-connection-per-server" [value?: int]

# Size each download is split by, such as 5M.
export extern "scoop config aria2-min-split-size" [value?: string]

# Additional aria2 options.
export extern "scoop config aria2-options" [value?: string]

# Make a manifest for an app.
export extern "scoop create" [
    --help(-h)        # Print help
    url: string  # URL of the app's download
]

# List an app's dependencies, in the order they will be installed.
export extern "scoop depends" [
    --arch(-a): string@$scoop_arches  # Use this architecture, if the app supports it
    --help(-h)                        # Print help
    app: string@scoop-manifests       # The app
]

# Download apps into the cache and check their hashes.
export extern "scoop download" [
    --force(-f)                       # Download again, overwriting the cache
    --skip-hash-check(-s)             # Skip the hash check (use with caution)
    --no-update-scoop(-u)             # Don't update scoop first if it's outdated
    --arch(-a): string@$scoop_arches  # Use this architecture, if the app supports it
    --help(-h)                        # Print help
    ...apps: string@scoop-manifests   # Apps to download
]

# Export the installed apps and buckets (and the configuration) as JSON.
export extern "scoop export" [
    --config(-c)  # Export the configuration too
    --help(-h)    # Print help
]

# Print help for a command.
export extern "scoop help" [
    --help(-h)                       # Print help
    command?: string@scoop-commands  # The command
]

# Hold apps back from updates.
export extern "scoop hold" [
    --global(-g)                     # Hold global apps
    --help(-h)                       # Print help
    ...apps: string@scoop-installed  # Apps to hold
]

# Open an app's homepage.
export extern "scoop home" [
    --help(-h)                   # Print help
    app: string@scoop-manifests  # The app
]

# Import apps, buckets and the configuration from a Scoopfile.
export extern "scoop import" [
    --help(-h)  # Print help
    file: path  # The Scoopfile (JSON)
]

# Show information about an app.
@example "Display information about a package" "scoop info <package>"
export extern "scoop info" [
    --verbose(-v)                # Show full paths and URLs
    --help(-h)                   # Print help
    app: string@scoop-manifests  # The app
]

# Install apps.
@example "Install a package" "scoop install <package>"
export extern "scoop install" [
    --arch(-a): string@$scoop_arches  # Use this architecture, if the app supports it
    --global(-g)                      # Install the apps globally
    --independent(-i)                 # Don't install dependencies automatically
    --no-cache(-k)                    # Don't use the download cache
    --skip-hash-check(-s)             # Skip the hash check (use with caution)
    --no-update-scoop(-u)             # Don't update scoop first if it's outdated
    --help(-h)                        # Print help
    ...apps: string@scoop-available   # Apps to install (app, bucket/app, app@version, URL or path)
]

# List the installed apps, as a table.
@example "List every installed app" { scoop list }
@example "List the installed apps matching git" { scoop list git }
export def "scoop list" [
    query?: string@scoop-installed  # Only list apps matching this
]: nothing -> table<name: string, version: string, source: string, updated: string, info: string> {
    let result = ^scoop list ($query | default '') | complete
    if $result.exit_code == 0 {
        $result.stdout
        | if ($in | describe) == binary { decode utf-8 } else { $in }
        | lines
        | skip 4
        | parse --regex '(?P<name>\S+)\s+(?P<version>\S+)\s+(?P<source>\S+)\s+(?P<updated>\S+\s+\S+)\s+(?P<info>\S+)?'
    } else {
        []
    }
}

# Print the path to an installed app.
export extern "scoop prefix" [
    --help(-h)                   # Print help
    app: string@scoop-installed  # The app
]

# Reset apps to resolve conflicts.
export extern "scoop reset" [
    --all(-a)                               # Reset every app (like *)
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps to reset
]

# Search the available apps, as a table.
@example "Search for Python" { scoop search python }
@example "Search for an exact name" { scoop search '^git$' }
export def "scoop search" [
    query?: string@scoop-manifests  # Only list apps matching this regex
]: nothing -> any {
    let result = ^scoop search ($query | default '') | complete
    let found = if $result.exit_code == 0 {
        $result.stdout
        | lines
        | skip 4
        | parse --regex '(?P<name>\S+)\s+(?P<version>\S+)\s+(?P<source>\S+)\s+(?P<binaries>.+)?'
    } else {
        []
    }
    if ($found | is-empty) {
        print $"(ansi yellow)WARN  No matches found.(ansi reset)"
    } else {
        $found
    }
}

# Manage shims.
export extern "scoop shim" [
    --help(-h)  # Print help
]

# Add a shim.
export extern "scoop shim add" [
    --global(-g)            # Add a global shim
    --help(-h)              # Print help
    shim_name: string  # Name of the shim
    command_path: path      # The executable it runs
    ...cmd_args: string     # Arguments the executable always gets
]

# Remove shims (this can remove shims an app's manifest added).
export extern "scoop shim rm" [
    --global(-g)                       # Remove global shims
    --help(-h)                         # Print help
    ...shim_names: string@scoop-shims  # Shims to remove
]

# List the shims, or those matching a pattern.
export extern "scoop shim list" [
    --global(-g)           # List the global shims
    --help(-h)             # Print help
    pattern?: string  # Only list shims matching this regex
]

# Show a shim's information.
export extern "scoop shim info" [
    --global(-g)                   # Look among the global shims
    --help(-h)                     # Print help
    shim_name: string@scoop-shims  # The shim
]

# Switch a shim to another target.
export extern "scoop shim alter" [
    --global(-g)                   # Look among the global shims
    --help(-h)                     # Print help
    shim_name: string@scoop-shims  # The shim
]

# Show the status and check for new app versions.
export extern "scoop status" [
    --local(-l)  # Only check the local apps, fetching nothing
    --help(-h)   # Print help
]

# Let held apps update again.
export extern "scoop unhold" [
    --global(-g)                     # Unhold global apps
    --help(-h)                       # Print help
    ...apps: string@scoop-installed  # Apps to unhold
]

# Uninstall apps.
@example "Remove a package" "scoop uninstall <package>"
export extern "scoop uninstall" [
    --global(-g)                     # Uninstall global apps
    --purge(-p)                      # Also remove the persisted data
    --help(-h)                       # Print help
    ...apps: string@scoop-installed  # Apps to uninstall
]

# Update apps, or scoop itself.
@example "Update all installed packages" "scoop update --all"
export extern "scoop update" [
    --all(-a)                               # Update every app (like *)
    --force(-f)                             # Update even when there is no newer version
    --global(-g)                            # Update global apps
    --independent(-i)                       # Don't install dependencies automatically
    --no-cache(-k)                          # Don't use the download cache
    --skip-hash-check(-s)                   # Skip the hash check (use with caution)
    --quiet(-q)                             # Hide extraneous messages
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps to update (none: scoop itself)
]

# Look up apps' hashes or URLs on virustotal.com.
export extern "scoop virustotal" [
    --all(-a)                               # Check every installed app
    --scan(-s)                              # Send download URLs for analysis
    --no-depends(-n)                        # Don't check dependencies too
    --no-update-scoop(-u)                   # Don't update scoop first if it's outdated
    --passthru(-p)                          # Return the reports as objects
    --help(-h)                              # Print help
    ...apps: string@scoop-installed-or-all  # Apps to check
]

# Print the path to a shim or executable scoop installed.
export extern "scoop which" [
    --help(-h)                   # Print help
    command: string@scoop-shims  # The command
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
